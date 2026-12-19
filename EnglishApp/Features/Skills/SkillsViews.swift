import SwiftUI

// MARK: - Reading and writing in a course

/// The "Đọc & Viết" part of a course: reading passages with questions and writing sets.
struct SkillsSection: View {
    @EnvironmentObject var store: AppStore
    let level: String

    @State private var openPassage: ReadingPassage?
    @State private var openWriting: WritingSet?

    var body: some View {
        let passages = store.readingPassages(level: level)
        let sets = store.writingSets(level: level)
        VStack(alignment: .leading, spacing: 10) {
            if passages.isEmpty && sets.isEmpty {
                InfoCard(emoji: "✍️", title: "Đọc & Viết \(level) đang được soạn",
                         message: "Bài đọc và bài viết của khóa này sẽ có trong bản cập nhật tới.")
            }
            if !passages.isEmpty {
                SectionHeader(title: "Đọc hiểu", note: "\(passages.count) bài")
                ForEach(passages) { p in
                    Button {
                        openPassage = p
                    } label: {
                        row(icon: "📖", title: p.title, subtitle: "\(p.titleVi) · \(p.questions.count) câu hỏi",
                            score: store.readingScore(p.id))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("reading-\(p.id)")
                }
            }
            if !sets.isEmpty {
                SectionHeader(title: "Viết câu", note: "\(sets.count) bài")
                    .padding(.top, 6)
                ForEach(sets) { w in
                    Button {
                        openWriting = w
                    } label: {
                        row(icon: "✍️", title: w.title, subtitle: "\(w.titleVi) · \(w.prompts.count) câu",
                            score: store.writingScore(w.id))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("writing-\(w.id)")
                }
            }
        }
        .fullScreenCover(item: $openPassage) { p in
            ReadingView(passage: p).environmentObject(store)
        }
        .fullScreenCover(item: $openWriting) { w in
            WritingView(writingSet: w).environmentObject(store)
        }
    }

    private func row(icon: String, title: String, subtitle: String, score: Int?) -> some View {
        HStack(spacing: 14) {
            EmojiTile(emoji: icon, size: 52)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.app(16.5, weight: .heavy))
                    .foregroundColor(Theme.ink)
                Text(subtitle)
                    .font(.app(13))
                    .foregroundColor(Theme.muted)
            }
            Spacer(minLength: 4)
            if let score = score {
                Text("\(score)%")
                    .font(.app(14, weight: .heavy))
                    .foregroundColor(score >= 80 ? Theme.green700 : Theme.orange700)
            } else {
                Image(systemName: "chevron.right")
                    .font(.app(14, weight: .bold))
                    .foregroundColor(Theme.faint)
            }
        }
        .padding(14)
        .cardStyle()
    }
}

// MARK: - Reading

/// A passage, then its questions. After "Nộp bài" every question shows the right answer and why.
struct ReadingView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let passage: ReadingPassage

    @State private var chosen: [Int?] = []
    @State private var submitted = false

    private var answeredCount: Int { chosen.compactMap { $0 }.count }
    private var correctCount: Int {
        passage.questions.indices.filter { chosen.indices.contains($0) && chosen[$0] == passage.questions[$0].answer }.count
    }
    private var score: Int { passage.questions.isEmpty ? 0 : correctCount * 100 / passage.questions.count }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            VStack(spacing: 0) {
                SessionTopBar(progress: Double(answeredCount) / Double(max(passage.questions.count, 1)),
                              label: "\(answeredCount)/\(passage.questions.count)") { dismiss() }
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if submitted { resultBanner }
                        Text("ĐỌC HIỂU · \(passage.level)")
                            .font(.app(12.5, weight: .heavy))
                            .tracking(1)
                            .foregroundColor(Theme.blue700)
                        Text(passage.title)
                            .font(.app(24, weight: .heavy))
                            .foregroundColor(Theme.ink)
                        Text(passage.titleVi)
                            .font(.app(14))
                            .foregroundColor(Theme.muted)
                        Text(passage.text)
                            .font(.app(17))
                            .foregroundColor(Theme.ink)
                            .lineSpacing(5)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .cardStyle()
                        SectionHeader(title: "Câu hỏi", note: "Chọn đáp án đúng")
                        ForEach(passage.questions.indices, id: \.self) { i in
                            question(i)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }
                bottomBar
            }
        }
        .onAppear {
            if chosen.count != passage.questions.count { chosen = Array(repeating: nil, count: passage.questions.count) }
        }
    }

    private var resultBanner: some View {
        HStack(spacing: 12) {
            Text(score >= 80 ? "🎉" : "📘").font(.app(30))
            VStack(alignment: .leading, spacing: 2) {
                Text("Đúng \(correctCount)/\(passage.questions.count) câu · \(score)%")
                    .font(.app(17, weight: .heavy))
                    .foregroundColor(score >= 80 ? Theme.green700 : Theme.orange700)
                Text(score >= 80 ? "Bạn hiểu bài đọc rất tốt." : "Xem giải thích dưới mỗi câu rồi thử lại nhé.")
                    .font(.app(13))
                    .foregroundColor(Theme.muted)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .cardStyle(score >= 80 ? Theme.green50 : Theme.orange50, border: .clear)
    }

    private func question(_ i: Int) -> some View {
        let q = passage.questions[i]
        return VStack(alignment: .leading, spacing: 8) {
            Text("\(i + 1). \(q.question)")
                .font(.app(16, weight: .bold))
                .foregroundColor(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(q.options.indices, id: \.self) { j in
                Button {
                    if !submitted, chosen.indices.contains(i) { chosen[i] = j }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: icon(question: i, option: j))
                            .foregroundColor(color(question: i, option: j))
                        Text(q.options[j])
                            .font(.app(15))
                            .foregroundColor(Theme.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 12)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(fill(question: i, option: j)))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(j == q.answer ? "answer" : "option")
            }
            if submitted {
                if chosen.indices.contains(i), let j = chosen[i], let reason = q.reason(for: j) {
                    FeedbackNoteCard(note: FeedbackNote(tone: .wrong, title: "VÌ SAO “\(q.options[j])” SAI", text: Text(reason)))
                        .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(Theme.red500.opacity(0.35), lineWidth: 1))
                }
                Text("💡 \(q.explain)")
                    .font(.app(13))
                    .foregroundColor(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(9)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Theme.bg))
            }
        }
        .padding(14)
        .cardStyle()
    }

    private func isChosen(_ i: Int, _ j: Int) -> Bool { chosen.indices.contains(i) && chosen[i] == j }

    private func icon(question i: Int, option j: Int) -> String {
        if submitted {
            if j == passage.questions[i].answer { return "checkmark.circle.fill" }
            if isChosen(i, j) { return "xmark.circle.fill" }
        }
        return isChosen(i, j) ? "largecircle.fill.circle" : "circle"
    }

    private func color(question i: Int, option j: Int) -> Color {
        if submitted {
            if j == passage.questions[i].answer { return Theme.green500 }
            if isChosen(i, j) { return Theme.red500 }
            return Theme.faint
        }
        return isChosen(i, j) ? Theme.blue700 : Theme.faint
    }

    private func fill(question i: Int, option j: Int) -> Color {
        if submitted {
            if j == passage.questions[i].answer { return Theme.green50 }
            if isChosen(i, j) { return Theme.red50 }
            return Theme.bg
        }
        return isChosen(i, j) ? Theme.blue50 : Theme.bg
    }

    @ViewBuilder
    private var bottomBar: some View {
        VStack(spacing: 8) {
            if submitted {
                Button("Hoàn thành") { dismiss() }
                    .buttonStyle(ChunkyButtonStyle.blue)
                Button("Làm lại") {
                    chosen = Array(repeating: nil, count: passage.questions.count)
                    submitted = false
                }
                .font(.app(15, weight: .semibold))
                .foregroundColor(Theme.blue700)
            } else {
                Button("Nộp bài") {
                    submitted = true
                    store.finishReading(passage, score: score)
                }
                .buttonStyle(ChunkyButtonStyle.blue.enabled(answeredCount == passage.questions.count))
                .disabled(answeredCount < passage.questions.count)
                .accessibilityIdentifier("reading-submit")
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color.white.ignoresSafeArea(edges: .bottom))
    }
}

// MARK: - Writing

/// Write each Vietnamese sentence in English. A sentence that says the same thing in other words can be
/// marked right by the learner after comparing it with the model answer.
struct WritingView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let writingSet: WritingSet

    @State private var index = 0
    @State private var typed = ""
    @State private var checked = false
    @State private var isRight = false
    @State private var correct = 0
    @State private var wrong: [Mistake] = []
    @State private var finished = false
    @FocusState private var focused: Bool

    private var total: Int { writingSet.prompts.count }
    private var score: Int { total == 0 ? 0 : correct * 100 / total }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if finished {
                SessionResultView(title: score >= 80 ? "Viết rất tốt! ✍️" : "Cố thêm chút nữa!",
                                  subtitle: "Đúng \(correct)/\(total) câu.",
                                  score: score, passed: score >= 80,
                                  mistakes: wrong,
                                  onDone: { dismiss() })
            } else if writingSet.prompts.indices.contains(index) {
                prompt(writingSet.prompts[index])
            }
        }
    }

    private func prompt(_ p: WritingPrompt) -> some View {
        VStack(spacing: 16) {
            SessionTopBar(progress: Double(index) / Double(max(total, 1)), label: "\(index + 1)/\(total)") { dismiss() }
            ScrollView {
                VStack(spacing: 16) {
                    Text("VIẾT CÂU · \(writingSet.level) · CÂU \(index + 1)/\(total)")
                        .font(.app(12.5, weight: .heavy))
                        .tracking(1)
                        .foregroundColor(Theme.blue700)
                    Text("Viết câu này bằng tiếng Anh")
                        .font(.app(20, weight: .heavy))
                        .foregroundColor(Theme.ink)
                    Text(p.vi)
                        .font(.app(19, weight: .bold))
                        .foregroundColor(Theme.ink)
                        .multilineTextAlignment(.center)
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .cardStyle()
                    TextField("Gõ câu tiếng Anh", text: $typed, axis: .vertical)
                        .font(.app(18, weight: .semibold))
                        .lineLimit(2...5)
                        .textInputAutocapitalization(.sentences)
                        .autocorrectionDisabled()
                        .focused($focused)
                        .disabled(checked)
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.white))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(checked ? (isRight ? Theme.green500 : Theme.red500) : Theme.line, lineWidth: 2)
                        )
                        .accessibilityIdentifier("writing-field")
                    if !checked {
                        Text("💡 \(p.tip)")
                            .font(.app(13.5))
                            .foregroundColor(Theme.muted)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, 20)
            }
            if checked {
                feedback(p)
            } else {
                Button("Kiểm tra") { check(p) }
                    .buttonStyle(ChunkyButtonStyle.blue.enabled(!typed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty))
                    .disabled(typed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                    .accessibilityIdentifier("writing-check")
            }
        }
        .onAppear { focused = true }
        .id(index)
    }

    private func feedback(_ p: WritingPrompt) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: isRight ? "checkmark.circle.fill" : "xmark.circle.fill")
                Text(isRight ? "Chính xác!" : "Chưa khớp đáp án")
            }
            .font(.app(20, weight: .heavy))
            .foregroundColor(isRight ? Theme.green700 : Theme.red500)
            Text("Câu mẫu: \(p.model)")
                .font(.app(15, weight: .semibold))
                .foregroundColor(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            if !isRight {
                Text(p.tip)
                    .font(.app(13))
                    .foregroundColor(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Câu của tôi cũng đúng ý") {
                    isRight = true
                    correct += 1
                    wrong.removeAll { $0.id == mistakeID }
                }
                .font(.app(14, weight: .bold))
                .foregroundColor(Theme.blue700)
                .accessibilityIdentifier("writing-self-mark")
            }
            Button("Tiếp tục", action: next)
                .buttonStyle(isRight ? ChunkyButtonStyle.green : ChunkyButtonStyle.red)
                .padding(.top, 2)
        }
        .padding(20)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((isRight ? Theme.green50 : Theme.red50).ignoresSafeArea(edges: .bottom))
    }

    private var mistakeID: String { "writing-\(writingSet.id)-\(index)" }

    private func check(_ p: WritingPrompt) {
        guard !checked else { return }
        isRight = p.accepts(typed)
        checked = true
        focused = false
        if isRight {
            correct += 1
        } else {
            wrong.append(Mistake(id: mistakeID, source: .writing, refID: writingSet.id, quizKind: "",
                                 question: "Viết câu bằng tiếng Anh", prompt: p.vi,
                                 yourAnswer: typed.trimmingCharacters(in: .whitespacesAndNewlines),
                                 rightAnswer: p.model, explain: p.tip, date: Date()))
        }
    }

    private func next() {
        typed = ""
        checked = false
        isRight = false
        if index + 1 < total {
            index += 1
        } else {
            store.finishWriting(writingSet, score: score)
            finished = true
        }
    }
}
