import SwiftUI

/// Which game to open, and whether it counts as today's challenge.
struct GameLaunch: Identifiable {
    let id = UUID()
    let kind: GameKind
    let daily: Bool
}

/// Games block of the Review tab: today's challenge and the four games.
struct GamesSection: View {
    @EnvironmentObject var store: AppStore
    @State private var launch: GameLaunch?

    /// Today's challenge rotates through the games by date.
    private var dailyKind: GameKind {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 0
        let kinds: [GameKind] = store.isTrueFalseUnlocked ? GameKind.allCases : [.match, .unscramble, .listen]
        return kinds[day % kinds.count]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Trò chơi", note: "Dùng từ bạn đã học")
            dailyCard
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12) {
                ForEach(GameKind.allCases) { kind in
                    gameTile(kind)
                }
            }
            Text("Chơi xong 1 game cũng tính là 1 hoạt động để giữ chuỗi hôm nay 🔥")
                .font(.system(size: 13))
                .foregroundColor(Theme.muted)
        }
        .fullScreenCover(item: $launch) { l in
            GameRunner(kind: l.kind, daily: l.daily).environmentObject(store)
        }
    }

    private var dailyCard: some View {
        let done = store.dailyChallengeDone
        let kind = dailyKind
        return HStack(spacing: 12) {
            Text(kind.emoji)
                .font(.system(size: 30))
                .frame(width: 52, height: 52)
                .background(RoundedRectangle(cornerRadius: 15, style: .continuous).fill(Theme.blue50))
            VStack(alignment: .leading, spacing: 2) {
                Text(done ? "Thử thách hôm nay · đã xong" : "Thử thách hôm nay")
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundColor(done ? Theme.green700 : Theme.blue700)
                Text(kind.title)
                    .font(.system(size: 17, weight: .heavy))
                    .foregroundColor(Theme.ink)
                Text(kind.subtitle)
                    .font(.system(size: 12.5))
                    .foregroundColor(Theme.muted)
            }
            Spacer(minLength: 4)
            Button(done ? "Chơi lại" : "Chơi") {
                launch = GameLaunch(kind: kind, daily: !done)
            }
            .buttonStyle(SoftButtonStyle(background: Theme.blue700, foreground: .white, height: 40))
            .frame(width: 92)
            .accessibilityIdentifier("game-daily")
        }
        .padding(14)
        .cardStyle()
    }

    private func gameTile(_ kind: GameKind) -> some View {
        let locked = kind == .trueFalse && !store.isTrueFalseUnlocked
        return Button {
            if !locked { launch = GameLaunch(kind: kind, daily: false) }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(kind.emoji)
                        .font(.system(size: 26))
                        .frame(width: 48, height: 48)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.blue50))
                    Spacer()
                    if locked {
                        Image(systemName: "lock.fill").foregroundColor(Theme.faint)
                    }
                }
                Text(kind.title)
                    .font(.system(size: 16, weight: .heavy))
                    .foregroundColor(locked ? Theme.faint : Theme.ink)
                Text(locked ? "Chưa mở" : kind.subtitle)
                    .font(.system(size: 12.5))
                    .foregroundColor(Theme.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(store.best(kind) > 0 ? "🏆 Kỷ lục \(store.best(kind))" : "Chưa chơi")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Theme.blue700)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("game-\(kind.rawValue)")
    }
}

/// Opens a game with words, then shows the result.
struct GameRunner: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let kind: GameKind
    let daily: Bool

    @State private var words: [Word] = []
    @State private var score: Int?
    @State private var previousBest = 0
    @State private var round = 0

    /// Learned words first; if fewer than 8, words of the current level fill in.
    private func pickWords() -> [Word] {
        var pool = store.learnedWords
        if pool.count < 8 {
            let extra = store.words(level: store.progress.currentLevel).filter { w in !pool.contains { $0.id == w.id } }
            pool += extra.prefix(16 - pool.count)
        }
        return pool.shuffled()
    }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if let score = score {
                SessionResultView(title: score > previousBest && previousBest > 0 ? "Kỷ lục mới! 🏆" : "Hết giờ chơi! 🎉",
                                  subtitle: "Điểm: \(score) · Kỷ lục: \(max(score, previousBest))" + (daily ? "\nĐã hoàn thành thử thách hôm nay." : ""),
                                  buttonTitle: "Xong",
                                  secondaryTitle: "Chơi lại",
                                  onSecondary: restart,
                                  onDone: { dismiss() })
            } else if words.count < 4 {
                VStack(spacing: 16) {
                    InfoCard(emoji: "📚", title: "Chưa đủ từ để chơi", message: "Học thêm vài bài để có từ để chơi nhé.")
                    Button("Đóng") { dismiss() }.buttonStyle(ChunkyButtonStyle.blue)
                }
                .padding(20)
            } else {
                game.id(round)
            }
        }
        .onAppear {
            if words.isEmpty {
                previousBest = store.best(kind)
                words = pickWords()
            }
        }
    }

    @ViewBuilder
    private var game: some View {
        switch kind {
        case .match: MatchGameView(words: words, onClose: { dismiss() }, onFinish: finish)
        case .unscramble: UnscrambleGameView(words: words, onClose: { dismiss() }, onFinish: finish)
        case .listen: ListenGameView(words: words, onClose: { dismiss() }, onFinish: finish)
        case .trueFalse: TrueFalseGameView(words: words, onClose: { dismiss() }, onFinish: finish)
        }
    }

    private func finish(_ points: Int) {
        store.recordGame(kind, score: points)
        if daily { store.completeDailyChallenge() }
        score = points
    }

    private func restart() {
        previousBest = store.best(kind)
        words = pickWords()
        score = nil
        round += 1
    }
}
