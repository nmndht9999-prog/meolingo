import SwiftUI

/// Profile tab: daily streak, what has been learned, badges and settings.
struct ProfileView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    hero
                    todayCard
                    SectionHeader(title: "7 ngày qua", note: "Kỷ lục \(store.progress.bestStreak) ngày")
                    weekRow
                    SectionHeader(title: "Kết quả học")
                    stats
                    SectionHeader(title: "Huy hiệu", note: "\(store.progress.badges.count) huy hiệu")
                    badges
                    SectionHeader(title: "Cài đặt")
                    settings
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Cá nhân")
        }
    }

    private var stats: some View {
        let learned = store.progress.cards.count
        let lessons = store.progress.lessons.values.filter { $0.isCompleted }.count
        let grammar = store.progress.grammar.values.filter { $0 >= 80 }.count
        return HStack(spacing: 10) {
            stat("\(learned)", "Từ đã học")
            stat("\(lessons)", "Bài từ vựng")
            stat("\(grammar)", "Bài ngữ pháp")
            stat(store.progress.currentLevel, "Khóa đang học")
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 20, weight: .heavy))
                .foregroundColor(Theme.blue700)
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Theme.muted)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, minHeight: 64)
        .padding(.vertical, 8)
        .cardStyle(radius: 16)
    }

    private var settings: some View {
        VStack(spacing: 0) {
            Toggle(isOn: Binding(get: { store.progress.settings.slowSpeech },
                                 set: { value in store.updateSettings { $0.slowSpeech = value } })) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Đọc chậm").font(.system(size: 15.5, weight: .bold)).foregroundColor(Theme.ink)
                    Text("Giọng đọc chậm hơn để dễ nghe").font(.system(size: 12.5)).foregroundColor(Theme.muted)
                }
            }
            .padding(.vertical, 10)
            Divider()
            Toggle(isOn: Binding(get: { store.progress.settings.cardsEnglishFirst },
                                 set: { value in store.updateSettings { $0.cardsEnglishFirst = value } })) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Thẻ hiện tiếng Anh trước").font(.system(size: 15.5, weight: .bold)).foregroundColor(Theme.ink)
                    Text("Tắt để thẻ hiện nghĩa tiếng Việt trước").font(.system(size: 12.5)).foregroundColor(Theme.muted)
                }
            }
            .padding(.vertical, 10)
        }
        .tint(Theme.blue700)
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .cardStyle()
    }

    private var hero: some View {
        VStack(spacing: 6) {
            Text("🔥").font(.system(size: 64))
            Text("\(store.progress.streak) ngày liên tiếp")
                .font(.system(size: 26, weight: .heavy))
                .foregroundColor(Theme.flame)
            Text(store.progress.streak == 0 ? "Học hôm nay để bắt đầu chuỗi mới" : "Học mỗi ngày để giữ chuỗi")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Theme.muted)
        }
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity)
        .cardStyle(Color(hex: "FFF6E8"), radius: 28, border: Color(hex: "FFDDB0"))
    }

    private var todayCard: some View {
        let done = store.wateredToday
        return HStack(spacing: 12) {
            Text(done ? "✅" : "⏳")
                .font(.system(size: 24))
                .frame(width: 46, height: 46)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
            VStack(alignment: .leading, spacing: 2) {
                Text(done ? "Hôm nay đã giữ chuỗi" : "Hôm nay chưa giữ chuỗi")
                    .font(.system(size: 16, weight: .heavy))
                    .foregroundColor(Theme.ink)
                Text(done ? "Giỏi lắm! Hẹn gặp lại ngày mai." : "Học xong 1 hoạt động hoặc ôn 10 thẻ (đã ôn \(store.todayCardsCount)/10)")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.muted)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .cardStyle(Theme.blue50, border: Color(hex: "DCE9FB"))
    }

    private var weekRow: some View {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let days = (0..<7).reversed().compactMap { cal.date(byAdding: .day, value: -$0, to: today) }
        let names = ["CN", "T2", "T3", "T4", "T5", "T6", "T7"]
        return HStack {
            ForEach(days, id: \.self) { day in
                let done = store.wasWatered(day)
                let isToday = cal.isDateInToday(day)
                VStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(done ? Theme.flame : Color(hex: "F1F4F9"))
                            .frame(width: 36, height: 36)
                        if done {
                            Text("🔥").font(.system(size: 16))
                        } else if isToday {
                            Circle().stroke(Theme.blue500, style: StrokeStyle(lineWidth: 2, dash: [4, 3])).frame(width: 36, height: 36)
                        }
                    }
                    Text(isToday ? "Hôm nay" : names[cal.component(.weekday, from: day) - 1])
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(isToday ? Theme.blue700 : Theme.muted)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 6)
        .cardStyle()
    }

    @ViewBuilder
    private var badges: some View {
        if store.progress.badges.isEmpty {
            Text("Chưa có huy hiệu. Học ngày đầu tiên để nhận huy hiệu Khởi đầu!")
                .font(.system(size: 13.5))
                .foregroundColor(Theme.muted)
                .padding(16)
                .frame(maxWidth: .infinity)
                .cardStyle()
        } else {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 10)], spacing: 10) {
                ForEach(store.progress.badges, id: \.self) { badge in
                    VStack(spacing: 4) {
                        Text("🏅").font(.system(size: 28))
                        Text(badge)
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundColor(Theme.ink)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, minHeight: 86)
                    .cardStyle(Color(hex: "FFFBEF"), radius: 16, border: Color(hex: "FBE7B5"))
                }
            }
        }
    }
}
