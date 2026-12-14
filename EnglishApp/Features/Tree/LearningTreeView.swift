import SwiftUI

struct LearningTreeView: View {
    @EnvironmentObject var store: AppStore
    @State private var harvesting = false

    var body: some View {
        let tree = store.progress.tree
        let stage = store.treeStage
        ScrollView {
            VStack(spacing: 14) {
                hero(tree: tree, stage: stage)
                if store.canHarvest {
                    harvestCard
                } else {
                    progressCard(tree: tree, stage: stage)
                }
                todayCard
                SectionHeader(title: "7 ngày qua", note: "\(store.progress.streak) ngày liên tiếp · kỷ lục \(store.progress.bestStreak)")
                weekRow
                cansCard(tree.cans)
                SectionHeader(title: "Các giai đoạn", note: "Phần thưởng mỗi mốc")
                stages(stage)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Learning Tree")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink {
                    GardenView()
                } label: {
                    Text("🏡 Vườn").font(.system(size: 15, weight: .bold))
                }
                .accessibilityIdentifier("tree-garden")
            }
        }
        .fullScreenCover(isPresented: $harvesting) {
            HarvestView().environmentObject(store)
        }
    }

    private func hero(tree: TreeState, stage: Int) -> some View {
        let ready = store.canHarvest
        return GeometryReader { geo in
            let w = geo.size.width
            ZStack {
                LinearGradient(colors: ready ? [Color(hex: "FFE3A6"), Color(hex: "FFF9EC")] : [Color(hex: "CFE7FF"), Color(hex: "F6FBFF")],
                               startPoint: .top, endPoint: .bottom)
                Circle().fill(Color(hex: "FFD45C"))
                    .frame(width: 50, height: 50)
                    .shadow(color: Color(hex: "FFD45C").opacity(0.5), radius: 12)
                    .position(x: w - 50, y: 54)
                Ellipse()
                    .fill(LinearGradient(colors: [Color(hex: "9ADB8A"), Color(hex: "6FC46A")], startPoint: .top, endPoint: .bottom))
                    .frame(width: w * 1.3, height: 230)
                    .position(x: w / 2, y: 360)
                TreeArtView(species: tree.species, stage: stage, wilted: tree.wilted)
                    .frame(width: 200, height: 200)
                    .position(x: w / 2, y: 168)
                VStack {
                    HStack {
                        Label("\(store.progress.streak) ngày liên tiếp", systemImage: "flame.fill")
                            .font(.system(size: 13.5, weight: .heavy))
                            .foregroundColor(Theme.flame)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Color.white))
                        Spacer()
                    }
                    Spacer()
                    VStack(spacing: 2) {
                        Text(ready ? "\(tree.species.name) ra quả!" : (tree.wilted ? "Cây đang héo" : TreeStage.names[stage]))
                            .font(.system(size: 25, weight: .heavy))
                        Text(ready ? "Giai đoạn 5/5 · Đã nuôi xong" : "\(tree.species.name) · giai đoạn \(stage)/5")
                            .font(.system(size: 13.5, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .shadow(color: Color(hex: "156428").opacity(0.4), radius: 4, y: 2)
                }
                .padding(14)
            }
        }
        .frame(height: 300)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var harvestCard: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Text("🧺").font(.system(size: 26)).frame(width: 46, height: 46).background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Cây đã sẵn sàng thu hoạch").font(.system(size: 16, weight: .heavy)).foregroundColor(Theme.ink)
                    Text("Hái quả để nhận thưởng và gieo hạt mới").font(.system(size: 13)).foregroundColor(Theme.muted)
                }
                Spacer(minLength: 0)
            }
            Button("\(store.progress.tree.species.fruit) Thu hoạch ngay") { harvesting = true }
                .buttonStyle(ChunkyButtonStyle.orange)
                .accessibilityIdentifier("tree-harvest")
        }
        .padding(16)
        .cardStyle(Theme.orange50, border: Color(hex: "FFDDB0"))
    }

    private func progressCard(tree: TreeState, stage: Int) -> some View {
        let nextIndex = min(stage, TreeStage.dayThresholds.count - 1)
        let target = TreeStage.dayThresholds[nextIndex]
        let previous = stage == 0 ? 0 : TreeStage.dayThresholds[stage - 1]
        let fraction = Double(tree.days - previous) / Double(max(target - previous, 1))
        return VStack(spacing: 10) {
            HStack(spacing: 12) {
                TreeArtView(species: tree.species, stage: stage).frame(width: 46, height: 46)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Còn \(max(target - tree.days, 0)) ngày lên \(TreeStage.names[min(stage + 1, 5)])")
                        .font(.system(size: 16, weight: .heavy))
                        .foregroundColor(Theme.ink)
                    Text("Ngày \(tree.days) / \(target)")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.muted)
                }
                Spacer(minLength: 0)
                TreeArtView(species: tree.species, stage: min(stage + 1, 5)).frame(width: 46, height: 46)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
                    .opacity(0.5)
            }
            BarView(value: fraction, color: Theme.green500, track: Color(hex: "CDEFD9"), height: 10)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Theme.green50))
    }

    private var todayCard: some View {
        let watered = store.wateredToday
        return HStack(spacing: 12) {
            Text(watered ? "✅" : "💧")
                .font(.system(size: 24))
                .frame(width: 46, height: 46)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
            VStack(alignment: .leading, spacing: 2) {
                Text(watered ? "Hôm nay đã tưới cây" : "Hôm nay cây chưa được tưới")
                    .font(.system(size: 16, weight: .heavy))
                    .foregroundColor(Theme.ink)
                Text(watered ? "Giỏi lắm! Hẹn gặp lại ngày mai." : "Học xong 1 hoạt động hoặc ôn 10 thẻ (đã ôn \(store.todayCardsCount)/10)")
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
                            .fill(done ? Theme.green500 : Color(hex: "F1F4F9"))
                            .frame(width: 36, height: 36)
                        if done {
                            Image(systemName: "checkmark").font(.system(size: 14, weight: .black)).foregroundColor(.white)
                        } else if isToday {
                            Circle().stroke(Theme.blue500, style: StrokeStyle(lineWidth: 2, dash: [4, 3])).frame(width: 36, height: 36)
                            Text("💧").font(.system(size: 14))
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

    private func cansCard(_ cans: Int) -> some View {
        HStack(spacing: 12) {
            Text("🪣").font(.system(size: 26))
            VStack(alignment: .leading, spacing: 2) {
                Text("Bình tưới dự phòng").font(.system(size: 15, weight: .heavy)).foregroundColor(Theme.ink)
                Text("Tự giữ chuỗi nếu bạn lỡ 1 ngày").font(.system(size: 12.5)).foregroundColor(Theme.muted)
            }
            Spacer()
            Text("×\(cans)").font(.system(size: 19, weight: .heavy)).foregroundColor(Theme.flame)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color(hex: "FFF6E8")))
    }

    private func stages(_ current: Int) -> some View {
        let species = store.progress.tree.species
        return VStack(spacing: 0) {
            ForEach(1...5, id: \.self) { s in
                HStack(spacing: 12) {
                    TreeArtView(species: species, stage: s)
                        .frame(width: 42, height: 42)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: "F4F8FD")))
                        .opacity(s <= current ? 1 : 0.5)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(TreeStage.names[s]).font(.system(size: 15, weight: .heavy)).foregroundColor(Theme.ink)
                        Text("Ngày \(TreeStage.dayThresholds[s - 1]) · \(TreeStage.rewards[s])")
                            .font(.system(size: 12.5))
                            .foregroundColor(Theme.muted)
                    }
                    Spacer()
                    stageTag(s, current: current)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(s == current ? Color(hex: "F3FBF6") : Color.white)
                if s < 5 { Divider().padding(.leading, 68) }
            }
        }
        .cardStyle()
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    @ViewBuilder
    private func stageTag(_ s: Int, current: Int) -> some View {
        if s < current {
            tag("Đã đạt", fg: Theme.green700, bg: Theme.green50)
        } else if s == current {
            tag(s == 5 ? "Ra quả" : "Đang nuôi", fg: .white, bg: Theme.green500)
        } else {
            tag("🔒", fg: Theme.faint, bg: Color(hex: "F1F4F9"))
        }
    }

    private func tag(_ text: String, fg: Color, bg: Color) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .heavy))
            .foregroundColor(fg)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(Capsule().fill(bg))
    }
}
