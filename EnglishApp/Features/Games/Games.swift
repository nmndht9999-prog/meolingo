import SwiftUI

/// Header with close button, title and score used by every game.
struct GameHeader: View {
    let title: String
    let info: String
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Theme.muted)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(Color.white))
            }
            .accessibilityIdentifier("game-close")
            Text(title)
                .font(.system(size: 18, weight: .heavy))
                .foregroundColor(Theme.ink)
            Spacer()
            Text(info)
                .font(.system(size: 15, weight: .heavy))
                .foregroundColor(Theme.purple500)
                .monospacedDigit()
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(Theme.purple50))
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }
}

// MARK: - Ghép đôi (match words with meanings)

struct MatchGameView: View {
    let words: [Word]
    let onClose: () -> Void
    let onFinish: (Int) -> Void

    private struct Tile: Identifiable, Equatable {
        let id: String
        let wordId: String
        let text: String
    }

    @State private var rounds: [[Word]] = []
    @State private var roundIndex = 0
    @State private var left: [Tile] = []
    @State private var right: [Tile] = []
    @State private var pickedLeft: Tile?
    @State private var pickedRight: Tile?
    @State private var matched: Set<String> = []
    @State private var wrong: Set<String> = []
    @State private var points = 0
    @State private var seconds = 0
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 14) {
            GameHeader(title: "🧩 Ghép đôi", info: "\(points) điểm · \(seconds)s", onClose: onClose)
            Text("Vòng \(roundIndex + 1)/\(max(rounds.count, 1)) · Chạm một từ rồi chạm nghĩa của nó")
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundColor(Theme.muted)
            HStack(alignment: .top, spacing: 12) {
                VStack(spacing: 10) {
                    ForEach(left) { tile in tileButton(tile, isLeft: true) }
                }
                VStack(spacing: 10) {
                    ForEach(right) { tile in tileButton(tile, isLeft: false) }
                }
            }
            .padding(.horizontal, 18)
            Spacer()
        }
        .onAppear(perform: setup)
        .onReceive(timer) { _ in seconds += 1 }
    }

    private func tileButton(_ tile: Tile, isLeft: Bool) -> some View {
        let isMatched = matched.contains(tile.wordId)
        let isPicked = (isLeft ? pickedLeft : pickedRight) == tile
        let isWrong = wrong.contains(tile.id)
        let state: OptionState = isMatched ? .correct : (isWrong ? .wrong : (isPicked ? .selected : .normal))
        return OptionButton(text: tile.text, state: state, fontSize: isLeft ? 17 : 14.5, testID: (isLeft ? "L|" : "R|") + tile.wordId) {
            guard !isMatched else { return }
            if isLeft { pickedLeft = tile } else { pickedRight = tile }
            check()
        }
        .opacity(isMatched ? 0.45 : 1)
    }

    private func setup() {
        guard rounds.isEmpty else { return }
        // Rounds of up to 6; two words that share a meaning never sit in the same round,
        // otherwise one English word would match two Vietnamese tiles.
        var built: [[Word]] = []
        for word in words.prefix(12) {
            if let i = built.firstIndex(where: { $0.count < 6 && !$0.contains { MeaningOverlap.overlaps($0, word) } }) {
                built[i].append(word)
            } else {
                built.append([word])
            }
        }
        rounds = built.filter { $0.count >= 2 }
        loadRound()
    }

    private func loadRound() {
        guard rounds.indices.contains(roundIndex) else { return }
        let set = rounds[roundIndex]
        left = set.map { Tile(id: "l-\($0.id)", wordId: $0.id, text: $0.en) }.shuffled()
        right = set.map { Tile(id: "r-\($0.id)", wordId: $0.id, text: $0.vi) }.shuffled()
        matched = []
        pickedLeft = nil
        pickedRight = nil
    }

    private func check() {
        guard let l = pickedLeft, let r = pickedRight else { return }
        if l.wordId == r.wordId {
            matched.insert(l.wordId)
            points += 10
            pickedLeft = nil
            pickedRight = nil
            if matched.count == left.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { nextRound() }
            }
        } else {
            points = max(0, points - 3)
            wrong = [l.id, r.id]
            pickedLeft = nil
            pickedRight = nil
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { wrong = [] }
        }
    }

    private func nextRound() {
        if roundIndex + 1 < rounds.count {
            roundIndex += 1
            loadRound()
        } else {
            // A small bonus for speed.
            let bonus = max(0, 60 - seconds) / 3
            onFinish(points + bonus)
        }
    }
}

// MARK: - Xếp chữ (unscramble letters)

struct UnscrambleGameView: View {
    let words: [Word]
    let onClose: () -> Void
    let onFinish: (Int) -> Void

    private struct Letter: Identifiable, Equatable {
        let id: Int
        let char: Character
    }

    @State private var list: [Word] = []
    @State private var index = 0
    @State private var pool: [Letter] = []
    @State private var answer: [Letter] = []
    @State private var points = 0
    @State private var result: Bool?

    var body: some View {
        VStack(spacing: 16) {
            GameHeader(title: "🔤 Xếp chữ", info: "\(points) điểm", onClose: onClose)
            if list.indices.contains(index) {
                let word = list[index]
                Text("Từ \(index + 1)/\(list.count)")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(Theme.muted)
                Text(word.emoji).font(.system(size: 54))
                Text(word.vi)
                    .font(.system(size: 24, weight: .heavy))
                    .foregroundColor(Theme.ink)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                answerRow(word)
                letterGrid
                Spacer()
                if let ok = result {
                    FeedbackPanel(correct: ok, detail: "\(word.en) · \(word.vi)", onNext: next)
                } else {
                    HStack(spacing: 12) {
                        Button("Xoá") {
                            answer.removeAll()
                            pool = pool.sorted { $0.id < $1.id }.shuffled()
                        }
                        .buttonStyle(SoftButtonStyle(background: Theme.blue50))
                        Button("Bỏ qua") {
                            result = false
                        }
                        .buttonStyle(SoftButtonStyle(background: Theme.red50, foreground: Theme.red500))
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
        }
        .onAppear(perform: setup)
    }

    private func answerRow(_ word: Word) -> some View {
        let total = word.letters.count
        return HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { i in
                let letter: Letter? = i < answer.count ? answer[i] : nil
                Button {
                    if let l = letter, result == nil {
                        answer.removeAll { $0 == l }
                    }
                } label: {
                    Text(letter.map { String($0.char) } ?? "")
                        .font(.system(size: total > 8 ? 18 : 22, weight: .heavy))
                        .foregroundColor(Theme.ink)
                        .frame(width: total > 8 ? 28 : 36, height: 44)
                        .background(RoundedRectangle(cornerRadius: 10).fill(letter == nil ? Color(hex: "EEF2F8") : Color.white))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(result == nil ? Theme.line : (result == true ? Theme.green500 : Theme.red500), lineWidth: 2)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
    }

    private var letterGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 52), spacing: 10)], spacing: 10) {
            ForEach(pool) { letter in
                let used = answer.contains(letter)
                Button {
                    guard !used, result == nil else { return }
                    answer.append(letter)
                    checkIfFull()
                } label: {
                    Text(String(letter.char))
                        .font(.system(size: 24, weight: .heavy))
                        .foregroundColor(used ? Color.clear : Theme.orange700)
                        .frame(width: 52, height: 52)
                        .background(RoundedRectangle(cornerRadius: 14).fill(used ? Color(hex: "EEF2F8") : Theme.orange50))
                        .background(RoundedRectangle(cornerRadius: 14).fill(used ? Color.clear : Color(hex: "FFD9A8")).offset(y: 3))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("letter-\(letter.id)")
            }
        }
        .padding(.horizontal, 24)
    }

    private func setup() {
        guard list.isEmpty else { return }
        list = Array(words.filter { (3...10).contains($0.letters.count) }.prefix(8))
        if list.isEmpty { list = Array(words.prefix(5)) }
        loadWord()
    }

    private func loadWord() {
        guard list.indices.contains(index) else { return }
        let letters = Array(list[index].letters)
        var shuffled = letters.enumerated().map { Letter(id: $0.offset, char: $0.element) }
        if letters.count > 1 {
            repeat { shuffled.shuffle() } while shuffled.map({ $0.char }) == letters && Set(letters).count > 1
        }
        pool = shuffled
        answer = []
        result = nil
    }

    private func checkIfFull() {
        guard list.indices.contains(index) else { return }
        let target = list[index].letters
        guard answer.count == target.count else { return }
        let ok = String(answer.map { $0.char }) == target
        result = ok
        if ok { points += 10 }
    }

    private func next() {
        if index + 1 < list.count {
            index += 1
            loadWord()
        } else {
            onFinish(points)
        }
    }
}

// MARK: - Nghe & chọn (listen and choose)

struct ListenGameView: View {
    @EnvironmentObject var store: AppStore
    let words: [Word]
    let onClose: () -> Void
    let onFinish: (Int) -> Void

    @State private var questions: [QuizQuestion] = []
    @State private var index = 0
    @State private var picked: String?
    @State private var points = 0

    var body: some View {
        VStack(spacing: 18) {
            GameHeader(title: "🎧 Nghe & chọn", info: "\(points) điểm", onClose: onClose)
            if questions.indices.contains(index) {
                let q = questions[index]
                Text("Câu \(index + 1)/\(questions.count)")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(Theme.muted)
                QuestionPrompt(question: q)
                Spacer(minLength: 0)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 14) {
                    ForEach(q.options, id: \.self) { option in
                        OptionButton(text: option, state: state(option, q), isAnswer: option == q.answer) { choose(option, q) }
                    }
                }
                .padding(.horizontal, 20)
                Spacer(minLength: 0)
            }
        }
        .padding(.bottom, 24)
        .onAppear {
            guard questions.isEmpty else { return }
            questions = QuizBuilder.make(words: Array(words.prefix(10)), pool: words + store.words(level: store.progress.currentLevel), kinds: [.listen])
            speakCurrent()
        }
    }

    private func state(_ option: String, _ q: QuizQuestion) -> OptionState {
        guard let picked = picked else { return .normal }
        if option == q.answer { return .correct }
        return option == picked ? .wrong : .dimmed
    }

    private func choose(_ option: String, _ q: QuizQuestion) {
        guard picked == nil else { return }
        picked = option
        if option == q.answer { points += 10 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            picked = nil
            if index + 1 < questions.count {
                index += 1
                speakCurrent()
            } else {
                onFinish(points)
            }
        }
    }

    private func speakCurrent() {
        guard questions.indices.contains(index) else { return }
        let text = questions[index].word.en
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { store.speak(text, slow: false) }
    }
}

// MARK: - Đúng hay Sai (60-second true/false)

struct TrueFalseGameView: View {
    let words: [Word]
    let onClose: () -> Void
    let onFinish: (Int) -> Void

    @State private var word: Word?
    @State private var shown = ""
    @State private var isTrue = true
    @State private var left = 60
    @State private var points = 0
    @State private var combo = 0
    @State private var flash: Bool?
    @State private var done = false
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 18) {
            GameHeader(title: "⚡ Đúng hay Sai", info: "\(points) điểm", onClose: onClose)
            ZStack {
                ProgressRing(value: Double(left) / 60, color: left <= 10 ? Theme.red500 : Theme.green500, lineWidth: 8)
                Text("\(left)")
                    .font(.system(size: 24, weight: .heavy))
                    .foregroundColor(left <= 10 ? Theme.red500 : Theme.ink)
                    .monospacedDigit()
            }
            .frame(width: 74, height: 74)
            if combo >= 3 {
                Text("🔥 Combo x\(combo)")
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundColor(Theme.flame)
            }
            if let word = word {
                VStack(spacing: 12) {
                    Text(word.en)
                        .font(.system(size: 36, weight: .heavy))
                        .foregroundColor(Theme.blue700)
                        .multilineTextAlignment(.center)
                    Text("nghĩa là")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.muted)
                    Text(shown)
                        .font(.system(size: 26, weight: .heavy))
                        .foregroundColor(Theme.ink)
                        .multilineTextAlignment(.center)
                }
                .padding(24)
                .frame(maxWidth: .infinity, minHeight: 220)
                .background(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(flash == nil ? Color.white : (flash == true ? Theme.green50 : Theme.red50))
                )
                .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(Theme.line, lineWidth: 1))
                .padding(.horizontal, 20)
            }
            Spacer()
            HStack(spacing: 14) {
                Button("✗ Sai") { answer(false) }
                    .buttonStyle(ChunkyButtonStyle.red)
                Button("✓ Đúng") { answer(true) }
                    .buttonStyle(ChunkyButtonStyle.green)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .onAppear { if word == nil { nextCard() } }
        .onReceive(timer) { _ in
            guard !done else { return }
            if left > 0 { left -= 1 }
            if left == 0 {
                done = true
                onFinish(points)
            }
        }
    }

    private func nextCard() {
        guard let w = words.randomElement() else { return }
        word = w
        isTrue = Bool.random()
        if isTrue {
            shown = w.vi
        } else {
            // A "false" pair must really be false: skip synonyms and overlapping meanings ("chào" / "xin chào").
            shown = words.filter { $0.vi != w.vi && !MeaningOverlap.overlaps(w, $0) }.randomElement()?.vi ?? w.vi
            if shown == w.vi { isTrue = true }
        }
    }

    private func answer(_ said: Bool) {
        guard !done, word != nil else { return }
        let ok = said == isTrue
        if ok {
            combo += 1
            points += combo >= 3 ? 2 : 1
        } else {
            combo = 0
        }
        flash = ok
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { flash = nil }
        nextCard()
    }
}
