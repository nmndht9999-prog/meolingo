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
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            HomeView(openTab: { tab = $0 })
                .tabItem { Label("Trang chủ", systemImage: "house.fill") }
                .tag(0)
            CoursesView()
                .tabItem { Label("Khóa học", systemImage: "graduationcap.fill") }
                .tag(1)
            ReviewView()
                .tabItem { Label("Ôn tập", systemImage: "arrow.triangle.2.circlepath") }
                .tag(2)
            ProfileView()
                .tabItem { Label("Cá nhân", systemImage: "person.fill") }
                .tag(3)
        }
        .tint(Theme.blue700)
        // Font.app reads the text size when a view is drawn: rebuild the screens when it changes.
        .id(typeSize)
        .onAppear { ToastWindow.shared.install(store: store) }
    }
}
