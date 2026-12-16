import SwiftUI

// MARK: - Learning Path, grammar tab

/// The grammar half of Learning Path: progress card, the 12-tense table and the lessons of one level.
struct GrammarPathSection: View {
    @EnvironmentObject var store: AppStore
    let level: String
    let filter: Int
    let query: String

    private var lessons: [GrammarLesson] { store.grammarLessons(level: level) }

    private var filtered: [GrammarLesson] {
        lessons.filter { lesson in
            let matches = query.isEmpty
                || lesson.title.localizedCaseInsensitiveContains(query)
                || lesson.subtitle.localizedCaseInsensitiveContains(query)
            guard matches else { return false }
            switch filter {
            case 1: return store.isGrammarStarted(lesson) && !store.isGrammarCompleted(lesson)
            case 2: return store.isGrammarCompleted(lesson)
            case 3: return !store.isGrammarStarted(lesson)
            default: return true
            }
        }
    }

    var body: some View {
        if !store.isLevelUnlocked(level) {
            InfoCard(emoji: "🔒", title: "Trình độ \(level) chưa mở",
                     message: "Học xong trình độ trước và đạt từ 80% bài kiểm tra để mở.")
        } else if lessons.isEmpty {
            tensesLink
            InfoCard(emoji: "✍️", title: "Ngữ pháp \(level) đang được soạn",
                     message: "Các bài dưới đây sẽ có trong bản cập nhật tới.")
            planned
        } else {
            summary
            tensesLink
            SectionHeader(title: "Các bài ngữ pháp", note: "\(lessons.count) bài")
            if filtered.isEmpty {
                Text("Không có bài phù hợp.")
                    .font(.system(size: 14))
                    .foregroundColor(Theme.muted)
                    .padding(.vertical, 20)
            }
            ForEach(filtered) { lesson in
                let unlocked = store.isGrammarUnlocked(lesson)
                NavigationLink {
                    GrammarLessonView(lesson: lesson)
                } label: {
                    GrammarRow(lesson: lesson, unlocked: unlocked)
                }
                .buttonStyle(.plain)
                .disabled(!unlocked)
                .accessibilityIdentifier("grammar-\(lesson.id)")
            }
        }
    }

    private var summary: some View {
        let done = store.grammarCompletedCount(level: level)
        return VStack(alignment: .leading, spacing: 6) {
            Text("Ngữ pháp \(level)")
                .font(.system(size: 18, weight: .heavy))
                .foregroundColor(Theme.ink)
            Text("\(done)/\(lessons.count) bài hoàn thành")
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundColor(Theme.muted)
            BarView(value: lessons.isEmpty ? 0 : Double(done) / Double(lessons.count),
                    color: Theme.blue500, height: 8)
                .padding(.top, 4)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var tensesLink: some View {
        NavigationLink {
            TensesView()
        } label: {
            HStack(spacing: 14) {
                EmojiTile(emoji: "🕰️", tint: Theme.purple500, size: 48)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Bảng 12 thì")
                        .font(.system(size: 16, weight: .heavy))
                        .foregroundColor(Theme.ink)
                    Text("Xem cả 12 thì và thì nào học ở trình độ nào")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.muted)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Theme.faint)
            }
            .padding(14)
            .cardStyle()
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("tenses-table")
    }

    @ViewBuilder
    private var planned: some View {
        let items = store.plannedGrammar(level: level)
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(items.indices, id: \.self) { i in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(i + 1)")
                            .font(.system(size: 13, weight: .heavy))
                            .foregroundColor(Theme.purple700)
                            .frame(width: 30, height: 30)
                            .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill(Theme.purple50))
                        Text(items[i])
                            .font(.system(size: 14.5, weight: .semibold))
                            .foregroundColor(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 9)
                    if i < items.count - 1 { Divider() }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .cardStyle()
        }
    }
}

struct GrammarRow: View {
    @EnvironmentObject var store: AppStore
    let lesson: GrammarLesson
    let unlocked: Bool

    var body: some View {
        HStack(spacing: 13) {
            badge
            VStack(alignment: .leading, spacing: 3) {
                Text(lesson.title)
                    .font(.system(size: 16, weight: .heavy))
                    .foregroundColor(unlocked ? Theme.ink : Theme.faint)
                Text(lesson.subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(Theme.muted)
            }
            Spacer(minLength: 4)
            status
        }
        .padding(12)
        .cardStyle()
    }

    private var badge: some View {
        let done = store.isGrammarCompleted(lesson)
        return ZStack {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(done ? Theme.green500 : Theme.purple50)
            if done {
                Image(systemName: "checkmark").font(.system(size: 17, weight: .heavy)).foregroundColor(.white)
            } else {
                Text("\(lesson.order)").font(.system(size: 16, weight: .heavy)).foregroundColor(Theme.purple700)
            }
        }
        .frame(width: 42, height: 42)
    }

    @ViewBuilder
    private var status: some View {
        if !unlocked {
            Image(systemName: "lock.fill").font(.system(size: 16)).foregroundColor(Theme.faint)
        } else if let score = store.grammarScore(lesson) {
            let done = score >= 80
            Text("\(score)%")
                .font(.system(size: 12.5, weight: .heavy))
                .foregroundColor(done ? Theme.green700 : Theme.orange700)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(done ? Theme.green50 : Theme.orange50))
        } else {
            Text("Mới")
                .font(.system(size: 12, weight: .heavy))
                .foregroundColor(Theme.purple700)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(Theme.purple50))
        }
    }
}

// MARK: - Lesson

/// Explanation screen: sections with formula and spoken examples, common mistakes, then the exercises.
struct GrammarLessonView: View {
    @EnvironmentObject var store: AppStore
    let lesson: GrammarLesson
    @State private var practising = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                hero
                ForEach(lesson.sections.indices, id: \.self) { i in
                    sectionCard(lesson.sections[i], number: i + 1)
                }
                if !lesson.mistakes.isEmpty { mistakes }
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 20)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Bài \(lesson.order)")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button("Làm bài tập · \(lesson.exercises.count) câu") { practising = true }
                .buttonStyle(ChunkyButtonStyle.purple)
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 12)
                .background(Theme.bg.opacity(0.96).ignoresSafeArea(edges: .bottom))
                .accessibilityIdentifier("grammar-start")
        }
        .fullScreenCover(isPresented: $practising) {
            GrammarPracticeView(lesson: lesson).environmentObject(store)
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("BÀI \(lesson.order) · \(lesson.level)")
                .font(.system(size: 12, weight: .heavy))
                .tracking(0.6)
                .foregroundColor(Theme.purple700)
            Text(lesson.title)
                .font(.system(size: 25, weight: .heavy))
                .foregroundColor(Theme.ink)
            Text(lesson.intro)
                .font(.system(size: 15))
                .foregroundColor(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
            if let score = store.grammarScore(lesson) {
                Text(score >= 80 ? "✓ Đã hoàn thành · cao nhất \(score)%" : "Điểm cao nhất \(score)% · cần 80% để hoàn thành")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(score >= 80 ? Theme.green700 : Theme.orange700)
                    .padding(.top, 2)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func sectionCard(_ section: GrammarSection, number: Int) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("\(number). \(section.heading)")
                .font(.system(size: 17, weight: .heavy))
                .foregroundColor(Theme.ink)
            if !section.text.isEmpty {
                Text(section.text)
                    .font(.system(size: 15))
                    .foregroundColor(Theme.ink.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !section.formula.isEmpty {
                VStack(alignment: .leading, spacing: 5) {
                    ForEach(section.formula, id: \.self) { line in
                        Text(line)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(Theme.purple700)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.purple50))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Theme.purple500.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                )
            }
            ForEach(section.examples, id: \.self) { example in
                HStack(alignment: .top, spacing: 10) {
                    SpeakButton(text: example.en, size: 32)
                    VStack(alignment: .leading, spacing: 2) {
                        highlighted(example.en, example.highlight)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Theme.ink)
                        Text(example.vi)
                            .font(.system(size: 13.5))
                            .foregroundColor(Theme.muted)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.top, 2)
            }
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var mistakes: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("⚠️ Lỗi hay gặp")
                .font(.system(size: 17, weight: .heavy))
                .foregroundColor(Theme.ink)
            ForEach(lesson.mistakes, id: \.self) { m in
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top, spacing: 6) {
                        Text("✗ \(m.wrong)").foregroundColor(Theme.red500).strikethrough()
                        Text("→").foregroundColor(Theme.muted)
                        Text("✓ \(m.right)").foregroundColor(Theme.green700)
                    }
                    .font(.system(size: 15, weight: .heavy))
                    Text(m.note)
                        .font(.system(size: 14))
                        .foregroundColor(Theme.ink.opacity(0.8))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(Theme.orange50, border: Color(hex: "FFDDB0"))
    }
}

/// The sentence with its key part in purple. Matches whole words only, so "are" is not found inside "parents".
func highlighted(_ text: String, _ part: String) -> Text {
    guard !part.isEmpty else { return Text(text) }
    let pattern = "(?<![A-Za-z])" + NSRegularExpression.escapedPattern(for: part) + "(?![A-Za-z])"
    guard let range = text.range(of: pattern, options: .regularExpression) ?? text.range(of: part) else {
        return Text(text)
    }
    return Text(String(text[..<range.lowerBound]))
        + Text(String(text[range])).foregroundColor(Theme.purple500)
        + Text(String(text[range.upperBound...]))
}

/// A choice or fill sentence with the answer put into the blank, in purple.
func filledSentence(_ ex: GrammarExercise) -> Text {
    let parts = ex.prompt.components(separatedBy: "___")
    guard parts.count == 2, let answer = ex.answers.first else { return Text(ex.sentence) }
    return Text(parts[0]) + Text(answer).foregroundColor(Theme.purple500) + Text(parts[1])
}

// MARK: - Exercises

struct GrammarPracticeView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    /// Nil when redoing mistakes from the mistake book: then no lesson score is saved.
    let lesson: GrammarLesson?
    let exercises: [GrammarExercise]

    init(lesson: GrammarLesson) {
        self.lesson = lesson
        self.exercises = lesson.exercises
    }

    init(redo exercises: [GrammarExercise]) {
        self.lesson = nil
        self.exercises = exercises
    }

    private struct Item: Identifiable {
        let id = UUID()
        let exercise: GrammarExercise
        let isReview: Bool
        let options: [String]
        let tiles: [String]
    }

    @State private var items: [Item] = []
    @State private var index = 0
    @State private var firstTryRight = 0
    @State private var checked = false
    @State private var isRight = false
    @State private var picked: String?
    @State private var typed = ""
    @State private var built: [Int] = []
    @State private var finished = false
    /// Exercises answered wrongly on the first try, listed on the result screen.
    @State private var wrong: [Mistake] = []
    @FocusState private var focused: Bool

    private var total: Int { exercises.count }
    private var score: Int { total == 0 ? 0 : firstTryRight * 100 / total }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if finished {
                if let lesson = lesson {
                    SessionResultView(
                        title: score >= 80 ? "Làm tốt lắm!" : "Cố thêm chút nữa!",
                        subtitle: "Đúng ngay lần đầu \(firstTryRight)/\(total) câu. " + (score >= 80
                            ? "Bạn đã hoàn thành bài “\(lesson.title)”."
                            : "Cần đạt từ 80% để hoàn thành bài. Đọc lại phần giải thích rồi làm lại nhé."),
                        score: score, passed: score >= 80,
                        secondaryTitle: score >= 80 ? nil : "Làm lại cả bài",
                        onSecondary: restart,
                        mistakes: wrong,
                        onDone: {
                            store.finishGrammar(lesson, score: score)
                            dismiss()
                        })
                } else {
                    SessionResultView(
                        title: wrong.isEmpty ? "Đã sửa hết câu sai! 🎉" : "Vẫn còn câu sai",
                        subtitle: "Đúng ngay lần đầu \(firstTryRight)/\(total) câu.",
                        score: score, passed: wrong.isEmpty,
                        mistakes: wrong,
                        onDone: { dismiss() })
                }
            } else if items.indices.contains(index) {
                question(items[index])
            }
        }
        .onAppear { if items.isEmpty { build() } }
    }

    private func question(_ item: Item) -> some View {
        let ex = item.exercise
        let mainCount = min(index + 1, total)
        return VStack(spacing: 16) {
            SessionTopBar(progress: Double(min(index, total)) / Double(max(total, 1)),
                          label: item.isReview ? "Xem lại" : "\(mainCount)/\(total)") { dismiss() }
            ScrollView {
                VStack(spacing: 16) {
                    Text(item.isReview ? "XEM LẠI CÂU SAI" : "NGỮ PHÁP · \(ex.kicker) · CÂU \(mainCount)/\(total)")
                        .font(.system(size: 12.5, weight: .heavy))
                        .tracking(1)
                        .foregroundColor(item.isReview ? Theme.orange700 : Theme.purple700)
                    Text(ex.instruction)
                        .font(.system(size: 22, weight: .heavy))
                        .foregroundColor(Theme.ink)
                    prompt(ex)
                    switch ex.type {
                    case .choice: choices(item)
                    case .fill: fillField(ex)
                    case .order: orderBoard(item)
                    }
                }
                .padding(.vertical, 4)
            }
            if checked {
                FeedbackPanel(correct: isRight,
                              detail: isRight ? ex.explain : "Đáp án: \(ex.sentence)\n\(ex.explain)",
                              onNext: next)
            } else {
                Button("Kiểm tra") { check(item) }
                    .buttonStyle(ChunkyButtonStyle.purple.enabled(canCheck(ex)))
                    .disabled(!canCheck(ex))
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                    .accessibilityIdentifier("grammar-check")
            }
        }
        .id(item.id)
    }

    @ViewBuilder
    private func prompt(_ ex: GrammarExercise) -> some View {
        if ex.type == .order {
            Text(ex.vi)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
        } else {
            VStack(spacing: 8) {
                HStack(alignment: .center, spacing: 10) {
                    if checked {
                        filledSentence(ex)
                    } else {
                        Text(ex.prompt.replacingOccurrences(of: "___", with: "_____"))
                            + (ex.cue.isEmpty ? Text("") : Text("  (\(ex.cue))").foregroundColor(Theme.muted))
                    }
                    if checked { SpeakButton(text: ex.sentence, size: 34) }
                }
                .font(.system(size: 21, weight: .bold))
                .foregroundColor(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(16)
                .frame(maxWidth: .infinity)
                .cardStyle()
                Text(ex.vi)
                    .font(.system(size: 14))
                    .foregroundColor(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 20)
        }
    }

    private func choices(_ item: Item) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 14) {
            ForEach(item.options, id: \.self) { option in
                OptionButton(text: option, state: state(of: option, answer: item.exercise.answers.first ?? ""),
                             fontSize: option.count > 12 ? 16 : 19,
                             isAnswer: option == item.exercise.answers.first) {
                    if !checked { picked = option }
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private func state(of option: String, answer: String) -> OptionState {
        if !checked { return option == picked ? .selected : .normal }
        if option == answer { return .correct }
        if option == picked { return .wrong }
        return .dimmed
    }

    private func fillField(_ ex: GrammarExercise) -> some View {
        TextField("Gõ đáp án", text: $typed)
            .font(.system(size: 24, weight: .bold))
            .multilineTextAlignment(.center)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .submitLabel(.done)
            .focused($focused)
            .disabled(checked)
            .onSubmit { if !checked, canCheck(ex) { check(items[index]) } }
            .padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.white))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(checked ? (isRight ? Theme.green500 : Theme.red500) : Theme.purple500, lineWidth: 2)
            )
            .padding(.horizontal, 20)
            .onAppear { focused = true }
            .accessibilityIdentifier("grammar-fill")
    }

    private func orderBoard(_ item: Item) -> some View {
        VStack(spacing: 18) {
            FlowLayout(spacing: 8) {
                ForEach(built, id: \.self) { i in
                    TileButton(text: item.tiles[i], used: false) {
                        if !checked { built.removeAll { $0 == i } }
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 100, alignment: .topLeading)
            .padding(.vertical, 10)
            .overlay(Rectangle().fill(Theme.line).frame(height: 2), alignment: .top)
            .overlay(Rectangle().fill(Theme.line).frame(height: 2), alignment: .bottom)
            FlowLayout(spacing: 9) {
                ForEach(item.tiles.indices, id: \.self) { i in
                    TileButton(text: item.tiles[i], used: built.contains(i)) {
                        if !checked, !built.contains(i) { built.append(i) }
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private func canCheck(_ ex: GrammarExercise) -> Bool {
        switch ex.type {
        case .choice: return picked != nil
        case .fill: return !typed.trimmingCharacters(in: .whitespaces).isEmpty
        case .order: return !built.isEmpty
        }
    }

    private func check(_ item: Item) {
        let ex = item.exercise
        switch ex.type {
        case .choice: isRight = ex.accepts(picked ?? "")
        case .fill: isRight = ex.accepts(typed)
        case .order: isRight = ex.accepts(built.map { item.tiles[$0] }.joined(separator: " "))
        }
        checked = true
        focused = false
        if !item.isReview {
            if isRight {
                firstTryRight += 1
                store.resolveMistake("grammar-\(ex.id)")
            } else {
                items.append(Item(exercise: ex, isReview: true, options: item.options.shuffled(), tiles: item.tiles.shuffled()))
                let given: String
                switch ex.type {
                case .choice: given = picked ?? ""
                case .fill: given = typed.trimmingCharacters(in: .whitespacesAndNewlines)
                case .order: given = built.map { item.tiles[$0] }.joined(separator: " ")
                }
                let m = Mistake(id: "grammar-\(ex.id)", source: .grammar, refID: ex.id, quizKind: "",
                                question: ex.instruction,
                                prompt: ex.type == .order ? ex.vi : ex.prompt + (ex.cue.isEmpty ? "" : "  (\(ex.cue))"),
                                yourAnswer: given, rightAnswer: ex.sentence, explain: ex.explain, date: Date())
                wrong.append(m)
                store.recordMistake(m)
            }
        }
        store.speak(ex.sentence)
    }

    private func next() {
        picked = nil
        typed = ""
        built = []
        checked = false
        isRight = false
        if index + 1 < items.count {
            index += 1
        } else {
            finished = true
        }
    }

    private func build() {
        items = exercises.map {
            Item(exercise: $0, isReview: false, options: $0.options.shuffled(), tiles: $0.tiles.shuffled())
        }
    }

    private func restart() {
        index = 0
        firstTryRight = 0
        picked = nil
        typed = ""
        built = []
        checked = false
        wrong = []
        finished = false
        build()
    }
}

/// A word tile for sentence ordering. A used tile keeps its place in the bank as an empty slot.
struct TileButton: View {
    let text: String
    let used: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(used ? .clear : Theme.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(used ? Color(hex: "E9EEF5") : Color.white)
                        .shadow(color: used ? .clear : Color(hex: "DCE4EE"), radius: 0, y: 3)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(used ? Color(hex: "E9EEF5") : Theme.line, lineWidth: 2)
                )
        }
        .buttonStyle(.plain)
        .disabled(used)
        .accessibilityIdentifier("tile|\(text)")
    }
}

/// Lays children out left to right, wrapping onto new lines.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(width: proposal.width ?? .infinity, subviews: subviews)
        let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))
        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in arrange(width: bounds.width, subviews: subviews) {
            var x = bounds.minX
            for i in row.indices {
                let size = subviews[i].sizeThatFits(.unspecified)
                subviews[i].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private struct Row {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func arrange(width: CGFloat, subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var row = Row()
        for i in subviews.indices {
            let size = subviews[i].sizeThatFits(.unspecified)
            let needed = row.indices.isEmpty ? size.width : row.width + spacing + size.width
            if needed > width, !row.indices.isEmpty {
                rows.append(row)
                row = Row()
            }
            row.width = row.indices.isEmpty ? size.width : row.width + spacing + size.width
            row.height = max(row.height, size.height)
            row.indices.append(i)
        }
        if !row.indices.isEmpty { rows.append(row) }
        return rows
    }
}

// MARK: - 12 tenses

/// All 12 tenses at a glance, each marked with the level that teaches it and opening its lesson when there is one.
struct TensesView: View {
    @EnvironmentObject var store: AppStore
    @State private var open: String?

    private let times = ["Hiện tại", "Quá khứ", "Tương lai"]
    private let aspects = ["Đơn", "Tiếp diễn", "Hoàn thành", "HT tiếp diễn"]

    private func tenses(_ time: String) -> [TenseInfo] { store.grammar.tenses.filter { $0.time == time } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("12 thì là 3 mốc thời gian ghép với 4 dạng. MeoLingo dạy dần theo trình độ: thì dùng nhiều và dễ học trước, thì hiếm gặp sau. Thì đã học xong có dấu ✓.")
                    .font(.system(size: 14.5))
                    .foregroundColor(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                overview
                ForEach(times, id: \.self) { time in
                    SectionHeader(title: time)
                    ForEach(tenses(time)) { tense in tenseCard(tense) }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Bảng 12 thì")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func isLearned(_ tense: TenseInfo) -> Bool {
        guard let lesson = store.grammarLesson(tense.lessonId) else { return false }
        return store.isGrammarCompleted(lesson)
    }

    private var overview: some View {
        Grid(horizontalSpacing: 6, verticalSpacing: 6) {
            GridRow {
                Text("")
                ForEach(aspects, id: \.self) { a in
                    Text(a)
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundColor(Theme.muted)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
            }
            ForEach(times, id: \.self) { time in
                GridRow {
                    Text(time)
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundColor(Theme.ink)
                        .frame(width: 62, alignment: .leading)
                    ForEach(tenses(time)) { tense in
                        Button {
                            withAnimation(.easeOut(duration: 0.2)) { open = tense.id }
                        } label: {
                            Text(isLearned(tense) ? "✓ \(tense.level)" : tense.level)
                                .font(.system(size: 13, weight: .heavy))
                                .foregroundColor(isLearned(tense) ? .white : levelColor(tense.level))
                                .frame(maxWidth: .infinity, minHeight: 38)
                                .background(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(isLearned(tense) ? Theme.green500 : levelColor(tense.level).opacity(0.12))
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(12)
        .cardStyle()
    }

    private func levelColor(_ code: String) -> Color { store.level(code)?.tint ?? Theme.purple500 }

    private func tenseCard(_ tense: TenseInfo) -> some View {
        let expanded = open == tense.id
        return VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.easeOut(duration: 0.2)) { open = expanded ? nil : tense.id }
            } label: {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tense.name)
                            .font(.system(size: 16, weight: .heavy))
                            .foregroundColor(Theme.ink)
                        Text(tense.en)
                            .font(.system(size: 13))
                            .foregroundColor(Theme.muted)
                    }
                    Spacer(minLength: 4)
                    if isLearned(tense) {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 20)).foregroundColor(Theme.green500)
                    }
                    Text(tense.level)
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundColor(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(levelColor(tense.level)))
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Theme.faint)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if expanded {
                Text(tense.formula)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Theme.purple700)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.purple50))
                Text(tense.use)
                    .font(.system(size: 14.5))
                    .foregroundColor(Theme.ink.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
                HStack(alignment: .top, spacing: 10) {
                    SpeakButton(text: tense.example, size: 32)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tense.example).font(.system(size: 15.5, weight: .bold)).foregroundColor(Theme.ink)
                        Text(tense.exampleVi).font(.system(size: 13.5)).foregroundColor(Theme.muted)
                    }
                }
                if let lesson = store.grammarLesson(tense.lessonId) {
                    NavigationLink {
                        GrammarLessonView(lesson: lesson)
                    } label: {
                        Text("Mở bài \(lesson.level) · \(lesson.order): \(lesson.title) →")
                            .font(.system(size: 14.5, weight: .heavy))
                            .foregroundColor(Theme.purple700)
                    }
                } else {
                    Text("Sẽ học ở trình độ \(tense.level).")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(Theme.faint)
                }
            }
        }
        .padding(14)
        .cardStyle()
    }
}
