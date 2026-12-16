import SwiftUI

/// Study programmes shown in the Courses tab. Only CEFR has content for now; TOEIC and IELTS keep their place.
enum CourseProgram: String, CaseIterable, Identifiable {
    case cefr, toeic, ielts

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cefr: return "CEFR"
        case .toeic: return "TOEIC"
        case .ielts: return "IELTS"
        }
    }

    var subtitle: String {
        switch self {
        case .cefr: return "Khung tham chiếu châu Âu, 6 khóa A1 → C2. Từ vựng theo Oxford 3000 & 5000, C2 theo Academic Word List."
        case .toeic: return "Tiếng Anh trong công việc: nghe và đọc theo đề TOEIC Listening & Reading."
        case .ielts: return "Tiếng Anh học thuật: 4 kỹ năng Nghe, Nói, Đọc, Viết theo đề IELTS."
        }
    }

    var isAvailable: Bool { self == .cefr }
}

// MARK: - Courses tab

struct CoursesView: View {
    @EnvironmentObject var store: AppStore
    @State private var program: CourseProgram = .cefr

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Picker("Chương trình", selection: $program) {
                        ForEach(CourseProgram.allCases) { p in
                            Text(p.title).tag(p)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("course-program")
                    Text(program.subtitle)
                        .font(.system(size: 13.5))
                        .foregroundColor(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    if program.isAvailable {
                        ForEach(store.levels) { info in
                            NavigationLink {
                                CourseDetailView(code: info.code)
                            } label: {
                                CourseRow(info: info)
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("course-\(info.code)")
                        }
                    } else {
                        InfoCard(emoji: "🗓️", title: "Khóa \(program.title) sắp có",
                                 message: "Nội dung đang được soạn theo tài liệu chính thống. Khi xong, các khóa sẽ hiện ở đây.")
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Khóa học")
        }
    }
}

/// One CEFR course in the list: code, name, size and progress.
struct CourseRow: View {
    @EnvironmentObject var store: AppStore
    let info: LevelInfo

    var body: some View {
        let unlocked = store.isLevelUnlocked(info.code)
        let passed = store.isLevelPassed(info.code)
        let current = store.progress.currentLevel == info.code
        let counts = store.levelLessonCounts(info.code)
        let topics = store.topics(level: info.code).count
        let grammar = store.grammarLessons(level: info.code).count
        let fraction = counts.total == 0 ? 0 : Double(counts.done) / Double(counts.total)

        return HStack(spacing: 14) {
            Text(info.code)
                .font(.system(size: 17, weight: .black))
                .foregroundColor(current ? .white : Theme.blue700)
                .frame(width: 50, height: 50)
                .background(RoundedRectangle(cornerRadius: 15, style: .continuous).fill(current ? Theme.blue700 : Theme.blue50))
            VStack(alignment: .leading, spacing: 4) {
                Text(info.name)
                    .font(.system(size: 16.5, weight: .heavy))
                    .foregroundColor(unlocked ? Theme.ink : Theme.faint)
                Text("\(topics) chủ đề · \(grammar) bài ngữ pháp")
                    .font(.system(size: 12.5))
                    .foregroundColor(Theme.muted)
                BarView(value: fraction, color: Theme.blue500, height: 6)
            }
            Spacer(minLength: 4)
            if passed {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(Theme.green500)
            } else if !unlocked {
                Image(systemName: "lock.fill").foregroundColor(Theme.faint)
            } else if current {
                Text("Đang học")
                    .font(.system(size: 11.5, weight: .heavy))
                    .foregroundColor(Theme.blue700)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Theme.blue50))
            } else {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Theme.faint)
            }
        }
        .padding(14)
        .cardStyle(border: current ? Theme.blue500 : Theme.line)
    }
}

// MARK: - One course

/// A CEFR course: vocabulary topics, grammar lessons and the level test, side by side.
struct CourseDetailView: View {
    @EnvironmentObject var store: AppStore
    let code: String

    /// 0 = vocabulary, 1 = grammar, 2 = level test.
    @State private var section = 0
    @State private var filter = 0
    @State private var query = ""
    @State private var testLevel: LevelInfo?

    private let filters = ["Tất cả", "Đang học", "Hoàn thành", "Mới"]

    private var filtered: [Topic] {
        store.topics(level: code).filter { topic in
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
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                header
                Picker("Nội dung", selection: $section) {
                    Text("Từ vựng").tag(0)
                    Text("Ngữ pháp").tag(1)
                    Text("Kiểm tra").tag(2)
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("course-section")
                if section < 2 { chips }
                switch section {
                case 0: vocabulary
                case 1: GrammarPathSection(level: code, filter: filter, query: query)
                default: testSection
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Khóa \(code)")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, prompt: section == 1 ? "Tìm bài ngữ pháp" : "Tìm chủ đề")
        .onAppear { store.setCurrentLevel(code) }
        .fullScreenCover(item: $testLevel) { info in
            LevelTestView(level: info).environmentObject(store)
        }
    }

    private var header: some View {
        let counts = store.levelLessonCounts(code)
        let percent = counts.total == 0 ? 0 : counts.done * 100 / counts.total
        return HStack(spacing: 14) {
            Text(code)
                .font(.system(size: 20, weight: .black))
                .foregroundColor(.white)
                .frame(width: 58, height: 58)
                .background(RoundedRectangle(cornerRadius: 17, style: .continuous).fill(Theme.blue700))
            VStack(alignment: .leading, spacing: 3) {
                Text(store.level(code)?.name ?? code)
                    .font(.system(size: 22, weight: .heavy))
                    .foregroundColor(Theme.ink)
                Text("Xong \(counts.done)/\(counts.total) bài từ vựng · \(percent)%")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.muted)
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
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
    private var vocabulary: some View {
        if !store.isLevelUnlocked(code) {
            InfoCard(emoji: "🔒", title: "Khóa \(code) chưa mở",
                     message: "Học xong khóa trước và đạt từ 80% bài kiểm tra để mở.")
        } else if store.topics(level: code).isEmpty {
            InfoCard(emoji: "✍️", title: "Từ vựng \(code) đang được soạn",
                     message: "Các chủ đề của khóa này sẽ có trong bản cập nhật tới.")
        } else {
            SectionHeader(title: "Chủ đề", note: "\(store.topics(level: code).count) chủ đề")
            if filtered.isEmpty {
                Text("Không có chủ đề phù hợp.")
                    .font(.system(size: 14))
                    .foregroundColor(Theme.muted)
                    .padding(.vertical, 20)
            }
            ForEach(filtered) { topic in
                NavigationLink {
                    TopicDetailView(topic: topic)
                } label: {
                    TopicRow(topic: topic)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("topic-\(topic.id)")
            }
        }
    }

    @ViewBuilder
    private var testSection: some View {
        let counts = store.levelLessonCounts(code)
        let passed = store.isLevelPassed(code)
        let attempts = store.progress.levelTestAttempts[code] ?? 0
        let canStart = counts.total > 0 && (store.canTakeLevelTest(code) || passed)
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Text(passed ? "✅" : "🎯").font(.system(size: 28))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Bài kiểm tra \(code)")
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundColor(Theme.ink)
                    Text(passed ? "Bạn đã qua khóa này" : (attempts == 0 ? "Chưa làm" : "Đã làm \(attempts) lần"))
                        .font(.system(size: 13))
                        .foregroundColor(passed ? Theme.green700 : Theme.muted)
                }
            }
            Text("30 câu: 10 câu từ vựng, 10 câu nghe, 10 câu nói. Đạt từ 80% để qua khóa và mở khóa tiếp theo.")
                .font(.system(size: 14))
                .foregroundColor(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            if canStart {
                Button(passed ? "Làm lại bài kiểm tra" : "Bắt đầu bài kiểm tra") {
                    testLevel = store.level(code)
                }
                .buttonStyle(ChunkyButtonStyle.blue)
                .padding(.top, 4)
                .accessibilityIdentifier("course-test")
            } else {
                Text(counts.total == 0 ? "Khóa này chưa có nội dung để kiểm tra." : "Học xong tất cả bài từ vựng của khóa để mở bài kiểm tra.")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(Theme.muted)
            }
        }
        .padding(16)
        .cardStyle()
        .padding(.top, 4)
    }
}

// MARK: - Shared rows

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
            EmojiTile(emoji: topic.emoji, size: 52)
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
                .font(.system(size: 24))
                .foregroundColor(Theme.green500)
        } else if store.isTopicStarted(topic) {
            ZStack {
                ProgressRing(value: store.topicFraction(topic), color: Theme.blue500, lineWidth: 5)
                Text("\(Int(store.topicFraction(topic) * 100))%")
                    .font(.system(size: 11, weight: .heavy))
                    .foregroundColor(Theme.ink)
            }
            .frame(width: 42, height: 42)
        } else {
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Theme.faint)
        }
    }
}
