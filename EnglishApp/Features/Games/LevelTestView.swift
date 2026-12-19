import SwiftUI

/// End-of-level test: 10 vocabulary + 10 listening + 10 speaking questions and the questions of one reading
/// passage of the level, no answers shown until the end. Passing (≥ 80%) unlocks the next level; the result
/// shows the score of each skill.
struct LevelTestView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let level: LevelInfo

    private enum Item {
        case quiz(QuizQuestion)
        case speak(Word)
        /// A passage and the index of one of its questions.
        case read(ReadingPassage, Int)
    }

    /// Skills in the order the result lists them.
    private static let skills = ["Từ vựng", "Nghe", "Nói", "Đọc"]

    private enum Phase { case intro, running, result }

    static let passPercent = 80

    @StateObject private var checker = PronunciationChecker()
    @State private var phase: Phase = .intro
    @State private var items: [Item] = []
    @State private var index = 0
    @State private var picked: String?
    @State private var correct = 0
    @State private var wrongWords: [Word] = []
    /// Every wrong answer with its explanation, shown only on the result screen.
    @State private var wrongAnswers: [Mistake] = []
    /// Skill name -> right/wrong of each answered question.
    @State private var skillResults: [String: [Bool]] = [:]
    @State private var pickedIndex: Int?
    @State private var spokenScore: Int?
    @State private var speakTries = 0

    private var percent: Int { items.isEmpty ? 0 : correct * 100 / items.count }
    private var passed: Bool { percent >= Self.passPercent }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            switch phase {
            case .intro: intro
            case .running: running
            case .result: result
            }
        }
        .onDisappear { checker.cancel() }
    }

    // MARK: Intro

    private var intro: some View {
        VStack(spacing: 16) {
            HStack {
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.app(15, weight: .bold))
                        .foregroundColor(Theme.muted)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color.white))
                }
                .accessibilityLabel("Đóng")
            }
            Spacer()
            Text(level.code)
                .font(.app(34, weight: .black))
                .foregroundColor(.white)
                .frame(width: 90, height: 90)
                .background(RoundedRectangle(cornerRadius: 28, style: .continuous).fill(level.tint))
            Text("Bài kiểm tra \(level.code)")
                .font(.app(28, weight: .heavy))
                .foregroundColor(Theme.ink)
            Text("Đạt từ \(Self.passPercent)% để mở trình độ tiếp theo.")
                .font(.app(15))
                .foregroundColor(Theme.muted)
            VStack(spacing: 0) {
                introRow("📖", "10 câu từ vựng", "Chọn nghĩa, chọn từ, điền từ")
                Divider().padding(.leading, 56)
                introRow("🎧", "10 câu nghe", "Nghe rồi chọn từ đúng")
                Divider().padding(.leading, 56)
                introRow("🎤", "10 câu nói", "Đọc to từ, đạt \(SpeakingView.passMark)% là đúng")
                if !store.readingPassages(level: level.code).isEmpty {
                    Divider().padding(.leading, 56)
                    introRow("📰", "1 bài đọc hiểu", "Đọc đoạn văn rồi trả lời câu hỏi")
                }
            }
            .cardStyle()
            Text("Đáp án chỉ hiện ở cuối bài. Làm lại bao nhiêu lần cũng được.")
                .font(.app(13))
                .foregroundColor(Theme.muted)
                .multilineTextAlignment(.center)
            Spacer()
            Button("Bắt đầu") { start() }
                .buttonStyle(ChunkyButtonStyle.orange)
                .accessibilityIdentifier("test-start")
        }
        .padding(20)
    }

    private func introRow(_ icon: String, _ title: String, _ subtitle: String) -> some View {
        HStack(spacing: 12) {
            Text(icon).font(.app(24)).frame(width: 32)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.app(15, weight: .heavy)).foregroundColor(Theme.ink)
                Text(subtitle).font(.app(12.5)).foregroundColor(Theme.muted)
            }
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
    }

    private func start() {
        checker.requestAuthorization { ok in
            build(speaking: ok)
            phase = .running
        }
    }

    private func build(speaking: Bool) {
        let pool = store.words(level: level.code)
        var unique: [Word] = []
        for w in pool.shuffled() where !unique.contains(where: { $0.en.lowercased() == w.en.lowercased() }) {
            unique.append(w)
        }
        let picks = Array(unique.prefix(30))
        let vocab = Array(picks.prefix(10))
        let listen = Array(picks.dropFirst(10).prefix(10))
        let speak = Array(picks.dropFirst(20).prefix(10))
        var list: [Item] = QuizBuilder.make(words: vocab, pool: pool, kinds: [.meaning, .word, .fill]).map { Item.quiz($0) }
        list += QuizBuilder.make(words: listen, pool: pool, kinds: [.listen]).map { Item.quiz($0) }
        if speaking {
            list += speak.map { Item.speak($0) }
        } else {
            // Without microphone permission the speaking part becomes listening questions.
            list += QuizBuilder.make(words: speak, pool: pool, kinds: [.listen]).map { Item.quiz($0) }
        }
        if let passage = store.readingPassages(level: level.code).randomElement() {
            list += passage.questions.indices.map { Item.read(passage, $0) }
        }
        items = list
        index = 0
        correct = 0
        wrongWords = []
        wrongAnswers = []
        skillResults = [:]
        picked = nil
        pickedIndex = nil
        resetSpeak()
        speakIfListening()
    }

    // MARK: Running

    private var section: String {
        guard items.indices.contains(index) else { return "" }
        switch items[index] {
        case .speak: return "PHẦN NÓI"
        case .quiz(let q): return q.kind == .listen ? "PHẦN NGHE" : "PHẦN TỪ VỰNG"
        case .read: return "PHẦN ĐỌC"
        }
    }

    @ViewBuilder
    private var running: some View {
        if items.indices.contains(index) {
            VStack(spacing: 18) {
                SessionTopBar(progress: Double(index) / Double(items.count), label: "\(index + 1)/\(items.count)") {
                    checker.cancel()
                    dismiss()
                }
                Text("\(section) · KIỂM TRA \(level.code)")
                    .font(.app(12.5, weight: .heavy))
                    .tracking(1)
                    .foregroundColor(Theme.orange700)
                switch items[index] {
                case .quiz(let q): quizView(q)
                case .speak(let w): speakView(w)
                case .read(let p, let i): readView(p, question: i)
                }
            }
            .id(index)
        }
    }

    private func quizView(_ q: QuizQuestion) -> some View {
        VStack(spacing: 18) {
            QuestionPrompt(question: q)
            Spacer(minLength: 0)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 14) {
                ForEach(q.options, id: \.self) { option in
                    OptionButton(text: option, state: option == picked ? .selected : .normal, fontSize: q.kind == .meaning ? 17 : 20, isAnswer: option == q.answer) {
                        picked = option
                    }
                }
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 0)
            Button(index + 1 == items.count ? "Nộp bài" : "Câu tiếp") {
                record(picked == q.answer, word: q.word, skill: q.kind == .listen ? "Nghe" : "Từ vựng",
                       mistake: q.mistake(picked: picked ?? "", source: .test))
            }
            .buttonStyle(ChunkyButtonStyle.blue.enabled(picked != nil))
            .disabled(picked == nil)
            .accessibilityIdentifier("test-next")
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }

    private func speakView(_ word: Word) -> some View {
        let listening = checker.phase == .listening
        return VStack(spacing: 16) {
            Text("Đọc to từ này")
                .font(.app(22, weight: .heavy))
                .foregroundColor(Theme.ink)
            VStack(spacing: 6) {
                Text(word.en).font(.app(38, weight: .heavy)).foregroundColor(Theme.ink)
                if !word.ipa.isEmpty {
                    Text(word.ipa).font(.app(18)).foregroundColor(Theme.muted)
                }
                Text(word.vi).font(.app(14.5, weight: .semibold)).foregroundColor(Theme.muted)
            }
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity)
            .cardStyle(radius: 26)
            .padding(.horizontal, 20)
            if listening {
                Waveform(level: checker.level).frame(height: 60).padding(.horizontal, 40)
            } else if spokenScore != nil {
                Label("Đã ghi âm", systemImage: "checkmark.circle.fill")
                    .font(.app(15, weight: .bold))
                    .foregroundColor(Theme.green700)
            }
            Spacer(minLength: 0)
            Button {
                if listening {
                    checker.stop()
                } else {
                    speakTries += 1
                    checker.listen(for: word.en, ipa: word.ipa, alsoAccept: store.homophones(of: word)) { score, _ in
                        spokenScore = max(spokenScore ?? 0, score)
                    }
                }
            } label: {
                Image(systemName: listening ? "stop.fill" : "mic.fill")
                    .font(.app(34, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 86, height: 86)
                    .background(Circle().fill(listening ? Theme.red500 : Theme.green500))
                    .background(Circle().fill(listening ? Color(hex: "B3292E") : Theme.green700).offset(y: 5))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("test-mic")
            .disabled(!listening && speakTries >= 2)
            Text(speakTries >= 2 ? "Đã hết 2 lần ghi âm" : "Chạm để nói · tối đa 2 lần")
                .font(.app(13, weight: .semibold))
                .foregroundColor(Theme.muted)
            Button(index + 1 == items.count ? "Nộp bài" : "Câu tiếp") {
                checker.cancel()
                record((spokenScore ?? 0) >= SpeakingView.passMark, word: word, skill: "Nói", mistake: speakingMistake(word))
            }
            .buttonStyle(ChunkyButtonStyle.blue.enabled(spokenScore != nil && !listening))
            .disabled(spokenScore == nil || listening)
            .accessibilityIdentifier("test-next")
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }

    private func readView(_ passage: ReadingPassage, question i: Int) -> some View {
        let q = passage.questions[i]
        return VStack(spacing: 12) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(passage.title)
                        .font(.app(18, weight: .heavy))
                        .foregroundColor(Theme.ink)
                    Text(passage.text)
                        .font(.app(15))
                        .foregroundColor(Theme.ink)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .cardStyle()
                    Text("\(i + 1). \(q.question)")
                        .font(.app(16, weight: .bold))
                        .foregroundColor(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach(q.options.indices, id: \.self) { j in
                        OptionButton(text: q.options[j], state: pickedIndex == j ? .selected : .normal, fontSize: 16,
                                     isAnswer: j == q.answer) {
                            pickedIndex = j
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            Button(index + 1 == items.count ? "Nộp bài" : "Câu tiếp") {
                record(pickedIndex == q.answer, word: nil, skill: "Đọc", mistake: readingMistake(passage, question: i))
            }
            .buttonStyle(ChunkyButtonStyle.blue.enabled(pickedIndex != nil))
            .disabled(pickedIndex == nil)
            .accessibilityIdentifier("test-next")
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }

    private func speakingMistake(_ word: Word) -> Mistake {
        Mistake(id: "test-speak-\(word.id)", source: .test, refID: word.id, quizKind: "speak",
                question: "Đọc to từ này", prompt: word.en, yourAnswer: "\(spokenScore ?? 0)%",
                rightAnswer: "\(SpeakingView.passMark)%", explain: word.noteLine, date: Date())
    }

    private func readingMistake(_ passage: ReadingPassage, question i: Int) -> Mistake {
        let q = passage.questions[i]
        let given = pickedIndex.flatMap { q.options.indices.contains($0) ? q.options[$0] : nil } ?? ""
        return Mistake(id: "test-\(passage.id)-\(i)", source: .test, refID: passage.id, quizKind: "read",
                       question: "Đọc hiểu", prompt: q.question, yourAnswer: given, rightAnswer: q.rightOption,
                       explain: [q.reason(for: pickedIndex), q.explain].compactMap { $0 }.joined(separator: "\n"), date: Date())
    }

    private func record(_ ok: Bool, word: Word?, skill: String, mistake: Mistake) {
        skillResults[skill, default: []].append(ok)
        if ok {
            correct += 1
        } else {
            wrongAnswers.append(mistake)
            if let word = word { wrongWords.append(word) }
        }
        picked = nil
        pickedIndex = nil
        resetSpeak()
        if index + 1 < items.count {
            index += 1
            speakIfListening()
        } else {
            store.recordLevelTest(level.code, passed: passed)
            for w in wrongWords { store.markForReview(w.id) }
            phase = .result
        }
    }

    /// Score of each skill, so the learner sees which one to practise.
    private var skillBreakdown: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Điểm từng kỹ năng")
            ForEach(Self.skills.filter { skillResults[$0] != nil }, id: \.self) { skill in
                let answers = skillResults[skill] ?? []
                let right = answers.filter { $0 }.count
                let fraction = answers.isEmpty ? 0 : Double(right) / Double(answers.count)
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(skill)
                            .font(.app(15, weight: .bold))
                            .foregroundColor(Theme.ink)
                        Spacer()
                        Text("\(right)/\(answers.count)")
                            .font(.app(14, weight: .heavy))
                            .foregroundColor(fraction >= 0.8 ? Theme.green700 : Theme.orange700)
                    }
                    BarView(value: fraction, color: fraction >= 0.8 ? Theme.green500 : Theme.orange500, height: 8)
                }
            }
        }
        .padding(16)
        .cardStyle()
    }

    private func resetSpeak() {
        spokenScore = nil
        speakTries = 0
    }

    private func speakIfListening() {
        guard items.indices.contains(index), case .quiz(let q) = items[index], q.kind == .listen else { return }
        let text = q.word.en
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { store.speak(text, slow: false) }
    }

    // MARK: Result

    private var result: some View {
        let next = store.nextLevel(after: level.code)
        return ScrollView {
            VStack(spacing: 14) {
                Image("Mascot")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 130)
                    .padding(.top, 30)
                Text(passed ? "Chúc mừng! 🎉" : "Chưa đạt lần này")
                    .font(.app(28, weight: .heavy))
                    .foregroundColor(Theme.ink)
                ZStack {
                    ProgressRing(value: Double(percent) / 100, color: passed ? Theme.green500 : Theme.orange500, lineWidth: 12)
                    VStack(spacing: 0) {
                        Text("\(percent)%").font(.app(28, weight: .heavy))
                        Text("\(correct)/\(items.count) câu").font(.app(12, weight: .semibold)).foregroundColor(Theme.muted)
                    }
                    .foregroundColor(passed ? Theme.green700 : Theme.orange700)
                }
                .frame(width: 130, height: 130)
                if passed {
                    if let next = next {
                        HStack(spacing: 12) {
                            Text(next.code)
                                .font(.app(17, weight: .black))
                                .foregroundColor(.white)
                                .frame(width: 48, height: 48)
                                .background(RoundedRectangle(cornerRadius: 15).fill(next.tint))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Đã mở khoá \(next.code) · \(next.name)")
                                    .font(.app(16, weight: .heavy))
                                    .foregroundColor(Theme.ink)
                                Text(store.topics(level: next.code).isEmpty ? "Nội dung \(next.code) đang được soạn, sẽ có trong bản cập nhật." : "\(next.oxfordWords) từ mới đang chờ bạn")
                                    .font(.app(12.5))
                                    .foregroundColor(Theme.muted)
                            }
                            Spacer()
                        }
                        .padding(14)
                        .cardStyle(Theme.green50, border: Color(hex: "BCEBCF"))
                    }
                    Text("Bạn nhận huy hiệu Trình độ \(level.code) 🏅")
                        .font(.app(14, weight: .semibold))
                        .foregroundColor(Theme.muted)
                } else {
                    Text("Cần đạt \(Self.passPercent)%. Các từ làm sai đã vào danh sách ôn — ôn lại rồi thử lần nữa nhé!")
                        .font(.app(14.5))
                        .foregroundColor(Theme.muted)
                        .multilineTextAlignment(.center)
                }
                skillBreakdown
                if !wrongAnswers.isEmpty {
                    SectionHeader(title: "Xem lại câu sai", note: "\(wrongAnswers.count) câu")
                    ForEach(wrongAnswers) { MistakeCard(mistake: $0) }
                }
                Button(passed ? "Tuyệt vời!" : "Về ôn tập") { dismiss() }
                    .buttonStyle(passed ? ChunkyButtonStyle.green : ChunkyButtonStyle.blue)
                    .padding(.top, 8)
                if !passed {
                    Button("Làm lại ngay") {
                        build(speaking: checker.authorized == true)
                        phase = .running
                    }
                    .font(.app(15, weight: .bold))
                    .foregroundColor(Theme.blue700)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }
}
