import SwiftUI

@main
struct MeoLingoApp: App {
    @StateObject private var store = AppStore()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        AudioSessionHelper.configureForPlayback()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .onChange(of: scenePhase) { phase in
                    if phase == .active { store.checkDayRollover() }
                }
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: AppStore
    @State private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            HomeView(openTab: { tab = $0 })
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(0)
            LearningPathView()
                .tabItem { Label("Learning Path", systemImage: "book.fill") }
                .tag(1)
            CardsTabView()
                .tabItem { Label("Thẻ từ", systemImage: "rectangle.on.rectangle") }
                .tag(2)
        }
        .tint(Theme.blue700)
        .alert(item: $store.toast) { toast in
            Alert(title: Text(toast.title), message: Text(toast.message), dismissButton: .default(Text("Tuyệt!")))
        }
    }
}
