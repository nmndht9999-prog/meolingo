import SwiftUI

/// Bottom sheet for one lesson: pick Thẻ từ / Luyện tập / Nghe chép / Luyện nói, set options, start.
struct LessonSheet: View {
    @EnvironmentObject var store: AppStore
    let ref: LessonRef
    @State private var selected: LessonActivity = .cards
    @State private var running: LessonActivity?

    var body: some View {
        let lesson = ref.lesson
        let p = store.lessonProgress(lesson.id)
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Bài \(ref.index + 1) · \(lesson.title)")
                        .font(.system(size: 22, weight: .heavy))
                        .foregroundColor(Theme.ink)
                    Text("\(lesson.titleVi) · \(lesson.words.count) từ · \(ref.topic.title)")
                        .font(.system(size: 13.5))
                        .foregroundColor(Theme.muted)
                }
                Spacer()
                StarsView(count: p.stars, size: 20)
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12) {
                ForEach(LessonActivity.allCases) { activity in
                    tile(activity, lesson: lesson, progress: p)
                }
            }

            Text(selected.hint)
                .font(.system(size: 13.5))
                .foregroundColor(Theme.muted)

            options

            Spacer(minLength: 0)

            let open = store.isActivityUnlocked(selected, in: lesson)
            Button {
                running = selected
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: open ? "play.fill" : "lock.fill")
                    Text(open ? "Bắt đầu · \(selected.title)" : "Hoàn thành bước trước để mở")
                }
            }
            .buttonStyle(ChunkyButtonStyle.blue.enabled(open))
            .disabled(!open)
            .accessibilityIdentifier("activity-start")
        }
        .padding(20)
        .padding(.top, 10)
        .presentationDetents([.fraction(0.85), .large])
        .onAppear { selected = firstOpenActivity(lesson) }
        .fullScreenCover(item: $running) { activity in
            ActivityRunner(activity: activity, lesson: lesson).environmentObject(store)
        }
    }

    private func firstOpenActivity(_ lesson: Lesson) -> LessonActivity {
        let p = store.lessonProgress(lesson.id)
        for a in LessonActivity.allCases where !p.isDone(a) && store.isActivityUnlocked(a, in: lesson) {
            return a
        }
        return .cards
    }

    private func tile(_ activity: LessonActivity, lesson: Lesson, progress p: LessonProgress) -> some View {
        let open = store.isActivityUnlocked(activity, in: lesson)
        let done = p.isDone(activity)
        let isSelected = selected == activity
        let status: String = {
            if !open { return "Chưa mở" }
            if done { return "Đã xong" }
            if activity == .practice && p.practiceBest > 0 { return "Cao nhất \(p.practiceBest)%" }
            return "Chưa học"
        }()

        return Button {
            selected = activity
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: activity.icon)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(open ? activity.tint : Color(hex: "B8C3D2")))
                    Spacer()
                    if done {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(Theme.green500).font(.system(size: 20))
                    } else if !open {
                        Image(systemName: "lock.fill").foregroundColor(Theme.faint)
                    }
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(activity.title)
                        .font(.system(size: 16, weight: .heavy))
                        .foregroundColor(open ? Theme.ink : Theme.faint)
                    Text("\(activity.subtitle) · \(status)")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(Theme.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(isSelected ? activity.tint.opacity(0.1) : Color.white))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isSelected ? activity.tint : Theme.line, lineWidth: isSelected ? 2 : 1.5)
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("activity-\(activity.rawValue)")
    }

    @ViewBuilder
    private var options: some View {
        switch selected {
        case .cards:
            optionRow("Chiều thẻ") {
                Picker("Chiều thẻ", selection: Binding(
                    get: { store.progress.settings.cardsEnglishFirst },
                    set: { value in store.updateSettings { $0.cardsEnglishFirst = value } })) {
                    Text("Anh → Việt").tag(true)
                    Text("Việt → Anh").tag(false)
                }
                .pickerStyle(.segmented)
            }
        case .dictation:
            optionRow("Tốc độ") { speedPicker }
            optionRow("Giọng") { accentPicker }
        case .speaking:
            optionRow("Giọng mẫu") { accentPicker }
        case .practice:
            EmptyView()
        }
    }

    private var speedPicker: some View {
        Picker("Tốc độ", selection: Binding(
            get: { store.progress.settings.slowSpeech },
            set: { value in store.updateSettings { $0.slowSpeech = value } })) {
            Text("Chậm").tag(true)
            Text("Thường").tag(false)
        }
        .pickerStyle(.segmented)
    }

    private var accentPicker: some View {
        Picker("Giọng", selection: Binding(
            get: { store.progress.settings.accent },
            set: { value in store.updateSettings { $0.accent = value } })) {
            Text("Mỹ").tag("en-US")
            Text("Anh").tag("en-GB")
        }
        .pickerStyle(.segmented)
    }

    private func optionRow<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 12) {
            Text(label)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Theme.ink)
                .frame(width: 80, alignment: .leading)
            content()
        }
    }
}

/// Opens the right study screen for an activity.
struct ActivityRunner: View {
    let activity: LessonActivity
    let lesson: Lesson

    var body: some View {
        switch activity {
        case .cards: FlashcardSessionView(words: lesson.words, mode: .lesson(lesson))
        case .practice: PracticeView(lesson: lesson)
        case .dictation: DictationView(lesson: lesson)
        case .speaking: SpeakingView(lesson: lesson)
        }
    }
}
