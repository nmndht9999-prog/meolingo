import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: AppStore
    var openTab: (Int) -> Void

    @State private var openLesson: LessonRef?
    @State private var reviewing = false
    @State private var testLevel: LevelInfo?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    header
                    continueCard
                    Button {
                        openTab(3)
                    } label: {
                        FeatureBar(icon: "🔥",
                                   title: "Chuỗi \(store.progress.streak) ngày",
                                   subtitle: store.wateredToday ? "Hôm nay đã giữ chuỗi" : "Học 1 hoạt động để giữ chuỗi hôm nay",
                                   tint: Theme.flame, background: .white,
                                   badge: store.wateredToday ? "Đã giữ" : nil)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("home-streak")

                    Button {
                        if !store.dueWords.isEmpty { reviewing = true } else { openTab(2) }
                    } label: {
                        FeatureBar(icon: "🗂️",
                                   title: store.dueWords.isEmpty ? "Không có thẻ cần ôn" : "\(store.dueWords.count) thẻ cần ôn",
                                   subtitle: store.dueWords.isEmpty ? "Hôm nay đã ôn xong 🎉" : "Ôn đúng lúc để nhớ lâu hơn",
                                   tint: Theme.blue700, background: .white)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("home-review")

                    if !store.progress.mistakes.isEmpty {
                        NavigationLink {
                            MistakesView()
                        } label: {
                            FeatureBar(icon: "📕",
                                       title: "\(store.progress.mistakes.count) câu làm sai",
                                       subtitle: "Làm lại cho đến khi đúng",
                                       tint: Theme.blue700, background: .white)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("home-mistakes")
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Theme.bg.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $openLesson) { ref in
                LessonSheet(ref: ref).environmentObject(store)
            }
            .fullScreenCover(isPresented: $reviewing) {
                FlashcardSessionView(words: store.dueWords, mode: .review).environmentObject(store)
            }
            .fullScreenCover(item: $testLevel) { level in
                LevelTestView(level: level).environmentObject(store)
            }
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<11: return "Chào buổi sáng 👋"
        case 11..<14: return "Chào buổi trưa 👋"
        case 14..<18: return "Chào buổi chiều 👋"
        default: return "Chào buổi tối 👋"
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(greeting)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Theme.muted)
                Text("Hôm nay học gì nào?")
                    .font(.system(size: 25, weight: .heavy))
                    .foregroundColor(Theme.ink)
            }
            Spacer()
            HStack(spacing: 3) {
                Text("🔥")
                Text("\(store.progress.streak)")
                    .font(.system(size: 16, weight: .heavy))
                    .foregroundColor(Theme.flame)
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(Capsule().fill(Color(hex: "FFF1DC")))
            Image("Mascot")
                .resizable()
                .scaledToFill()
                .frame(width: 44, height: 44)
                .background(Theme.blue50)
                .clipShape(Circle())
        }
        .padding(.top, 10)
    }

    @ViewBuilder
    private var continueCard: some View {
        if let ref = store.continueLesson() {
            let lesson = ref.lesson
            let fraction = store.topicFraction(ref.topic)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text((store.isTopicStarted(ref.topic) ? "ĐANG HỌC" : "BẮT ĐẦU") + " · KHÓA \(ref.topic.level)")
                            .font(.system(size: 12, weight: .heavy))
                            .tracking(1.2)
                            .foregroundColor(Color.white.opacity(0.8))
                        Text(ref.topic.title)
                            .font(.system(size: 26, weight: .heavy))
                            .foregroundColor(.white)
                        Text("Bài \(ref.index + 1)/\(ref.topic.lessons.count) · \(lesson.title)")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Color.white.opacity(0.92))
                    }
                    Spacer()
                    ZStack {
                        ProgressRing(value: fraction, color: .white, track: Color.white.opacity(0.25), lineWidth: 8)
                        Text("\(Int(fraction * 100))%")
                            .font(.system(size: 16, weight: .heavy))
                            .foregroundColor(.white)
                    }
                    .frame(width: 66, height: 66)
                }
                Spacer(minLength: 12)
                HStack(alignment: .bottom) {
                    Text(ref.topic.emoji).font(.system(size: 52))
                    Spacer()
                    StarsView(count: store.lessonProgress(lesson.id).stars, size: 18)
                }
                Spacer(minLength: 12)
                Button {
                    openLesson = ref
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill")
                        Text("Tiếp tục học")
                    }
                }
                .buttonStyle(SoftButtonStyle())
                .accessibilityIdentifier("continue-lesson")
            }
            .padding(20)
            .frame(height: 262)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(LinearGradient(colors: [Theme.blue700, Theme.blueLight], startPoint: .topLeading, endPoint: .bottomTrailing))
            )
            .shadow(color: Theme.blue700.opacity(0.25), radius: 14, y: 8)
        } else {
            levelDoneCard
        }
    }

    @ViewBuilder
    private var levelDoneCard: some View {
        let code = store.progress.currentLevel
        VStack(alignment: .leading, spacing: 10) {
            Text("TRÌNH ĐỘ \(code)")
                .font(.system(size: 12, weight: .heavy))
                .tracking(1.2)
                .foregroundColor(Color.white.opacity(0.85))
            if store.canTakeLevelTest(code) {
                Text("Bạn đã học xong tất cả bài!")
                    .font(.system(size: 24, weight: .heavy))
                    .foregroundColor(.white)
                Text("Làm bài kiểm tra, đạt từ 80% để mở trình độ tiếp theo.")
                    .font(.system(size: 15))
                    .foregroundColor(Color.white.opacity(0.92))
                Spacer(minLength: 8)
                Button("Làm bài kiểm tra \(code)") {
                    testLevel = store.level(code)
                }
                .buttonStyle(SoftButtonStyle(foreground: Theme.blue700))
                .accessibilityIdentifier("home-level-test")
            } else {
                Text("Nội dung trình độ này đang được soạn")
                    .font(.system(size: 22, weight: .heavy))
                    .foregroundColor(.white)
                Text("Chọn khóa khác ở tab Khóa học, hoặc ôn thẻ và chơi trò chơi ở tab Ôn tập.")
                    .font(.system(size: 15))
                    .foregroundColor(Color.white.opacity(0.92))
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: 200, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(LinearGradient(colors: [Theme.blue700, Theme.blueLight], startPoint: .topLeading, endPoint: .bottomTrailing))
        )
    }
}

struct FeatureBar: View {
    let icon: String
    let title: String
    let subtitle: String
    let tint: Color
    let background: Color
    var badge: String?

    var body: some View {
        HStack(spacing: 14) {
            Text(icon)
                .font(.system(size: 28))
                .frame(width: 54, height: 54)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.white.opacity(0.9)))
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 17, weight: .heavy))
                    .foregroundColor(Theme.ink)
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(Theme.muted)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            if let badge = badge {
                Text(badge)
                    .font(.system(size: 13, weight: .heavy))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(tint))
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(tint)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(background))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Theme.line, lineWidth: 1))
    }
}
