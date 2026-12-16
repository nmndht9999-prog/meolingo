import SwiftUI
import UIKit

/// Say each word; it is graded on Cambridge-style pronunciation criteria (see `PronunciationAssessment`)
/// and 80% or more passes the word. 3 tries, then it can be skipped.
struct SpeakingView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let lesson: Lesson

    @StateObject private var checker = PronunciationChecker()
    @State private var words: [Word] = []
    @State private var index = 0
    @State private var attempt = 1
    @State private var lastScore: Int?
    @State private var passed = 0
    @State private var finished = false
    @State private var autoNext: DispatchWorkItem?
    @State private var showCriteria = false

    /// Band 4 of 5 on average: the Cambridge descriptors say "generally" clear and accurate.
    static let passMark = 80
    static let maxTries = 3

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if checker.authorized == false {
                permissionView
            } else if finished {
                SessionResultView(title: "Hoàn thành Luyện nói! 🎤",
                                  subtitle: "Bạn đọc đạt \(passed)/\(words.count) từ. Từ bỏ qua đã vào danh sách ôn.",
                                  score: words.isEmpty ? 0 : passed * 100 / words.count,
                                  passed: true,
                                  onDone: {
                    store.finishActivity(.speaking, lesson: lesson, score: words.isEmpty ? 0 : passed * 100 / words.count)
                    dismiss()
                })
            } else if words.indices.contains(index) {
                content(words[index])
            }
        }
        .onAppear {
            if words.isEmpty { words = lesson.words.shuffled() }
            if checker.authorized == nil { checker.requestAuthorization() }
        }
        .onDisappear {
            autoNext?.cancel()
            checker.cancel()
        }
        .sheet(isPresented: $showCriteria) { PronunciationCriteriaSheet() }
    }

    private func content(_ word: Word) -> some View {
        VStack(spacing: 16) {
            SessionTopBar(progress: Double(index) / Double(words.count), label: "\(index + 1)/\(words.count)") {
                checker.cancel()
                dismiss()
            }
            Text("LUYỆN NÓI · TỪ \(index + 1)/\(words.count)")
                .font(.system(size: 12.5, weight: .heavy))
                .tracking(1)
                .foregroundColor(Theme.green700)

            VStack(spacing: 8) {
                Text(word.emoji).font(.system(size: 52))
                Text(word.en)
                    .font(.system(size: 40, weight: .heavy))
                    .foregroundColor(Theme.ink)
                if !word.ipa.isEmpty {
                    Text(word.ipa).font(.system(size: 19)).foregroundColor(Theme.muted)
                }
                Text(word.vi).font(.system(size: 15, weight: .semibold)).foregroundColor(Theme.muted)
                Button {
                    store.speak(word.en)
                } label: {
                    Label("Nghe mẫu", systemImage: "speaker.wave.2.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Theme.blue700)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Theme.blue50))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("speak-listen")
                Button {
                    showCriteria = true
                } label: {
                    Label("Tiêu chí chấm (Cambridge)", systemImage: "info.circle")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(Theme.muted)
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity)
            .cardStyle(radius: 26)
            .padding(.horizontal, 20)

            resultArea(word)

            Spacer(minLength: 0)

            micButton
            Text(checker.phase == .listening ? "Đang nghe… chạm để dừng" : "Phát âm đạt \(Self.passMark)% trở lên để qua từ")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.muted)
                .padding(.bottom, 18)
        }
    }

    @ViewBuilder
    private func resultArea(_ word: Word) -> some View {
        if checker.phase == .listening {
            Waveform(level: checker.level)
                .frame(height: 70)
                .padding(.horizontal, 40)
        } else if let score = lastScore {
            let ok = score >= Self.passMark
            VStack(spacing: 10) {
                HStack(spacing: 14) {
                    ZStack {
                        ProgressRing(value: Double(score) / 100, color: ok ? Theme.green500 : Theme.orange500, lineWidth: 8)
                        Text("\(score)%")
                            .font(.system(size: 17, weight: .heavy))
                            .foregroundColor(ok ? Theme.green700 : Theme.orange700)
                    }
                    .frame(width: 66, height: 66)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(ok ? "Tuyệt vời! Phát âm chuẩn" : "Gần đúng rồi, thử lại nhé")
                            .font(.system(size: 17, weight: .heavy))
                            .foregroundColor(ok ? Theme.green700 : Theme.orange700)
                        Text(checker.heard.isEmpty ? "App chưa nghe rõ, hãy nói to và gần micro hơn." : "App nghe được: “\(checker.heard)”")
                            .font(.system(size: 13.5))
                            .foregroundColor(Theme.muted)
                    }
                    Spacer(minLength: 0)
                }
                if let a = checker.assessment {
                    CriteriaBands(assessment: a)
                }
                if ok {
                    Button("Từ tiếp theo") { advance() }
                        .buttonStyle(ChunkyButtonStyle.green)
                } else {
                    HStack(spacing: 10) {
                        Text("Lần thử \(attempt)/\(Self.maxTries)")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Theme.muted)
                        Spacer()
                        if attempt >= Self.maxTries {
                            Button("Bỏ qua từ này") {
                                store.markForReview(word.id)
                                advance()
                            }
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Theme.red500)
                        }
                    }
                }
            }
            .padding(16)
            .cardStyle(ok ? Theme.green50 : Theme.orange50, radius: 20, border: ok ? Color(hex: "BCEBCF") : Color(hex: "FFDDB0"))
            .padding(.horizontal, 20)
        }
    }

    private var micButton: some View {
        let listening = checker.phase == .listening
        return Button {
            toggleMic()
        } label: {
            Image(systemName: listening ? "stop.fill" : "mic.fill")
                .font(.system(size: 38, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 96, height: 96)
                .background(Circle().fill(listening ? Theme.red500 : Theme.green500))
                .background(Circle().fill(listening ? Color(hex: "B3292E") : Theme.green700).offset(y: 6))
                .overlay(Circle().stroke((listening ? Theme.red500 : Theme.green500).opacity(0.25), lineWidth: 14).scaleEffect(1.18))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("speak-mic")
        .disabled(lastScore != nil && lastScore! >= Self.passMark)
    }

    private func toggleMic() {
        if checker.phase == .listening {
            checker.stop()
            return
        }
        guard words.indices.contains(index) else { return }
        if lastScore != nil { attempt += 1 }
        lastScore = nil
        let word = words[index]
        checker.listen(for: word.en, ipa: word.ipa, alsoAccept: store.homophones(of: word)) { score, _ in
            lastScore = score
            if score >= Self.passMark {
                passed += 1
                let work = DispatchWorkItem { advance() }
                autoNext = work
                DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: work)
            }
        }
    }

    private func advance() {
        autoNext?.cancel()
        autoNext = nil
        checker.cancel()
        lastScore = nil
        attempt = 1
        if index + 1 < words.count {
            index += 1
        } else {
            finished = true
        }
    }

    private var permissionView: some View {
        VStack(spacing: 16) {
            Spacer()
            Text("🎤").font(.system(size: 60))
            Text("Cần quyền micro và nhận giọng nói")
                .font(.system(size: 22, weight: .heavy))
                .foregroundColor(Theme.ink)
                .multilineTextAlignment(.center)
            Text("MeoLingo dùng micro để nghe bạn phát âm và chấm điểm ngay trên máy. Hãy bật quyền trong Cài đặt.")
                .font(.system(size: 15))
                .foregroundColor(Theme.muted)
                .multilineTextAlignment(.center)
            Spacer()
            Button("Mở Cài đặt") {
                if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
            }
            .buttonStyle(ChunkyButtonStyle.green)
            Button("Để sau") { dismiss() }
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(Theme.blue700)
        }
        .padding(24)
    }
}

/// Simple animated bars that follow the microphone level.
struct Waveform: View {
    let level: CGFloat
    private let pattern: [CGFloat] = [0.3, 0.55, 0.8, 0.45, 1, 0.7, 0.35, 0.9, 0.6, 0.4, 0.85, 0.5, 0.75, 0.3, 0.65, 0.95, 0.45, 0.6, 0.35, 0.8]

    var body: some View {
        HStack(alignment: .center, spacing: 5) {
            ForEach(pattern.indices, id: \.self) { i in
                Capsule()
                    .fill(Theme.green500.opacity(0.85))
                    .frame(width: 5, height: 8 + 60 * pattern[i] * max(0.12, level))
            }
        }
        .animation(.easeOut(duration: 0.12), value: level)
    }
}

/// The three Cambridge pronunciation criteria that apply to one word, each as a 0–5 band.
struct CriteriaBands: View {
    let assessment: PronunciationAssessment

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            row("Dễ hiểu", band: assessment.intelligibility, note: assessment.intelligibilityNote)
            row("Từng âm", band: assessment.sounds, note: assessment.soundsNote)
            row("Trọng âm", band: assessment.stress, note: assessment.stressNote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ title: String, band: Int?, note: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(title)
                .font(.system(size: 13, weight: .heavy))
                .foregroundColor(Theme.ink)
                .frame(width: 72, alignment: .leading)
            HStack(spacing: 3) {
                ForEach(0..<5, id: \.self) { i in
                    Circle()
                        .fill(band.map { i < $0 } == true ? color(band ?? 0) : Color(hex: "DDE3EA"))
                        .frame(width: 8, height: 8)
                }
            }
            Text(note)
                .font(.system(size: 12.5))
                .foregroundColor(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func color(_ band: Int) -> Color {
        band >= 4 ? Theme.green500 : (band >= 3 ? Theme.orange500 : Theme.red500)
    }
}

/// What the speaking score is based on.
struct PronunciationCriteriaSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Điểm phát âm dựa trên các tiêu chí phát âm mà Cambridge English dùng khi chấm phần thi Nói. Mỗi tiêu chí được chấm theo thang 0–5.")
                        .font(.system(size: 15))
                        .foregroundColor(Theme.ink)
                    criterion("Dễ hiểu", "Người nghe nhận ra đúng từ bạn nói. App dùng bộ nhận giọng nói của iPhone làm người nghe.", "40%")
                    criterion("Từng âm", "Các nguyên âm, phụ âm được phát ra rõ ràng. App ước lượng qua độ chắc chắn khi nhận giọng.", "40%")
                    criterion("Trọng âm từ", "Nhấn đúng âm tiết, theo dấu ˈ trong phiên âm. Chỉ chấm từ có từ 2 âm tiết, khi app nghe rõ từng âm tiết.", "20%")
                    criterion("Trọng âm câu và ngữ điệu", "Hai tiêu chí này dành cho cả câu nên chưa chấm khi luyện từng từ.", "—")
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Mức đạt").font(.system(size: 16, weight: .heavy)).foregroundColor(Theme.ink)
                        Text("Từ \(SpeakingView.passMark)% trở lên, tương đương mức 4/5: phát âm nhìn chung rõ ràng và chính xác.")
                            .font(.system(size: 14))
                            .foregroundColor(Theme.muted)
                    }
                    Text("Đây là điểm ước lượng trên máy, giúp bạn luyện tập. Đây không phải điểm thi chính thức của Cambridge.")
                        .font(.system(size: 12.5))
                        .foregroundColor(Theme.faint)
                }
                .padding(20)
            }
            .navigationTitle("Tiêu chí chấm phát âm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Xong") { dismiss() } }
            }
        }
    }

    private func criterion(_ title: String, _ detail: String, _ weight: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title).font(.system(size: 16, weight: .heavy)).foregroundColor(Theme.ink)
                Spacer()
                Text(weight).font(.system(size: 13, weight: .bold)).foregroundColor(Theme.blue700)
            }
            Text(detail).font(.system(size: 14)).foregroundColor(Theme.muted)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(radius: 18)
    }
}
