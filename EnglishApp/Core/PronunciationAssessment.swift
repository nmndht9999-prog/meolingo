import Foundation
import Speech

/// One spoken word graded on the pronunciation criteria Cambridge English uses in its speaking
/// exams, as far as they apply to a single word. Each criterion gets a band from 0 to 5, like the
/// Cambridge analytical scale:
///
/// - Intelligibility (dễ hiểu): can a listener tell which word was said? Here the listener is the
///   speech recognizer.
/// - Individual sounds (âm riêng lẻ): are the sounds articulated clearly? Estimated from the
///   recognizer's confidence, or from how close the misheard word is.
/// - Word stress (trọng âm từ): is the stress on the right syllable? The loudest, longest syllable
///   in the recording is compared with the stress mark in the IPA. Only words of two or more
///   syllables are graded, and only when the recording shows the syllables clearly.
///
/// Sentence stress and intonation belong to whole sentences, so single-word practice does not
/// grade them. This is an estimate from the recognizer and the loudness of the recording, not a
/// phoneme-level analysis.
struct PronunciationAssessment {
    let intelligibility: Int
    let sounds: Int
    /// nil when the word has one syllable or the stress could not be measured reliably.
    let stress: Int?
    /// 1-based stressed syllable from the IPA, and how many syllables the word has.
    let expectedStress: Int?
    let syllableCount: Int
    /// 1-based syllable the learner stressed, when it could be measured.
    let heardStress: Int?
    let heard: String

    /// Weighted average of the bands as a percentage: intelligibility and sounds count 40% each and
    /// word stress 20%; without a stress band, the other two count half each.
    var score: Int {
        let bands: Double
        if let stress = stress {
            bands = 0.4 * Double(intelligibility) + 0.4 * Double(sounds) + 0.2 * Double(stress)
        } else {
            bands = 0.5 * Double(intelligibility) + 0.5 * Double(sounds)
        }
        return Int((bands / 5 * 100).rounded())
    }

    // MARK: - Feedback (Vietnamese)

    var intelligibilityNote: String {
        switch intelligibility {
        case 5: return "Nghe ra đúng từ ngay"
        case 4: return "Nghe ra từ này nhưng chưa chắc chắn"
        case 3: return "Gần đúng, dễ bị nghe nhầm"
        case 1, 2: return "Dễ bị nghe thành từ khác"
        default: return "Chưa nghe được tiếng nói"
        }
    }

    var soundsNote: String {
        switch sounds {
        case 5: return "Các âm rõ ràng"
        case 4: return "Đa số âm rõ"
        case 3: return "Vài âm chưa rõ, nghe mẫu và nói chậm lại"
        case 1, 2: return "Nhiều âm chưa đúng, nghe mẫu rồi nói theo"
        default: return "Chưa nghe được âm nào"
        }
    }

    var stressNote: String {
        guard let expected = expectedStress, syllableCount >= 2 else { return "Từ một âm tiết, không xét trọng âm" }
        guard let stress = stress else { return "Lần này chưa đo được, hãy nói rõ từng âm tiết" }
        if stress == 5 { return "Nhấn đúng âm tiết thứ \(expected)/\(syllableCount)" }
        if let heardStress = heardStress {
            return "Nên nhấn âm tiết thứ \(expected), bạn đang nhấn âm tiết thứ \(heardStress)"
        }
        return "Nên nhấn âm tiết thứ \(expected)"
    }

    // MARK: - Grading a recognizer result

    static func grade(target: String, ipa: String, alsoAccept: [String] = [], result: SFSpeechRecognitionResult?,
                      energy: [Float], frameSeconds: Double) -> PronunciationAssessment {
        let goal = compact(target)
        let forms = acceptedForms(target: target, alsoAccept: alsoAccept)
        let shape = syllables(ipa: ipa)
        guard let result = result, !goal.isEmpty else {
            return PronunciationAssessment(intelligibility: 0, sounds: 0, stress: nil, expectedStress: shape.stressed,
                                           syllableCount: shape.count, heardStress: nil, heard: "")
        }

        var intelligibility = 0
        var sounds = 0
        var heard = result.bestTranscription.formattedString
        for (rank, transcription) in result.transcriptions.enumerated() {
            let segments = transcription.segments
            let whole = compact(transcription.formattedString)
            let matching = segments.filter { compact($0.substring) == goal || forms.contains(spoken($0.substring)) }
            if !matching.isEmpty || whole.contains(goal) || forms.contains(spoken(transcription.formattedString)) {
                let confidences = (matching.isEmpty ? segments : matching).map { Double($0.confidence) }
                let confidence = confidences.isEmpty ? 0 : confidences.reduce(0, +) / Double(confidences.count)
                let band = rank == 0 ? 5 : 4
                if band > intelligibility || (band == intelligibility && soundBand(confidence: confidence) > sounds) {
                    intelligibility = band
                    sounds = soundBand(confidence: confidence)
                    heard = transcription.formattedString
                }
                continue
            }
            guard intelligibility < 4 else { continue }
            let candidates = segments.map { PronunciationChecker.normalize($0.substring) } + [PronunciationChecker.normalize(transcription.formattedString)]
            for candidate in candidates where !candidate.isEmpty {
                let similar = similarity(compact(candidate), goal)
                let band = similar >= 0.75 ? 3 : (similar >= 0.5 ? 2 : 1)
                let soundsBand = similar >= 0.85 ? 3 : (similar >= 0.65 ? 2 : 1)
                if band > intelligibility || (band == intelligibility && soundsBand > sounds) {
                    intelligibility = band
                    sounds = soundsBand
                    heard = candidate
                }
            }
        }

        // Stress is only judged when the word itself was understood.
        var stress: Int?
        var heardStress: Int?
        if intelligibility >= 4, shape.count >= 2, let expected = shape.stressed,
           let measured = stressedSyllable(energy: energy, frameSeconds: frameSeconds, syllables: shape.count) {
            heardStress = measured
            stress = measured == expected ? 5 : 2
        }
        return PronunciationAssessment(intelligibility: intelligibility, sounds: sounds, stress: stress,
                                       expectedStress: shape.stressed, syllableCount: shape.count,
                                       heardStress: heardStress, heard: heard)
    }

    /// Grades a plain transcript (demo mode, where there is no microphone). Stress counts as right.
    static func grade(target: String, ipa: String, heard: String, confidence: Double) -> PronunciationAssessment {
        let goal = compact(target)
        let said = compact(heard)
        let shape = syllables(ipa: ipa)
        var intelligibility = 0
        var sounds = 0
        if !goal.isEmpty && !said.isEmpty {
            if said == goal {
                intelligibility = 5
                sounds = soundBand(confidence: confidence)
            } else {
                let similar = similarity(said, goal)
                intelligibility = similar >= 0.75 ? 3 : (similar >= 0.5 ? 2 : 1)
                sounds = similar >= 0.85 ? 3 : (similar >= 0.65 ? 2 : 1)
            }
        }
        let stressOK = intelligibility >= 4 && shape.count >= 2 && shape.stressed != nil
        return PronunciationAssessment(intelligibility: intelligibility, sounds: sounds, stress: stressOK ? 5 : nil,
                                       expectedStress: shape.stressed, syllableCount: shape.count,
                                       heardStress: stressOK ? shape.stressed : nil, heard: heard)
    }

    /// The recognizer reports 0 when it has no confidence value (partial results); that counts as band 4.
    static func soundBand(confidence: Double) -> Int {
        if confidence <= 0 { return 4 }
        if confidence >= 0.75 { return 5 }
        if confidence >= 0.5 { return 4 }
        return 3
    }

    /// Lower-case letters and digits only, so "10" and "1,000" survive (`compact` drops digits).
    static func spoken(_ text: String) -> String {
        String(text.lowercased().filter { $0.isLetter || $0.isNumber })
    }

    /// The recognizer writes many number words as digits ("ten" -> "10").
    private static let digitForms: [String: [String]] = [
        "zero": ["0"], "one": ["1"], "two": ["2"], "three": ["3"], "four": ["4"], "five": ["5"], "six": ["6"],
        "seven": ["7"], "eight": ["8"], "nine": ["9"], "ten": ["10"], "eleven": ["11"], "twelve": ["12"],
        "thirteen": ["13"], "fourteen": ["14"], "fifteen": ["15"], "sixteen": ["16"], "seventeen": ["17"],
        "eighteen": ["18"], "nineteen": ["19"], "twenty": ["20"], "thirty": ["30"], "forty": ["40"], "fifty": ["50"],
        "sixty": ["60"], "seventy": ["70"], "eighty": ["80"], "ninety": ["90"], "hundred": ["100"],
        "thousand": ["1000"], "million": ["1000000"], "billion": ["1000000000"],
        "first": ["1st"], "second": ["2nd"], "third": ["3rd"], "fourth": ["4th"], "fifth": ["5th"],
    ]

    /// Every written form that means the learner said the right word: the word itself, its homophones
    /// and, for numbers, the digits.
    static func acceptedForms(target: String, alsoAccept: [String]) -> Set<String> {
        var forms = Set(([target] + alsoAccept).map(spoken))
        forms.formUnion(digitForms[spoken(target)] ?? [])
        forms.remove("")
        return forms
    }

    static func compact(_ text: String) -> String {
        PronunciationChecker.normalize(text).replacingOccurrences(of: " ", with: "")
    }

    static func similarity(_ a: String, _ b: String) -> Double {
        let distance = PronunciationChecker.levenshtein(Array(a), Array(b))
        return max(0, 1 - Double(distance) / Double(max(a.count, b.count, 1)))
    }

    // MARK: - Syllables and stress

    private static let vowels: Set<Character> = ["a", "e", "i", "o", "u", "æ", "ɑ", "ɒ", "ɔ", "ə", "ɛ", "ɜ", "ɪ", "ʊ", "ʌ", "ɝ", "ɚ", "ɐ", "y"]

    /// Counts vowel groups in the IPA ("həˈloʊ" has "ə" and "oʊ") and finds which one follows the
    /// primary stress mark ˈ. Words without a mark have no stressed syllable to check.
    static func syllables(ipa: String) -> (count: Int, stressed: Int?) {
        var count = 0
        var stressed: Int?
        var inVowel = false
        var markSeen = false
        for ch in ipa {
            if ch == "ˈ" && !markSeen {
                markSeen = true
                stressed = count + 1
                inVowel = false
                continue
            }
            let base = ch.unicodeScalars.first.map { Character($0) } ?? ch
            if vowels.contains(base) {
                if !inVowel { count += 1 }
                inVowel = true
            } else if ch == "ː" || ch == "ˑ" || ch.unicodeScalars.allSatisfy({ $0.properties.generalCategory == .nonspacingMark }) {
                continue
            } else {
                inVowel = false
            }
        }
        if let s = stressed, s > count { stressed = nil }
        return (count, stressed)
    }

    /// Finds the syllables in the loudness curve (one peak per syllable, split by a clear dip) and
    /// returns the 1-based most prominent one: loudest, weighted by how long it lasts. Returns nil
    /// when the number of peaks differs from the syllable count or no syllable clearly stands out.
    static func stressedSyllable(energy: [Float], frameSeconds: Double, syllables: Int) -> Int? {
        guard syllables >= 2, energy.count >= 5 else { return nil }
        let smooth: [Float] = energy.indices.map { i in
            let lo = max(0, i - 1), hi = min(energy.count - 1, i + 1)
            return energy[lo...hi].reduce(0, +) / Float(hi - lo + 1)
        }
        guard let top = smooth.max(), top > 0.005 else { return nil }
        let floor = top * 0.25
        let minGap = max(2, Int((0.09 / max(frameSeconds, 0.001)).rounded()))

        var peaks: [(index: Int, value: Float)] = []
        for i in 1..<(smooth.count - 1) where smooth[i] >= floor && smooth[i] >= smooth[i - 1] && smooth[i] > smooth[i + 1] {
            if let last = peaks.last {
                let valley = smooth[last.index...i].min() ?? 0
                if i - last.index < minGap || valley > min(last.value, smooth[i]) * 0.7 {
                    if smooth[i] > last.value { peaks[peaks.count - 1] = (i, smooth[i]) }
                    continue
                }
            }
            peaks.append((i, smooth[i]))
        }
        guard peaks.count == syllables else { return nil }

        let prominence: [Float] = peaks.map { peak in
            var left = peak.index, right = peak.index
            while left > 0 && smooth[left - 1] >= peak.value * 0.6 { left -= 1 }
            while right < smooth.count - 1 && smooth[right + 1] >= peak.value * 0.6 { right += 1 }
            return peak.value * Float(right - left + 1).squareRoot()
        }
        let ranked = prominence.enumerated().sorted { $0.element > $1.element }
        guard ranked.count >= 2, ranked[0].element >= ranked[1].element * 1.15 else { return nil }
        return ranked[0].offset + 1
    }
}
