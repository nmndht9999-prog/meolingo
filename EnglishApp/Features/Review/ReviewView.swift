import SwiftUI

// MARK: - Review tab

/// Everything for going over what was learned: due cards, the mistake book, the card library and games.
struct ReviewView: View {
    @EnvironmentObject var store: AppStore
    @State private var reviewing = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    dueCard
                    HStack(spacing: 12) {
                        NavigationLink {
                            MistakesView()
                        } label: {
                            tile(icon: "📕", title: "Sổ câu sai", note: "\(store.progress.mistakes.count) câu")
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("review-mistakes")
                        NavigationLink {
                            CardLibraryView()
                        } label: {
                            tile(icon: "🗂️", title: "Kho thẻ từ", note: "\(store.progress.cards.count) thẻ")
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("review-library")
                    }
                    GamesSection()
                        .padding(.top, 6)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Ôn tập")
            .fullScreenCover(isPresented: $reviewing) {
                FlashcardSessionView(words: store.dueWords, mode: .review).environmentObject(store)
            }
        }
    }

    private var dueCard: some View {
        let due = store.dueWords.count
        return VStack(alignment: .leading, spacing: 10) {
            Text("CẦN ÔN HÔM NAY")
                .font(.system(size: 12, weight: .heavy))
                .tracking(1)
                .foregroundColor(Theme.blue700)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(due)")
                    .font(.system(size: 34, weight: .heavy))
                    .foregroundColor(Theme.ink)
                Text("thẻ")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Theme.muted)
            }
            Text(due == 0 ? "Bạn đã ôn hết thẻ đến hạn 🎉" : "Ôn đúng lúc giúp nhớ lâu hơn")
                .font(.system(size: 13.5))
                .foregroundColor(Theme.muted)
            Button(due == 0 ? "Đã ôn xong" : "Ôn ngay") { reviewing = true }
                .buttonStyle(ChunkyButtonStyle.blue.enabled(due > 0))
                .disabled(due == 0)
                .accessibilityIdentifier("review-start")
        }
        .padding(18)
        .cardStyle()
        .padding(.top, 6)
    }

    private func tile(icon: String, title: String, note: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(icon).font(.system(size: 26))
            Text(title)
                .font(.system(size: 16, weight: .heavy))
                .foregroundColor(Theme.ink)
            Text(note)
                .font(.system(size: 13))
                .foregroundColor(Theme.muted)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

// MARK: - Mistake book

/// Every answer given wrongly, until it is answered right. Words and grammar can be redone.
struct MistakesView: View {
    @EnvironmentObject var store: AppStore
    @State private var redoWords: [Mistake]?
    @State private var redoGrammar: [GrammarExercise]?
    @State private var confirmClear = false

    private var wordMistakes: [Mistake] { store.mistakes.filter { $0.source != .grammar } }
    private var grammarMistakes: [Mistake] { store.mistakes.filter { $0.source == .grammar } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if store.progress.mistakes.isEmpty {
                    InfoCard(emoji: "🎉", title: "Không có câu sai nào",
                             message: "Câu bạn làm sai trong Luyện tập, Nghe chép và Ngữ pháp sẽ được lưu ở đây để làm lại.")
                } else {
                    Text("Làm lại đúng thì câu sẽ tự rời sổ.")
                        .font(.system(size: 13.5))
                        .foregroundColor(Theme.muted)
                        .padding(.top, 6)
                    VStack(spacing: 10) {
                        Button("Làm lại từ vựng (\(wordMistakes.count))") {
                            redoWords = wordMistakes
                        }
                        .buttonStyle(SoftButtonStyle(background: Theme.blue700, foreground: .white, height: 44))
                        .disabled(wordMistakes.isEmpty)
                        .opacity(wordMistakes.isEmpty ? 0.4 : 1)
                        .accessibilityIdentifier("redo-words")
                        Button("Làm lại ngữ pháp (\(grammarMistakes.count))") {
                            let list = grammarMistakes.compactMap { store.grammarExercise($0.refID) }
                            if !list.isEmpty { redoGrammar = list }
                        }
                        .buttonStyle(SoftButtonStyle(background: Theme.blue700, foreground: .white, height: 44))
                        .disabled(grammarMistakes.isEmpty)
                        .opacity(grammarMistakes.isEmpty ? 0.4 : 1)
                        .accessibilityIdentifier("redo-grammar")
                    }
                    ForEach(store.mistakes) { m in
                        MistakeCard(mistake: m)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Sổ câu sai")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if !store.progress.mistakes.isEmpty {
                    Button("Xoá hết") { confirmClear = true }
                }
            }
        }
        .confirmationDialog("Xoá hết câu sai trong sổ?", isPresented: $confirmClear, titleVisibility: .visible) {
            Button("Xoá hết", role: .destructive) { store.clearMistakes() }
            Button("Huỷ", role: .cancel) {}
        }
        .fullScreenCover(isPresented: Binding(get: { redoWords != nil }, set: { if !$0 { redoWords = nil } })) {
            MistakeQuizView(mistakes: redoWords ?? []).environmentObject(store)
        }
        .fullScreenCover(isPresented: Binding(get: { redoGrammar != nil }, set: { if !$0 { redoGrammar = nil } })) {
            GrammarPracticeView(redo: redoGrammar ?? []).environmentObject(store)
        }
    }
}

/// Redo word mistakes as multiple-choice questions. A right answer takes the word out of the book.
struct MistakeQuizView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let mistakes: [Mistake]

    @State private var questions: [QuizQuestion] = []
    @State private var sources: [Mistake.Source] = []
    @State private var index = 0
    @State private var picked: String?
    @State private var checked = false
    @State private var correct = 0
    @State private var wrong: [Mistake] = []
    @State private var finished = false
    @State private var built = false

    private var score: Int { questions.isEmpty ? 0 : correct * 100 / questions.count }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if finished {
                SessionResultView(title: wrong.isEmpty ? "Đã sửa hết câu sai! 🎉" : "Vẫn còn câu sai",
                                  subtitle: "Đúng \(correct)/\(questions.count) câu.",
                                  score: score, passed: wrong.isEmpty,
                                  mistakes: wrong,
                                  onDone: { dismiss() })
            } else if questions.indices.contains(index) {
                quiz(questions[index])
            } else if built {
                VStack(spacing: 16) {
                    InfoCard(emoji: "📕", title: "Không còn từ để làm lại", message: "Các từ này không còn trong nội dung bài học.")
                    Button("Đóng") { dismiss() }.buttonStyle(ChunkyButtonStyle.blue)
                }
                .padding(20)
            }
        }
        .onAppear { if !built { build() } }
    }

    private func quiz(_ q: QuizQuestion) -> some View {
        VStack(spacing: 18) {
            SessionTopBar(progress: Double(index) / Double(questions.count), label: "\(index + 1)/\(questions.count)") { dismiss() }
            Text("LÀM LẠI CÂU SAI · \(index + 1)/\(questions.count)")
                .font(.system(size: 12.5, weight: .heavy))
                .tracking(1)
                .foregroundColor(Theme.blue700)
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
        var qs: [QuizQuestion] = []
        var src: [Mistake.Source] = []
        for m in mistakes {
            guard let word = store.word(m.refID) else { continue }
            let pool: [Word]
            if let topic = store.topic(ofWord: word.id) {
                pool = topic.allWords + store.words(level: topic.level)
            } else {
                pool = store.learnedWords
            }
            qs.append(QuizBuilder.question(for: word, kind: QuizQuestion.Kind(key: m.quizKind), pool: pool))
            src.append(m.source)
        }
        questions = qs
        sources = src
        built = true
    }

    private func check(_ q: QuizQuestion) {
        guard let picked = picked else { return }
        checked = true
        let source = sources.indices.contains(index) ? sources[index] : .practice
        if picked == q.answer {
            correct += 1
            store.resolveMistake("\(source.rawValue)-\(q.word.id)")
        } else {
            let m = q.mistake(picked: picked, source: source)
            wrong.append(m)
            store.recordMistake(m)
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
}
