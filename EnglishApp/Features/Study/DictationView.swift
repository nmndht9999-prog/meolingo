import SwiftUI

/// Listen to a word and type it.
struct DictationView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let lesson: Lesson

    @State private var words: [Word] = []
    @State private var index = 0
    @State private var typed = ""
    @State private var checked = false
    @State private var isRight = false
    @State private var showHint = false
    @State private var correct = 0
    @State private var finished = false
    @State private var wrong: [Mistake] = []
    /// A second round with only the wrong words: it does not change the lesson score.
    @State private var retryRound = false
    @FocusState private var focused: Bool

    private var score: Int { words.isEmpty ? 0 : correct * 100 / words.count }

    private var retryAction: (() -> Void)? {
        if wrong.isEmpty { return nil }
        return { retryWrong() }
    }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if finished {
                if retryRound {
                    SessionResultView(title: wrong.isEmpty ? "Đã sửa hết từ sai! 🎉" : "Vẫn còn từ sai",
                                      subtitle: "Đúng \(correct)/\(words.count) từ nghe lại.",
                                      score: score, passed: wrong.isEmpty,
                                      mistakes: wrong,
                                      onRetryMistakes: retryAction,
                                      onDone: { dismiss() })
                } else {
                    SessionResultView(title: score >= 70 ? "Tai nghe rất tốt! 🎧" : "Nghe thêm chút nữa nhé",
                                      subtitle: "Đúng \(correct)/\(words.count) từ." + (score >= 70 ? " Bạn đã hoàn thành Nghe chép và mở Luyện nói." : " Cần đúng từ 70% để hoàn thành."),
                                      score: score, passed: score >= 70,
                                      secondaryTitle: score >= 70 ? nil : "Làm lại cả bài",
                                      onSecondary: restart,
                                      mistakes: wrong,
                                      onRetryMistakes: retryAction,
                                      onDone: { dismiss() })
                }
            } else if words.indices.contains(index) {
                content(words[index])
            }
        }
        .onAppear {
            if words.isEmpty {
                words = lesson.words.shuffled()
                speakCurrent()
            }
        }
    }

    private func content(_ word: Word) -> some View {
        VStack(spacing: 18) {
            SessionTopBar(progress: Double(index) / Double(words.count), label: "\(index + 1)/\(words.count)") { dismiss() }
            if checked && !isRight {
                // Room for the explanation on small screens.
                ScrollView {
                    VStack(spacing: 14) { prompt(word) }
                        .padding(.bottom, 8)
                }
            } else {
                prompt(word)
            }

            if store.hasHomophone(word) && !showHint && !checked {
                // "week" and "weak" sound the same: the meaning tells which one to write.
                Text("Nghĩa: \(word.vi) · có từ khác đọc giống hệt")
                    .font(.app(14, weight: .semibold))
                    .foregroundColor(Theme.purple500)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
            if showHint && !checked {
                Text("Gợi ý: \(word.vi) · \(word.en.count) ký tự · bắt đầu bằng “\(String(word.en.prefix(1)))”")
                    .font(.app(14, weight: .semibold))
                    .foregroundColor(Theme.purple500)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            } else if !checked {
                Button("💡 Gợi ý") { showHint = true }
                    .font(.app(15, weight: .bold))
                    .foregroundColor(Theme.purple500)
            }

            if !checked || isRight { Spacer(minLength: 0) }

            if checked {
                FeedbackPanel(correct: isRight, detail: "\(word.en)  \(word.ipa) · \(word.vi)",
                              notes: isRight ? [] : notes(word), onNext: next)
            } else {
                Button("Kiểm tra") { check(word) }
                    .buttonStyle(ChunkyButtonStyle.purple.enabled(!typed.trimmingCharacters(in: .whitespaces).isEmpty))
                    .disabled(typed.trimmingCharacters(in: .whitespaces).isEmpty)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
            }
        }
        .onAppear { focused = true }
    }

    @ViewBuilder
    private func prompt(_ word: Word) -> some View {
        Text("NGHE CHÉP · TỪ \(index + 1)/\(words.count)")
            .font(.app(12.5, weight: .heavy))
            .tracking(1)
            .foregroundColor(Theme.purple500)
        Text("Nghe và gõ lại từ")
            .font(.app(22, weight: .heavy))
            .foregroundColor(Theme.ink)
        BigSpeakerButton(text: word.en)
            .padding(.vertical, 6)

        TextField("Gõ từ bạn nghe được", text: $typed)
            .font(.app(26, weight: .bold))
            .multilineTextAlignment(.center)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .submitLabel(.done)
            .focused($focused)
            .disabled(checked)
            .onSubmit { if !checked { check(word) } }
            .accessibilityIdentifier(Demo.isOn ? "dictation|\(word.en)" : "dictation")
            .padding(.vertical, 16)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.white))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(checked ? (isRight ? Theme.green500 : Theme.red500) : Theme.line, lineWidth: 2)
            )
            .padding(.horizontal, 20)
    }

    private var given: String { typed.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Another word of the app that the learner typed by mistake ("weak" for "week").
    private func typedWord(_ word: Word) -> Word? {
        guard let other = store.word(normalized(typed)), other.id != word.id else { return nil }
        return other
    }

    private func notes(_ word: Word) -> [FeedbackNote] {
        let diff = SpellingDiff(typed: given, right: word.en)
        var mine = diff.typed.fontWeight(.heavy)
        if !diff.summary.isEmpty { mine = mine + Text("\n\(diff.summary)") }
        if let other = typedWord(word) { mine = mine + Text("\n“\(other.en)” nghĩa là: \(other.vi)").foregroundColor(Theme.muted) }
        let sound = word.ipa.isEmpty ? Text("") : Text(" \(word.ipa)").foregroundColor(Theme.muted)
        var list = [FeedbackNote(tone: .wrong, title: "BẠN GÕ", text: mine),
                    FeedbackNote(tone: .right, title: "ĐÁP ÁN",
                                 text: diff.right.fontWeight(.heavy) + Text(" \(word.emoji)") + sound + Text(" = \(word.vi)"),
                                 speak: word.en)]
        if let example = word.exampleNote(title: "VÍ DỤ") { list.append(example) }
        return list
    }

    private func mistakeExplain(_ word: Word) -> String {
        let summary = SpellingDiff(typed: given, right: word.en).summary
        return [summary, typedWord(word)?.noteLine ?? "", word.noteLine].filter { !$0.isEmpty }.joined(separator: "\n")
    }

    private func normalized(_ text: String) -> String {
        // Extra spaces inside ("ice  cream") or a final full stop do not make an answer wrong.
        var t = text.lowercased().replacingOccurrences(of: "’", with: "'")
        t = t.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.joined(separator: " ")
        while t.hasSuffix(".") { t.removeLast() }
        return t
    }

    private func check(_ word: Word) {
        guard !checked else { return }
        isRight = normalized(typed) == normalized(word.en)
        checked = true
        if isRight {
            correct += 1
            store.resolveMistake("dictation-\(word.id)")
        } else {
            // The keyboard makes room for the explanation.
            focused = false
            store.markForReview(word.id)
            let m = Mistake(id: "dictation-\(word.id)", source: .dictation, refID: word.id, quizKind: "listen",
                            question: "Nghe và gõ lại từ", prompt: "🔊 \(word.vi)",
                            yourAnswer: typed.trimmingCharacters(in: .whitespacesAndNewlines), rightAnswer: word.en,
                            explain: mistakeExplain(word), date: Date())
            wrong.append(m)
            store.recordMistake(m)
        }
        store.speak(word.en)
    }

    private func next() {
        typed = ""
        checked = false
        showHint = false
        if index + 1 < words.count {
            index += 1
            DispatchQueue.main.async { focused = true }
            speakCurrent()
        } else {
            focused = false
            // The lesson score is saved as soon as the first round ends.
            if !retryRound { store.finishActivity(.dictation, lesson: lesson, score: score) }
            finished = true
        }
    }

    private func speakCurrent() {
        guard words.indices.contains(index) else { return }
        let text = words[index].en
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { store.speak(text) }
    }

    private func restart() {
        words = lesson.words.shuffled()
        index = 0
        correct = 0
        typed = ""
        checked = false
        wrong = []
        retryRound = false
        finished = false
        speakCurrent()
    }

    /// Listen again to the words typed wrongly.
    private func retryWrong() {
        let again = wrong.compactMap { m in lesson.words.first { $0.id == m.refID } }
        guard !again.isEmpty else { return }
        words = again
        index = 0
        correct = 0
        typed = ""
        checked = false
        showHint = false
        wrong = []
        retryRound = true
        finished = false
        speakCurrent()
    }
}
