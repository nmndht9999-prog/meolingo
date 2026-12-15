import SwiftUI

struct LearningPathView: View {
    @EnvironmentObject var store: AppStore
    @State private var viewLevel = ""
    @State private var filter = 0
    @State private var query = ""
    @State private var showLevels = false
    @State private var testLevel: LevelInfo?
    /// 0 = vocabulary topics, 1 = grammar lessons.
    @State private var tab = 0

    private let filters = ["Tất cả", "Đang học", "Hoàn thành", "Mới"]

    private var level: String { viewLevel.isEmpty ? store.progress.currentLevel : viewLevel }

    private var filtered: [Topic] {
        store.topics(level: level).filter { topic in
            let matches = query.isEmpty
                || topic.title.localizedCaseInsensitiveContains(query)
                || topic.titleVi.localizedCaseInsensitiveContains(query)
            guard matches else { return false }
            switch filter {
            case 1: return store.isTopicStarted(topic) && !store.isTopicCompleted(topic)
            case 2: return store.isTopicCompleted(topic)
            case 3: return !store.isTopicStarted(topic)
            default: return true
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Picker("Nội dung", selection: $tab) {
                        Text("Từ vựng").tag(0)
                        Text("Ngữ pháp").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("path-tab")
                    chips
                    if tab == 1 {
                        GrammarPathSection(level: level, filter: filter, query: query)
                    } else {
                        content
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Learning Path")
            .searchable(text: $query, prompt: tab == 1 ? "Tìm bài ngữ pháp" : "Tìm chủ đề")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showLevels = true
                    } label: {
                        HStack(spacing: 4) {
                            Text(level).font(.system(size: 15, weight: .heavy))
                            Image(systemName: "chevron.down").font(.system(size: 11, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(store.level(level)?.tint ?? Theme.blue500))
                    }
                    .accessibilityIdentifier("level-picker")
                }
            }
            .sheet(isPresented: $showLevels) {
                LevelPickerSheet(selected: level, onSelect: { code in
                    viewLevel = code
                    store.setCurrentLevel(code)
                    showLevels = false
                }, onTest: { info in
                    showLevels = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { testLevel = info }
                })
                .environmentObject(store)
            }
            .fullScreenCover(item: $testLevel) { info in
                LevelTestView(level: info).environmentObject(store)
            }
        }
    }

    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(filters.indices, id: \.self) { i in
                    Button {
                        filter = i
                    } label: {
                        Text(filters[i])
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(filter == i ? .white : Theme.ink)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(filter == i ? Theme.blue700 : Color.white))
                            .overlay(Capsule().stroke(filter == i ? Color.clear : Theme.line, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if !store.isLevelUnlocked(level) {
            InfoCard(emoji: "🔒", title: "Trình độ \(level) chưa mở",
                     message: "Học xong trình độ trước và đạt từ 80% bài kiểm tra để mở.")
        } else if store.topics(level: level).isEmpty {
            InfoCard(emoji: "✍️", title: "Nội dung \(level) đang được soạn",
                     message: "Các chủ đề của trình độ này sẽ có trong bản cập nhật tới.")
        } else {
            if store.canTakeLevelTest(level) {
                testBanner
            }
            let inProgress = filtered.filter { store.isTopicStarted($0) && !store.isTopicCompleted($0) }
            if filter == 0 && query.isEmpty && !inProgress.isEmpty {
                SectionHeader(title: "Đang học")
                ForEach(inProgress) { topic in topicLink(topic) }
            }
            SectionHeader(title: "Tất cả chủ đề", note: "\(store.topics(level: level).count) chủ đề")
            if filtered.isEmpty {
                Text("Không có chủ đề phù hợp.")
                    .font(.system(size: 14))
                    .foregroundColor(Theme.muted)
                    .padding(.vertical, 20)
            }
            ForEach(filtered) { topic in topicLink(topic) }
        }
    }

    private func topicLink(_ topic: Topic) -> some View {
        NavigationLink {
            TopicDetailView(topic: topic)
        } label: {
            TopicRow(topic: topic)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("topic-\(topic.id)")
    }

    private var testBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            let counts = store.levelLessonCounts(level)
            Text(counts.done == counts.total ? "🎯 Bạn đã học xong trình độ \(level)!" : "🎯 Thử sức với bài kiểm tra \(level)")
                .font(.system(size: 17, weight: .heavy))
                .foregroundColor(Theme.ink)
            Text("Làm bài kiểm tra 30 câu, đạt từ 80% để mở trình độ tiếp theo.")
                .font(.system(size: 13.5))
                .foregroundColor(Theme.muted)
            Button("Làm bài kiểm tra \(level)") {
                testLevel = store.level(level)
            }
            .buttonStyle(ChunkyButtonStyle.orange)
        }
        .padding(16)
        .cardStyle(Theme.orange50, border: Color(hex: "FFDDB0"))
    }
}

struct InfoCard: View {
    let emoji: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 10) {
            Text(emoji).font(.system(size: 44))
            Text(title)
                .font(.system(size: 18, weight: .heavy))
                .foregroundColor(Theme.ink)
                .multilineTextAlignment(.center)
            Text(message)
                .font(.system(size: 14))
                .foregroundColor(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .cardStyle()
        .padding(.top, 10)
    }
}

struct TopicRow: View {
    @EnvironmentObject var store: AppStore
    let topic: Topic

    var body: some View {
        HStack(spacing: 14) {
            EmojiTile(emoji: topic.emoji, tint: topic.tint, size: 54)
            VStack(alignment: .leading, spacing: 3) {
                Text(topic.title)
                    .font(.system(size: 16.5, weight: .heavy))
                    .foregroundColor(Theme.ink)
                Text(topic.titleVi)
                    .font(.system(size: 13))
                    .foregroundColor(Theme.muted)
                Text("\(topic.lessons.count) bài · \(topic.allWords.count) từ · ⭐ \(store.stars(topic))/\(topic.lessons.count * 3)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Theme.faint)
            }
            Spacer(minLength: 4)
            status
        }
        .padding(14)
        .cardStyle()
    }

    @ViewBuilder
    private var status: some View {
        if store.isTopicCompleted(topic) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 26))
                .foregroundColor(Theme.green500)
        } else if store.isTopicStarted(topic) {
            ZStack {
                ProgressRing(value: store.topicFraction(topic), color: topic.tint, lineWidth: 5)
                Text("\(Int(store.topicFraction(topic) * 100))%")
                    .font(.system(size: 11, weight: .heavy))
                    .foregroundColor(Theme.ink)
            }
            .frame(width: 42, height: 42)
        } else {
            Text("Mới")
                .font(.system(size: 12, weight: .heavy))
                .foregroundColor(Theme.blue700)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(Theme.blue50))
        }
    }
}

struct LevelPickerSheet: View {
    @EnvironmentObject var store: AppStore
    let selected: String
    let onSelect: (String) -> Void
    let onTest: (LevelInfo) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Chọn trình độ")
                    .font(.system(size: 22, weight: .heavy))
                    .foregroundColor(Theme.ink)
                Text("Từ vựng theo danh sách Oxford 3000 & 5000")
                    .font(.system(size: 13.5))
                    .foregroundColor(Theme.muted)
                    .padding(.bottom, 4)
                ForEach(store.levels) { info in
                    row(info)
                }
            }
            .padding(20)
        }
        .presentationDetents([.large])
    }

    private func row(_ info: LevelInfo) -> some View {
        let unlocked = store.isLevelUnlocked(info.code)
        let passed = store.isLevelPassed(info.code)
        let counts = store.levelLessonCounts(info.code)
        let topicCount = store.topics(level: info.code).count
        let isCurrent = unlocked && !passed
        let soon = info.oxfordWords == 0
        let previous = store.levelIndex(info.code) > 0 ? store.levels[store.levelIndex(info.code) - 1].code : ""

        return Button {
            if unlocked { onSelect(info.code) }
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    Text(info.code)
                        .font(.system(size: 17, weight: .black))
                        .foregroundColor(.white)
                        .frame(width: 48, height: 48)
                        .background(RoundedRectangle(cornerRadius: 15, style: .continuous).fill(info.tint))
                        .opacity(unlocked ? 1 : 0.45)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(info.code) · \(info.name)")
                            .font(.system(size: 16, weight: .heavy))
                            .foregroundColor(unlocked ? Theme.ink : Color(hex: "8A97AA"))
                        Text(subtitle(info, topicCount: topicCount, counts: counts, unlocked: unlocked, previous: previous, soon: soon))
                            .font(.system(size: 12.5))
                            .foregroundColor(Theme.muted)
                    }
                    Spacer(minLength: 4)
                    trailing(passed: passed, unlocked: unlocked, isCurrent: isCurrent, soon: soon, counts: counts)
                }
                if isCurrent && counts.total > 0 {
                    BarView(value: Double(counts.done) / Double(counts.total),
                            color: counts.done == counts.total ? Theme.green500 : Theme.blue500,
                            track: Color(hex: "D6E6FB"), height: 7)
                    if store.canTakeLevelTest(info.code) {
                        Button {
                            onTest(info)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "flag.fill")
                                Text("Làm bài kiểm tra \(info.code) · cần đạt 80%")
                            }
                        }
                        .buttonStyle(ChunkyButtonStyle(top: Color(hex: "FFA329"), bottom: Color(hex: "EE7A0A"), edge: Color(hex: "B85A00"), height: 46))
                    }
                }
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(isCurrent ? Theme.blue50 : Color.white))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(info.code == selected ? Theme.blue500 : Theme.line, lineWidth: info.code == selected ? 2 : 1.5)
            )
        }
        .buttonStyle(.plain)
    }

    private func subtitle(_ info: LevelInfo, topicCount: Int, counts: (done: Int, total: Int), unlocked: Bool, previous: String, soon: Bool) -> String {
        if soon { return "Từ học thuật, thành ngữ" }
        if !unlocked { return "\(info.oxfordWords) từ · Mở khi qua bài kiểm tra \(previous)" }
        if topicCount == 0 { return "\(info.oxfordWords) từ · Nội dung đang soạn" }
        return "\(info.oxfordWords) từ · \(topicCount) chủ đề · Xong \(counts.done)/\(counts.total) bài"
    }

    @ViewBuilder
    private func trailing(passed: Bool, unlocked: Bool, isCurrent: Bool, soon: Bool, counts: (done: Int, total: Int)) -> some View {
        if passed {
            HStack(spacing: 3) {
                Image(systemName: "checkmark")
                Text("Đã qua")
            }
            .font(.system(size: 12.5, weight: .heavy))
            .foregroundColor(Theme.green700)
        } else if soon {
            Text("Sắp có")
                .font(.system(size: 12, weight: .heavy))
                .foregroundColor(Theme.faint)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(Capsule().fill(Color(hex: "F1F4F9")))
        } else if !unlocked {
            Image(systemName: "lock.fill").foregroundColor(Color(hex: "A3AFBF"))
        } else if isCurrent && counts.total > 0 {
            Text("\(Int(Double(counts.done) / Double(counts.total) * 100))%")
                .font(.system(size: 15, weight: .heavy))
                .foregroundColor(Theme.blue700)
        }
    }
}
