import SwiftUI

/// Day 60: harvest the tree, collect rewards, choose the next seed.
struct HarvestView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var harvested = false
    @State private var oldSpecies: TreeSpecies = .cam
    @State private var newlyUnlocked: TreeSpecies?
    @State private var choice: TreeSpecies = .cam
    @State private var pop = false

    private var seeds: [TreeSpecies] {
        let unlocked = store.progress.tree.unlocked + (newlyUnlocked.map { [$0] } ?? [])
        return TreeSpecies.allCases.filter { unlocked.contains($0) }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "FFF3D6"), Color.white], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(Theme.muted)
                                .frame(width: 36, height: 36)
                                .background(Circle().fill(Color.white))
                        }
                    }
                    hero
                    Text(harvested ? "Thu hoạch thành công!" : "\(oldSpecies.name) đã ra quả")
                        .font(.system(size: 27, weight: .heavy))
                        .foregroundColor(Theme.ink)
                    Text("60 ngày chăm chỉ học đã đơm hoa kết trái.\nCây sẽ được trồng vào Khu vườn của bạn.")
                        .font(.system(size: 14.5))
                        .foregroundColor(Theme.muted)
                        .multilineTextAlignment(.center)
                    rewards
                    if harvested {
                        seedPicker
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 120)
            }
            VStack {
                Spacer()
                Group {
                    if harvested {
                        Button("Gieo \(choice.name.lowercased())") {
                            store.harvest(plant: choice)
                            dismiss()
                        }
                        .buttonStyle(ChunkyButtonStyle.green)
                        .accessibilityIdentifier("harvest-plant")
                    } else {
                        Button("\(oldSpecies.fruit) Hái quả") {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                                harvested = true
                                pop = true
                            }
                        }
                        .buttonStyle(ChunkyButtonStyle.orange)
                        .accessibilityIdentifier("harvest-pick")
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 16)
                .background(Color.white.opacity(0.95).ignoresSafeArea(edges: .bottom))
            }
        }
        .onAppear {
            oldSpecies = store.progress.tree.species
            newlyUnlocked = store.speciesUnlockedByNextHarvest
            choice = newlyUnlocked ?? oldSpecies
        }
    }

    private var hero: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [Color(hex: "FFE08A"), Color(hex: "FFE08A").opacity(0)], center: .center, startRadius: 10, endRadius: 140))
                .frame(width: 280, height: 280)
            TreeArtView(species: oldSpecies, stage: 5)
                .frame(width: 210, height: 210)
            if harvested {
                HStack(spacing: -6) {
                    ForEach(0..<3, id: \.self) { _ in
                        Text(oldSpecies.fruit).font(.system(size: 34))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color(hex: "C98B4E")))
                .scaleEffect(pop ? 1 : 0.3)
                .offset(x: 80, y: 86)
            }
        }
        .frame(height: 240)
    }

    private var rewards: some View {
        VStack(spacing: 0) {
            rewardRow("🪣", "+2 Bình tưới dự phòng", "Giữ chuỗi khi lỡ một ngày")
            Divider().padding(.leading, 60)
            rewardRow("🏅", "Huy hiệu \(oldSpecies.name)", "Thêm vào bộ sưu tập")
            if let s = newlyUnlocked {
                Divider().padding(.leading, 60)
                rewardRow(s.fruit, "Mở khoá hạt \(s.name.lowercased())", "Loài cây mới cho lần trồng tiếp")
            }
            Divider().padding(.leading, 60)
            rewardRow("🔥", "Chuỗi \(store.progress.streak) ngày vẫn giữ nguyên", "Cây mới bắt đầu lại từ hạt giống")
        }
        .cardStyle()
    }

    private func rewardRow(_ icon: String, _ title: String, _ subtitle: String) -> some View {
        HStack(spacing: 12) {
            Text(icon).font(.system(size: 26)).frame(width: 36)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.system(size: 15, weight: .heavy)).foregroundColor(Theme.ink)
                Text(subtitle).font(.system(size: 12.5)).foregroundColor(Theme.muted)
            }
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
    }

    private var seedPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Chọn hạt giống mới", note: "\(seeds.count) loài đã mở")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible())], spacing: 10) {
                ForEach(seeds) { s in
                    Button {
                        choice = s
                    } label: {
                        VStack(spacing: 4) {
                            TreeArtView(species: s, stage: 5).frame(width: 66, height: 66)
                            Text(s.name)
                                .font(.system(size: 12.5, weight: .heavy))
                                .foregroundColor(Theme.ink)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                            if s == newlyUnlocked {
                                Text("MỚI")
                                    .font(.system(size: 10, weight: .black))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Capsule().fill(Theme.orange500))
                            }
                        }
                        .padding(8)
                        .frame(maxWidth: .infinity, minHeight: 120)
                        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(choice == s ? Theme.green50 : Color.white))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(choice == s ? Theme.green500 : Theme.line, lineWidth: choice == s ? 2.5 : 1.5)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("seed-\(s.rawValue)")
                }
            }
            Text(store.progress.tree.unlocked.contains(.cothu) ? "Bạn đã mở Cây cổ thụ 🌳" : "🌳 Cây cổ thụ mở khi đạt chuỗi 365 ngày")
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundColor(Theme.muted)
        }
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }
}
