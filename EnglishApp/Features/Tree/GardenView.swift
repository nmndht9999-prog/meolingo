import SwiftUI

/// Every harvested tree, the one growing now, and the badge collection.
struct GardenView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        let tree = store.progress.tree
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    stat("\(tree.harvested.count)", "Cây đã trồng", Theme.green700)
                    stat("\(store.progress.bestStreak)", "Chuỗi dài nhất", Theme.flame)
                    stat("\(store.progress.badges.count)", "Huy hiệu", Theme.purple500)
                }
                .padding(.top, 6)

                garden(tree)

                SectionHeader(title: "Loài cây", note: "\(tree.unlocked.count)/\(TreeSpecies.allCases.count) đã mở")
                species(tree)

                SectionHeader(title: "Huy hiệu", note: "")
                badges
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Khu vườn")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func stat(_ value: String, _ label: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.system(size: 22, weight: .heavy)).foregroundColor(color)
            Text(label).font(.system(size: 11.5, weight: .semibold)).foregroundColor(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .cardStyle(radius: 18)
    }

    private func garden(_ tree: TreeState) -> some View {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/yyyy"
        return VStack(spacing: 0) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                ForEach(tree.harvested) { h in
                    VStack(spacing: 2) {
                        TreeArtView(species: h.species, stage: 5).frame(width: 84, height: 84)
                        Text(h.species.name).font(.system(size: 11.5, weight: .heavy)).foregroundColor(Theme.ink)
                        Text(formatter.string(from: h.date)).font(.system(size: 10.5)).foregroundColor(Theme.muted)
                    }
                }
                VStack(spacing: 2) {
                    TreeArtView(species: tree.species, stage: store.treeStage, wilted: tree.wilted).frame(width: 84, height: 84)
                    Text("Đang lớn").font(.system(size: 11.5, weight: .heavy)).foregroundColor(Theme.green700)
                    Text("Ngày \(tree.days)/60").font(.system(size: 10.5)).foregroundColor(Theme.muted)
                }
            }
            .padding(14)
            if tree.harvested.isEmpty {
                Text("Nuôi cây đủ 60 ngày rồi thu hoạch để trồng cây đầu tiên vào vườn.")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.green700)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 14)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: "E9F7E4"), Color(hex: "CDEBC2")], startPoint: .top, endPoint: .bottom))
        )
    }

    private func species(_ tree: TreeState) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible())], spacing: 10) {
            ForEach(TreeSpecies.allCases) { s in
                let open = tree.unlocked.contains(s)
                let count = tree.harvested.filter { $0.species == s }.count
                VStack(spacing: 4) {
                    TreeArtView(species: s, stage: 5)
                        .frame(width: 58, height: 58)
                        .saturation(open ? 1 : 0)
                        .opacity(open ? 1 : 0.4)
                    Text(s.name).font(.system(size: 12, weight: .heavy)).foregroundColor(open ? Theme.ink : Theme.faint)
                    Text(open ? (count > 0 ? "Đã trồng \(count)" : "Đã mở") : (s == .cothu ? "Chuỗi 365 ngày" : "🔒 Thu hoạch để mở"))
                        .font(.system(size: 10.5))
                        .foregroundColor(Theme.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .padding(8)
                .frame(maxWidth: .infinity)
                .cardStyle(radius: 18)
            }
        }
    }

    @ViewBuilder
    private var badges: some View {
        if store.progress.badges.isEmpty {
            Text("Chưa có huy hiệu. Tưới cây ngày đầu tiên để nhận huy hiệu Khởi đầu!")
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
