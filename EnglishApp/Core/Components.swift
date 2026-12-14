import SwiftUI

struct ProgressRing: View {
    var value: Double
    var color: Color = Theme.green500
    var track: Color = Theme.line
    var lineWidth: CGFloat = 8

    var body: some View {
        ZStack {
            Circle().stroke(track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(max(0, min(1, value))))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

struct BarView: View {
    var value: Double
    var color: Color = Theme.green500
    var track: Color = Theme.line
    var height: CGFloat = 8

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(track)
                Capsule().fill(color).frame(width: geo.size.width * CGFloat(max(0, min(1, value))))
            }
        }
        .frame(height: height)
    }
}

struct StarsView: View {
    var count: Int
    var total = 3
    var size: CGFloat = 14

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<total, id: \.self) { i in
                Image(systemName: "star.fill")
                    .font(.system(size: size))
                    .foregroundColor(i < count ? Theme.gold : Color(hex: "D5DEEA"))
            }
        }
    }
}

/// Close button + progress bar + counter shown at the top of every study session.
struct SessionTopBar: View {
    var progress: Double
    var label: String
    var onClose: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Theme.muted)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(Color.white))
                    .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
            }
            .accessibilityIdentifier("session-close")
            BarView(value: progress, color: Theme.orange500, track: Color(hex: "DFE7F2"), height: 12)
            Text(label)
                .font(.system(size: 14, weight: .heavy))
                .foregroundColor(Theme.muted)
                .monospacedDigit()
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }
}

struct SpeakButton: View {
    @EnvironmentObject var store: AppStore
    let text: String
    var size: CGFloat = 44
    var slow: Bool?

    var body: some View {
        Button {
            store.speak(text, slow: slow)
        } label: {
            Image(systemName: slow == true ? "tortoise.fill" : "speaker.wave.2.fill")
                .font(.system(size: size * 0.4, weight: .bold))
                .foregroundColor(Theme.blue700)
                .frame(width: size, height: size)
                .background(Circle().fill(Theme.blue50))
        }
        .buttonStyle(.plain)
    }
}

/// Big square speaker button used in listening questions.
struct BigSpeakerButton: View {
    @EnvironmentObject var store: AppStore
    let text: String

    var body: some View {
        HStack(spacing: 18) {
            Button {
                store.speak(text, slow: false)
            } label: {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 46, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 116, height: 116)
                    .background(
                        RoundedRectangle(cornerRadius: 34, style: .continuous)
                            .fill(LinearGradient(colors: [Theme.blue700, Theme.blueLight], startPoint: .topLeading, endPoint: .bottomTrailing))
                    )
                    .background(RoundedRectangle(cornerRadius: 34, style: .continuous).fill(Theme.blue900).offset(y: 7))
            }
            .buttonStyle(.plain)
            Button {
                store.speak(text, slow: true)
            } label: {
                Text("🐢")
                    .font(.system(size: 26))
                    .frame(width: 54, height: 54)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.white))
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color(hex: "D6E2F1")).offset(y: 4))
            }
            .buttonStyle(.plain)
        }
    }
}

enum OptionState { case normal, selected, correct, wrong, dimmed }

struct OptionButton: View {
    let text: String
    let state: OptionState
    var fontSize: CGFloat = 19
    /// Accessibility identifiers used by the UI tests that record the demo.
    var isAnswer = false
    var testID: String? = nil
    let action: () -> Void

    private var colors: (bg: Color, border: Color, fg: Color) {
        switch state {
        case .normal: return (Color.white, Theme.line, Theme.ink)
        case .selected: return (Theme.blue50, Theme.blue500, Theme.blue700)
        case .correct: return (Theme.green50, Theme.green500, Theme.green700)
        case .wrong: return (Theme.red50, Theme.red500, Theme.red500)
        case .dimmed: return (Color.white, Theme.line, Theme.faint)
        }
    }

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: fontSize, weight: .heavy))
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.6)
                .foregroundColor(colors.fg)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, minHeight: 72)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(colors.bg))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(colors.border, lineWidth: 2))
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(colors.border.opacity(0.5)).offset(y: 4))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(testID ?? (isAnswer ? "answer" : "option"))
    }
}

/// Green/red panel shown after checking an answer.
struct FeedbackPanel: View {
    let correct: Bool
    var detail: String = ""
    let onNext: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                Text(correct ? "Chính xác!" : "Chưa đúng")
            }
            .font(.system(size: 21, weight: .heavy))
            .foregroundColor(correct ? Theme.green700 : Theme.red500)
            if !detail.isEmpty {
                Text(detail)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Theme.ink)
            }
            Button("Tiếp tục", action: onNext)
                .buttonStyle(correct ? ChunkyButtonStyle.green : ChunkyButtonStyle.red)
                .padding(.top, 4)
        }
        .padding(20)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((correct ? Theme.green50 : Theme.red50).ignoresSafeArea(edges: .bottom))
    }
}

/// End-of-session screen with the mascot.
struct SessionResultView: View {
    var title: String
    var subtitle: String
    var score: Int?
    var passed = true
    var buttonTitle = "Hoàn thành"
    var secondaryTitle: String?
    var onSecondary: (() -> Void)?
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Spacer()
            Image("Mascot")
                .resizable()
                .scaledToFit()
                .frame(height: 150)
                .rotationEffect(.degrees(passed ? 0 : -6))
            Text(title)
                .font(.system(size: 27, weight: .heavy))
                .foregroundColor(Theme.ink)
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(.system(size: 15))
                .foregroundColor(Theme.muted)
                .multilineTextAlignment(.center)
            if let score = score {
                ZStack {
                    ProgressRing(value: Double(score) / 100, color: passed ? Theme.green500 : Theme.orange500, lineWidth: 12)
                    Text("\(score)%")
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundColor(passed ? Theme.green700 : Theme.orange700)
                }
                .frame(width: 124, height: 124)
                .padding(.top, 6)
            }
            Spacer()
            Button(buttonTitle, action: onDone)
                .buttonStyle(ChunkyButtonStyle.blue)
            if let secondaryTitle = secondaryTitle, let onSecondary = onSecondary {
                Button(secondaryTitle, action: onSecondary)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Theme.blue700)
                    .padding(.top, 4)
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
    }
}

/// Section header: bold title + small note on the right.
struct SectionHeader: View {
    let title: String
    var note: String = ""

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.system(size: 19, weight: .heavy))
                .foregroundColor(Theme.ink)
            Spacer()
            Text(note)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.muted)
        }
        .padding(.top, 10)
    }
}

/// Coloured rounded square with an emoji (topic icons etc.).
struct EmojiTile: View {
    let emoji: String
    var tint: Color = Theme.blue500
    var size: CGFloat = 50

    var body: some View {
        Text(emoji)
            .font(.system(size: size * 0.52))
            .frame(width: size, height: size)
            .background(RoundedRectangle(cornerRadius: size * 0.3, style: .continuous).fill(tint.opacity(0.14)))
    }
}
