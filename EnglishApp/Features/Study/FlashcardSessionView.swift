import SwiftUI

enum FlashcardMode {
    case lesson(Lesson)
    case review
    case deck
}

/// Flip-card study with spaced repetition ratings (Chưa nhớ / Hơi nhớ / Đã nhớ).
struct FlashcardSessionView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let mode: FlashcardMode

    @State private var queue: [Word]
    @State private var total: Int
    @State private var known = 0
    @State private var reviewed = 0
    @State private var flipped = false
    @State private var finished = false

    init(words: [Word], mode: FlashcardMode) {
        self.mode = mode
        let ordered: [Word]
        if case .lesson = mode { ordered = words } else { ordered = words.shuffled() }
        _queue = State(initialValue: ordered)
        _total = State(initialValue: words.count)
    }

    private var englishFirst: Bool { store.progress.settings.cardsEnglishFirst }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if finished || queue.isEmpty {
                SessionResultView(title: total == 0 ? "Không có thẻ nào" : "Xong rồi! 🎉",
                                  subtitle: total == 0 ? "Hôm nay không có thẻ cần ôn." : "Bạn đã học \(total) thẻ, \(reviewed) lượt lật thẻ.",
                                  onDone: complete)
            } else {
                VStack(spacing: 18) {
                    SessionTopBar(progress: Double(known) / Double(max(total, 1)), label: "\(known)/\(total)") { dismiss() }
                    Text(modeLabel)
                        .font(.system(size: 12.5, weight: .heavy))
                        .tracking(1)
                        .foregroundColor(Theme.blue700)
                    card(queue[0])
                        .padding(.horizontal, 22)
                    if flipped {
                        ratingButtons(queue[0])
                            .padding(.horizontal, 20)
                    } else {
                        Button("Lật thẻ") { flip() }
                            .buttonStyle(ChunkyButtonStyle.blue)
                            .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 20)
            }
        }
        .onAppear { speakFront() }
    }

    private var modeLabel: String {
        switch mode {
        case .lesson(let lesson): return "THẺ TỪ · \(lesson.title.uppercased())"
        case .review: return "ÔN TẬP HÔM NAY"
        case .deck: return "ÔN BỘ THẺ"
        }
    }

    private func card(_ word: Word) -> some View {
        ZStack {
            front(word).opacity(flipped ? 0 : 1)
            back(word)
                .opacity(flipped ? 1 : 0)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(RoundedRectangle(cornerRadius: 30, style: .continuous).fill(Color.white))
        .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).stroke(Theme.line, lineWidth: 1))
        .shadow(color: Theme.blue900.opacity(0.08), radius: 16, y: 8)
        .rotation3DEffect(.degrees(flipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))
        .animation(.spring(response: 0.45, dampingFraction: 0.82), value: flipped)
        .onTapGesture { flip() }
    }

    @ViewBuilder
    private func front(_ word: Word) -> some View {
        VStack(spacing: 14) {
            Spacer()
            Text(word.emoji).font(.system(size: 70))
            if englishFirst {
                Text(word.en)
                    .font(.system(size: 40, weight: .heavy))
                    .foregroundColor(Theme.ink)
                    .multilineTextAlignment(.center)
                if !word.ipa.isEmpty {
                    Text(word.ipa).font(.system(size: 18)).foregroundColor(Theme.muted)
                }
                SpeakButton(text: word.en, size: 52)
            } else {
                Text(word.vi)
                    .font(.system(size: 32, weight: .heavy))
                    .foregroundColor(Theme.ink)
                    .multilineTextAlignment(.center)
                if !word.pos.isEmpty {
                    Text(word.pos).font(.system(size: 16, weight: .semibold)).foregroundColor(Theme.muted)
                }
            }
            Spacer()
            Text("Chạm vào thẻ để lật")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.faint)
                .padding(.bottom, 18)
        }
        .padding(.horizontal, 20)
    }

    @ViewBuilder
    private func back(_ word: Word) -> some View {
        VStack(spacing: 12) {
            Spacer()
            if !word.pos.isEmpty {
                Text(word.pos)
                    .font(.system(size: 13, weight: .heavy))
                    .foregroundColor(Theme.blue700)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Theme.blue50))
            }
            if englishFirst {
                Text(word.vi)
                    .font(.system(size: 30, weight: .heavy))
                    .foregroundColor(Theme.ink)
                    .multilineTextAlignment(.center)
            } else {
                Text(word.en)
                    .font(.system(size: 38, weight: .heavy))
                    .foregroundColor(Theme.ink)
                if !word.ipa.isEmpty {
                    Text(word.ipa).font(.system(size: 18)).foregroundColor(Theme.muted)
                }
                SpeakButton(text: word.en, size: 48)
            }
            if !word.example.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .top) {
                        Text(word.example)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Theme.ink)
                        Spacer(minLength: 6)
                        SpeakButton(text: word.example, size: 34)
                    }
                    Text(word.exampleVi)
                        .font(.system(size: 14))
                        .foregroundColor(Theme.muted)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.bg))
                .padding(.top, 6)
            }
            Spacer()
        }
        .padding(.horizontal, 20)
    }

    private func ratingButtons(_ word: Word) -> some View {
        HStack(spacing: 10) {
            rateButton("Chưa nhớ", note: "Xem lại ngay", color: Theme.red500, bg: Theme.red50) { rate(.again) }
                .accessibilityIdentifier("rate-again")
            rateButton("Hơi nhớ", note: "1 ngày", color: Theme.orange700, bg: Theme.orange50) { rate(.hard) }
                .accessibilityIdentifier("rate-hard")
            rateButton("Đã nhớ", note: store.goodIntervalText(word.id), color: Theme.green700, bg: Theme.green50) { rate(.good) }
                .accessibilityIdentifier("rate-good")
        }
    }

    private func rateButton(_ title: String, note: String, color: Color, bg: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Text(title).font(.system(size: 16, weight: .heavy))
                Text(note).font(.system(size: 11.5, weight: .semibold)).opacity(0.8)
            }
            .foregroundColor(color)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(bg))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(color.opacity(0.35), lineWidth: 1.5))
        }
        .buttonStyle(.plain)
    }

    private func flip() {
        flipped.toggle()
        if flipped && !englishFirst, let word = queue.first { store.speak(word.en) }
    }

    private func rate(_ rating: CardRating) {
        guard !queue.isEmpty else { return }
        let word = queue.removeFirst()
        store.rate(word.id, rating)
        reviewed += 1
        if rating == .again {
            queue.append(word)
        } else {
            known += 1
        }
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) { flipped = false }
        if queue.isEmpty {
            finished = true
        } else {
            speakFront()
        }
    }

    private func speakFront() {
        if englishFirst, let word = queue.first { store.speak(word.en) }
    }

    private func complete() {
        switch mode {
        case .lesson(let lesson):
            store.finishActivity(.cards, lesson: lesson)
        case .review, .deck:
            store.cardsReviewed(reviewed)
        }
        dismiss()
    }
}
