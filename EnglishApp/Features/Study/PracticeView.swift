import SwiftUI

/// Prompt area shared by Practice, the listening game and the level test.
struct QuestionPrompt: View {
    let question: QuizQuestion

    var body: some View {
        VStack(spacing: 14) {
            Text(question.instruction)
                .font(.system(size: 22, weight: .heavy))
                .foregroundColor(Theme.ink)
                .multilineTextAlignment(.center)
            switch question.kind {
            case .meaning:
                HStack(spacing: 12) {
                    Text(question.word.en)
                        .font(.system(size: 36, weight: .heavy))
                        .foregroundColor(Theme.blue700)
                    SpeakButton(text: question.word.en, size: 44)
                }
                if !question.word.ipa.isEmpty {
                    Text(question.word.ipa).font(.system(size: 17)).foregroundColor(Theme.muted)
                }
            case .word:
                Text(question.word.emoji).font(.system(size: 56))
                Text(question.word.vi)
                    .font(.system(size: 28, weight: .heavy))
                    .foregroundColor(Theme.blue700)
                    .multilineTextAlignment(.center)
            case .fill:
                Text(question.word.blankedExample ?? "")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(Theme.ink)
                    .multilineTextAlignment(.center)
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .cardStyle()
                Text(question.word.exampleVi)
                    .font(.system(size: 14))
                    .foregroundColor(Theme.muted)
                    .multilineTextAlignment(.center)
            case .listen:
                BigSpeakerButton(text: question.word.en)
                    .padding(.vertical, 8)
            }
        }
        .padding(.horizontal, 20)
    }
}

struct PracticeView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let lesson: Lesson

    @State private var questions: [QuizQuestion] = []
    @State private var index = 0
    @State private var picked: String?
    @State private var checked = false
    @State private var correct = 0
    @State private var finished = false

    private var score: Int { questions.isEmpty ? 0 : correct * 100 / questions.count }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if finished {
                SessionResultView(title: score >= 80 ? "Làm tốt lắm! ⭐⭐" : "Cố thêm chút nữa!",
                                  subtitle: score >= 80 ? "Bạn đã mở Nghe chép cho bài này." : (AppStore.unlockAll ? "Từ sai đã vào danh sách ôn, làm lại để nhớ lâu hơn." : "Cần đạt từ 80% để mở Nghe chép. Từ sai đã vào danh sách ôn."),
                                  score: score, passed: score >= 80,
                                  secondaryTitle: score >= 80 ? nil : "Làm lại",
                                  onSecondary: restart,
                                  onDone: {
                    store.finishActivity(.practice, lesson: lesson, score: score)
                    dismiss()
                })
            } else if questions.indices.contains(index) {
                quiz(questions[index])
            }
        }
        .onAppear { if questions.isEmpty { build() } }
    }

    private func quiz(_ q: QuizQuestion) -> some View {
        VStack(spacing: 18) {
            SessionTopBar(progress: Double(index) / Double(questions.count), label: "\(index + 1)/\(questions.count)") { dismiss() }
            Text("LUYỆN TẬP · CÂU \(index + 1)/\(questions.count)")
                .font(.system(size: 12.5, weight: .heavy))
                .tracking(1)
                .foregroundColor(Theme.orange700)
            QuestionPrompt(question: q)
            Spacer(minLength: 0)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 14) {
                ForEach(q.options, id: \.self) { option in
                    OptionButton(text: option, state: state(of: option, in: q), fontSize: q.kind == .meaning ? 17 : 20, isAnswer: option == q.answer) {
                        if !checked { picked = option }
                    }
                }
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 0)
            if checked {
                FeedbackPanel(correct: picked == q.answer,
                              detail: picked == q.answer ? "\(q.word.en) = \(q.word.vi)" : "Đáp án: \(q.answer)",
                              onNext: next)
            } else {
                Button("Kiểm tra") { check(q) }
                    .buttonStyle(ChunkyButtonStyle.blue.enabled(picked != nil))
                    .disabled(picked == nil)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
            }
        }
        .onAppear { if q.kind == .listen { store.speak(q.word.en) } }
        .id(q.id)
    }

    private func state(of option: String, in q: QuizQuestion) -> OptionState {
        if !checked { return option == picked ? .selected : .normal }
        if option == q.answer { return .correct }
        if option == picked { return .wrong }
        return .dimmed
    }

    private func build() {
        let pool = store.distractorPool(for: lesson)
        questions = QuizBuilder.make(words: lesson.words.shuffled(), pool: pool, kinds: [.meaning, .word, .fill, .listen])
    }

    private func check(_ q: QuizQuestion) {
        guard let picked = picked else { return }
        checked = true
        if picked == q.answer {
            correct += 1
        } else {
            store.markForReview(q.word.id)
        }
        store.speak(q.word.en)
    }

    private func next() {
        picked = nil
        checked = false
        if index + 1 < questions.count {
            index += 1
        } else {
            finished = true
        }
    }

    private func restart() {
        index = 0
        correct = 0
        picked = nil
        checked = false
        finished = false
        build()
    }
}
