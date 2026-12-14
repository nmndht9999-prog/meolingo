import SwiftUI

/// One topic: header + a winding map of its lessons (walk tile by tile).
struct TopicDetailView: View {
    @EnvironmentObject var store: AppStore
    let topic: Topic
    @State private var openLesson: LessonRef?

    private let step: CGFloat = 124
    private let topPadding: CGFloat = 80

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                header
                map
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle(topic.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $openLesson) { ref in
            LessonSheet(ref: ref).environmentObject(store)
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            EmojiTile(emoji: topic.emoji, tint: topic.tint, size: 64)
            VStack(alignment: .leading, spacing: 4) {
                Text(topic.title)
                    .font(.system(size: 22, weight: .heavy))
                    .foregroundColor(Theme.ink)
                Text(topic.titleVi)
                    .font(.system(size: 14))
                    .foregroundColor(Theme.muted)
                HStack(spacing: 6) {
                    tag("\(topic.lessons.count) bài")
                    tag("\(topic.allWords.count) từ")
                    tag("⭐ \(store.stars(topic))/\(topic.lessons.count * 3)")
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 6)
    }

    private func tag(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .bold))
            .foregroundColor(Theme.ink)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(Capsule().fill(Color.white))
            .overlay(Capsule().stroke(Theme.line, lineWidth: 1))
    }

    private func point(_ i: Int, width: CGFloat) -> CGPoint {
        let offsets: [CGFloat] = [0, 78, 0, -78]
        return CGPoint(x: width / 2 + offsets[i % 4], y: topPadding + CGFloat(i) * step)
    }

    private var map: some View {
        let count = topic.lessons.count
        let height = topPadding + CGFloat(max(count - 1, 0)) * step + 110
        return GeometryReader { geo in
            let width = geo.size.width
            ZStack(alignment: .topLeading) {
                MapBackground()
                Path { path in
                    for i in 0..<count {
                        let p = point(i, width: width)
                        if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
                    }
                }
                .stroke(Color.white.opacity(0.95), style: StrokeStyle(lineWidth: 9, lineCap: .round, lineJoin: .round, dash: [1, 17]))
                ForEach(0..<count, id: \.self) { i in
                    node(i).position(point(i, width: width))
                }
            }
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func node(_ i: Int) -> some View {
        let lesson = topic.lessons[i]
        let p = store.lessonProgress(lesson.id)
        let unlocked = store.isLessonUnlocked(topic, i)
        let current = unlocked && !p.isCompleted
        let fill: Color = !unlocked ? Color(hex: "C9D3E0") : (p.isCompleted ? Theme.green500 : Theme.orange500)
        let edge: Color = !unlocked ? Color(hex: "A9B5C5") : (p.isCompleted ? Theme.green700 : Color(hex: "B85A00"))

        return Button {
            if unlocked { openLesson = LessonRef(topic: topic, index: i) }
        } label: {
            VStack(spacing: 5) {
                ZStack {
                    Circle().fill(edge).frame(width: 68, height: 68).offset(y: 5)
                    Circle().fill(fill).frame(width: 68, height: 68)
                    Circle().stroke(Color.white.opacity(0.5), lineWidth: 3).frame(width: 58, height: 58)
                    if !unlocked {
                        Image(systemName: "lock.fill").font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                    } else if p.isCompleted {
                        Image(systemName: "checkmark").font(.system(size: 26, weight: .black)).foregroundColor(.white)
                    } else {
                        Text("\(i + 1)").font(.system(size: 26, weight: .black)).foregroundColor(.white)
                    }
                }
                .overlay(alignment: .top) {
                    if current {
                        Image("Mascot")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 46)
                            .offset(y: -44)
                    }
                }
                if unlocked && p.stars > 0 {
                    StarsView(count: p.stars, size: 11)
                }
                Text(lesson.title)
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundColor(Theme.ink)
                    .lineLimit(1)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.white.opacity(0.9)))
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("lesson-node-\(i)")
    }
}

/// Pastel sky with soft hills behind the lesson map.
struct MapBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "DDEBFF"), Color(hex: "EDE4FF"), Color(hex: "E3F6EA")], startPoint: .top, endPoint: .bottom)
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                ZStack {
                    ForEach(0..<Int(h / 260) + 1, id: \.self) { i in
                        let y = CGFloat(i) * 260
                        Ellipse().fill(Color(hex: "CFE0FF").opacity(0.8))
                            .frame(width: w * 0.9, height: 150)
                            .position(x: i % 2 == 0 ? w * 0.1 : w * 0.9, y: y + 190)
                        Ellipse().fill(Color(hex: "D9CCFF").opacity(0.6))
                            .frame(width: w * 0.7, height: 120)
                            .position(x: i % 2 == 0 ? w * 0.95 : w * 0.05, y: y + 110)
                        Text("☁️").font(.system(size: 30)).opacity(0.85)
                            .position(x: i % 2 == 0 ? w * 0.82 : w * 0.18, y: y + 40)
                    }
                }
            }
        }
    }
}
