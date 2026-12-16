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

/// Pronunciation for words and sentences.
///
/// Words and example sentences from the lessons play natural recordings bundled in `Audio/`
/// (Kokoro female US voice, made by `data/tools/make_audio.py`). Anything else, such as a
/// card the learner added, falls back to the built-in iOS voice.
final class Speaker: NSObject, ObservableObject, AVSpeechSynthesizerDelegate, AVAudioPlayerDelegate {
    static let shared = Speaker()

    @Published private(set) var isSpeaking = false
    private let synthesizer = AVSpeechSynthesizer()
    private var player: AVAudioPlayer?

    /// Text -> recording id, from `Audio/index.json`.
    private lazy var recordings: [String: String] = {
        guard let url = Bundle.main.url(forResource: "index", withExtension: "json", subdirectory: "Audio"),
              let data = try? Data(contentsOf: url),
              let map = try? JSONDecoder().decode([String: String].self, from: data) else { return [:] }
        return map
    }()

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String, slow: Bool = false) {
        stop()
        if let url = recording(for: text), let audio = try? AVAudioPlayer(contentsOf: url) {
            audio.delegate = self
            audio.enableRate = true
            audio.rate = slow ? 0.7 : 1.0
            audio.prepareToPlay()
            player = audio
            if audio.play() {
                setSpeaking(true)
                return
            }
            player = nil
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = slow ? 0.3 : 0.45
        synthesizer.speak(utterance)
    }

    private func stop() {
        if let player = player, player.isPlaying { player.stop() }
        player = nil
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
    }

    private func recording(for text: String) -> URL? {
        let key = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let id = recordings[key] else { return nil }
        return Bundle.main.url(forResource: "us-\(id)", withExtension: "m4a", subdirectory: "Audio")
    }

    private func setSpeaking(_ value: Bool) {
        DispatchQueue.main.async { self.isSpeaking = value }
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        setSpeaking(false)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        setSpeaking(true)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        setSpeaking(false)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        setSpeaking(false)
    }
}

/// Records one word with Apple's speech recognizer and grades it with `PronunciationAssessment`
/// (Cambridge-style criteria). It is an estimate from the recognizer and the loudness of the
/// recording, not a phoneme-level analysis.
final class PronunciationChecker: NSObject, ObservableObject {
    enum Phase { case idle, listening, scored }

    @Published var phase: Phase = .idle
    @Published var heard = ""
    @Published var level: CGFloat = 0
    /// The last graded attempt.
    @Published var assessment: PronunciationAssessment?
    /// nil until permission has been asked.
    @Published var authorized: Bool?

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private let engine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var latest: SFSpeechRecognitionResult?
    private var target = ""
    private var targetIPA = ""
    /// Other spellings that count as the right word: homophones ("week" for "weak").
    private var alsoAccept: [String] = []
    /// Loudness of each recorded buffer, used to find the stressed syllable.
    private var energy: [Float] = []
    private var frameSeconds = 0.023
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

    func listen(for word: String, ipa: String = "", alsoAccept: [String] = [], maxSeconds: Double = 4,
                completion: @escaping (Int, String) -> Void) {
        cancel()
        targetIPA = ipa
        self.alsoAccept = alsoAccept
        energy = []
        assessment = nil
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
            let seconds = Double(count) / max(1, format.sampleRate)
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.level = min(1, CGFloat(rms) * 14)
                self.energy.append(rms)
                self.frameSeconds = seconds
            }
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
        let graded = PronunciationAssessment.grade(target: target, ipa: targetIPA, alsoAccept: alsoAccept, result: latest,
                                                  energy: energy, frameSeconds: frameSeconds)
        if !graded.heard.isEmpty { heard = graded.heard }
        assessment = graded
        phase = .scored
        let done = completion
        completion = nil
        done?(graded.score, heard)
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
        let graded = PronunciationAssessment.grade(target: target, ipa: targetIPA, heard: spoken, confidence: 0.6)
        heard = spoken
        assessment = graded
        phase = .scored
        let done = completion
        completion = nil
        done?(graded.score, spoken)
    }

    // MARK: - Text helpers

    static func normalize(_ text: String) -> String {
        String(text.lowercased().filter { $0.isLetter || $0 == " " }).trimmingCharacters(in: .whitespaces)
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
