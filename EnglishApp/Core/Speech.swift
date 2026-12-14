import AVFoundation
import Speech
import SwiftUI

enum AudioSessionHelper {
    /// Playback that also plays when the silent switch is on (pronunciation must always be audible).
    static func configureForPlayback() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)
    }
}

/// Text-to-speech for words and sentences (built-in iOS voices, US or UK accent).
final class Speaker: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    static let shared = Speaker()

    @Published private(set) var isSpeaking = false
    private let synthesizer = AVSpeechSynthesizer()

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String, accent: String = "en-US", slow: Bool = false) {
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: accent) ?? AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = slow ? 0.3 : 0.45
        synthesizer.speak(utterance)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { self.isSpeaking = true }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { self.isSpeaking = false }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { self.isSpeaking = false }
    }
}

/// Records one word with Apple's speech recognizer and estimates how close it was to the target.
///
/// The score is an estimate, not a phoneme-level grade: an exact match scores 90–100 (by the
/// recognizer's confidence); anything else scores by spelling similarity of what was heard (below 90).
final class PronunciationChecker: NSObject, ObservableObject {
    enum Phase { case idle, listening, scored }

    @Published var phase: Phase = .idle
    @Published var heard = ""
    @Published var level: CGFloat = 0
    /// nil until permission has been asked.
    @Published var authorized: Bool?

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private let engine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var latest: SFSpeechRecognitionResult?
    private var target = ""
    private var completion: ((Int, String) -> Void)?
    private var timers: [Timer] = []
    private var finished = true

    func requestAuthorization(_ done: @escaping (Bool) -> Void = { _ in }) {
        if Demo.isOn {
            DispatchQueue.main.async {
                self.authorized = true
                done(true)
            }
            return
        }
        SFSpeechRecognizer.requestAuthorization { status in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                DispatchQueue.main.async {
                    let ok = status == .authorized && granted
                    self.authorized = ok
                    done(ok)
                }
            }
        }
    }

    func listen(for word: String, maxSeconds: Double = 4, completion: @escaping (Int, String) -> Void) {
        cancel()
        if Demo.isOn {
            demoListen(for: word, completion: completion)
            return
        }
        guard let recognizer = recognizer, recognizer.isAvailable else {
            heard = ""
            phase = .scored
            completion(0, "")
            return
        }
        target = word
        self.completion = completion
        finished = false
        latest = nil
        heard = ""

        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .duckOthers])
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            finish()
            return
        }

        let req = SFSpeechAudioBufferRecognitionRequest()
        req.shouldReportPartialResults = true
        if recognizer.supportsOnDeviceRecognition { req.requiresOnDeviceRecognition = true }
        request = req

        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            req.append(buffer)
            guard let samples = buffer.floatChannelData?[0] else { return }
            let count = Int(buffer.frameLength)
            guard count > 0 else { return }
            var sum: Float = 0
            for i in 0..<count { sum += samples[i] * samples[i] }
            let rms = sqrt(sum / Float(count))
            DispatchQueue.main.async { self?.level = min(1, CGFloat(rms) * 14) }
        }
        engine.prepare()
        do {
            try engine.start()
        } catch {
            finish()
            return
        }
        phase = .listening

        task = recognizer.recognitionTask(with: req) { [weak self] result, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if let result = result {
                    self.latest = result
                    self.heard = result.bestTranscription.formattedString
                    if result.isFinal { self.finish() }
                }
                if error != nil { self.finish() }
            }
        }
        timers.append(Timer.scheduledTimer(withTimeInterval: maxSeconds, repeats: false) { [weak self] _ in
            self?.stop()
        })
    }

    /// Stops recording; the recognizer then delivers its final result.
    func stop() {
        guard !finished else { return }
        stopEngine()
        request?.endAudio()
        timers.append(Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { [weak self] _ in
            self?.finish()
        })
    }

    /// Stops without reporting a score.
    func cancel() {
        completion = nil
        if !finished { finish() }
        phase = .idle
        heard = ""
    }

    private func stopEngine() {
        if engine.isRunning {
            engine.stop()
            engine.inputNode.removeTap(onBus: 0)
        }
        level = 0
    }

    private func finish() {
        guard !finished else { return }
        finished = true
        stopEngine()
        request?.endAudio()
        task?.cancel()
        task = nil
        request = nil
        timers.forEach { $0.invalidate() }
        timers = []
        AudioSessionHelper.configureForPlayback()
        let result = PronunciationChecker.score(target: target, result: latest)
        if !result.heard.isEmpty { heard = result.heard }
        phase = .scored
        let done = completion
        completion = nil
        done?(result.score, heard)
    }

    // MARK: - Demo mode (no microphone on the recording simulator)

    private func demoListen(for word: String, completion: @escaping (Int, String) -> Void) {
        target = word
        self.completion = completion
        finished = false
        latest = nil
        heard = ""
        phase = .listening
        let spoken = Demo.spokenText(for: word)
        var tick = 0
        timers.append(Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
            tick += 1
            self?.level = CGFloat(0.35 + 0.6 * abs(sin(Double(tick) * 0.9)))
            if tick >= 16 {
                timer.invalidate()
                self?.demoFinish(heard: spoken)
            }
        })
    }

    private func demoFinish(heard spoken: String) {
        guard !finished else { return }
        finished = true
        timers.forEach { $0.invalidate() }
        timers = []
        level = 0
        let score = PronunciationChecker.score(target: target, heard: spoken, confidence: 0.6)
        heard = spoken
        phase = .scored
        let done = completion
        completion = nil
        done?(score, spoken)
    }

    // MARK: - Scoring

    /// The same rule as for a recognizer result, applied to one transcript.
    static func score(target: String, heard: String, confidence: Double) -> Int {
        let goal = normalize(target).replacingOccurrences(of: " ", with: "")
        let said = normalize(heard).replacingOccurrences(of: " ", with: "")
        guard !goal.isEmpty, !said.isEmpty else { return 0 }
        if said == goal { return min(100, 90 + Int((confidence * 10).rounded())) }
        let distance = levenshtein(Array(said), Array(goal))
        let similarity = 1 - Double(distance) / Double(max(said.count, goal.count, 1))
        return Int((max(0, similarity) * 89).rounded())
    }

    static func normalize(_ text: String) -> String {
        String(text.lowercased().filter { $0.isLetter || $0 == " " }).trimmingCharacters(in: .whitespaces)
    }

    static func score(target: String, result: SFSpeechRecognitionResult?) -> (score: Int, heard: String) {
        guard let result = result else { return (0, "") }
        let goal = normalize(target).replacingOccurrences(of: " ", with: "")
        guard !goal.isEmpty else { return (0, "") }
        var best = 0
        var bestText = result.bestTranscription.formattedString

        for transcription in result.transcriptions {
            var candidates = transcription.segments.map { normalize($0.substring) }
            candidates.append(normalize(transcription.formattedString))
            let compact = candidates.map { $0.replacingOccurrences(of: " ", with: "") }

            if compact.contains(goal) {
                let confidence = transcription.segments.map { Double($0.confidence) }.max() ?? 0
                let s = min(100, 90 + Int((confidence * 10).rounded()))
                if s > best {
                    best = s
                    bestText = transcription.formattedString
                }
                continue
            }
            for (i, candidate) in compact.enumerated() where !candidate.isEmpty {
                let distance = levenshtein(Array(candidate), Array(goal))
                let similarity = 1 - Double(distance) / Double(max(candidate.count, goal.count, 1))
                let s = Int((max(0, similarity) * 89).rounded())
                if s > best {
                    best = s
                    bestText = candidates[i]
                }
            }
        }
        return (best, bestText)
    }

    static func levenshtein(_ a: [Character], _ b: [Character]) -> Int {
        if a.isEmpty { return b.count }
        if b.isEmpty { return a.count }
        var previous = Array(0...b.count)
        for i in 1...a.count {
            var current = [i] + Array(repeating: 0, count: b.count)
            for j in 1...b.count {
                let cost = a[i - 1] == b[j - 1] ? 0 : 1
                current[j] = min(previous[j] + 1, current[j - 1] + 1, previous[j - 1] + cost)
            }
            previous = current
        }
        return previous[b.count]
    }
}
