import SwiftUI

/// Which game to open, and whether it counts as today's challenge.
struct GameLaunch: Identifiable {
    let id = UUID()
    let kind: GameKind
    let daily: Bool
}

struct MiniGameHubView: View {
    @EnvironmentObject var store: AppStore
    @State private var launch: GameLaunch?

    /// Today's challenge rotates through the games by date.
    private var dailyKind: GameKind {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 0
        let kinds: [GameKind] = store.progress.games.trueFalseUnlocked ? GameKind.allCases : [.match, .unscramble, .listen]
        return kinds[day % kinds.count]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                dailyCard
                SectionHeader(title: "Trò chơi", note: "Dùng từ bạn đã học")
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12) {
                    ForEach(GameKind.allCases) { kind in
                        gameTile(kind)
                    }
                }
                Text("Chơi xong 1 game cũng tính là 1 hoạt động để tưới cây hôm nay 💧")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.muted)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Mini Game")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $launch) { l in
            GameRunner(kind: l.kind, daily: l.daily).environmentObject(store)
        }
    }

    private var dailyCard: some View {
        let done = store.dailyChallengeDone
        let kind = dailyKind
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("THỬ THÁCH HÔM NAY")
                    .font(.system(size: 12, weight: .heavy))
                    .tracking(1.2)
                    .foregroundColor(Color.white.opacity(0.85))
                Spacer()
                if done {
                    Label("Đã xong", systemImage: "checkmark.circle.fill")
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundColor(.white)
                }
            }
            HStack(spacing: 12) {
                Text(kind.emoji).font(.system(size: 44))
                VStack(alignment: .leading, spacing: 2) {
                    Text(kind.title)
                        .font(.system(size: 24, weight: .heavy))
                        .foregroundColor(.white)
                    Text(kind.subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(Color.white.opacity(0.9))
                }
            }
            Button(done ? "Chơi lại" : "Bắt đầu thử thách") {
                launch = GameLaunch(kind: kind, daily: !done)
            }
            .buttonStyle(SoftButtonStyle(foreground: Theme.purple500))
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: "8A63F0"), Theme.purple700], startPoint: .topLeading, endPoint: .bottomTrailing))
        )
        .padding(.top, 6)
    }

    private func gameTile(_ kind: GameKind) -> some View {
        let locked = kind == .trueFalse && !store.progress.games.trueFalseUnlocked
        return Button {
            if !locked { launch = GameLaunch(kind: kind, daily: false) }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(kind.emoji)
                        .font(.system(size: 26))
                        .frame(width: 48, height: 48)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(kind.tint.opacity(0.14)))
                    Spacer()
                    if locked {
                        Image(systemName: "lock.fill").foregroundColor(Theme.faint)
                    }
                }
                Text(kind.title)
                    .font(.system(size: 16, weight: .heavy))
                    .foregroundColor(locked ? Theme.faint : Theme.ink)
                Text(locked ? "Mở khi cây lên Cây non" : kind.subtitle)
                    .font(.system(size: 12.5))
                    .foregroundColor(Theme.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(store.best(kind) > 0 ? "🏆 Kỷ lục \(store.best(kind))" : "Chưa chơi")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(kind.tint)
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
                    InfoCard(emoji: "📚", title: "Chưa đủ từ để chơi", message: "Học thêm vài bài để có từ cho Mini Game nhé.")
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
