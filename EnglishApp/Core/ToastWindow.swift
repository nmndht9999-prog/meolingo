import SwiftUI
import UIKit

/// Shows `AppStore.toast` in its own window above everything, including sheets and full-screen
/// covers. A plain `.alert` on the root view is dropped while a lesson sheet is open, so the
/// "Cây đã lớn!" / "Đã tưới cây" messages used to get lost right after an activity.
final class ToastWindow {
    static let shared = ToastWindow()
    private var window: UIWindow?

    func install(store: AppStore) {
        guard window == nil,
              let scene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive }) ??
                UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first
        else { return }
        let overlay = PassthroughWindow(windowScene: scene)
        overlay.windowLevel = .alert + 1
        overlay.backgroundColor = .clear
        let host = UIHostingController(rootView: ToastOverlay().environmentObject(store))
        host.view.backgroundColor = .clear
        overlay.rootViewController = host
        overlay.isHidden = false
        window = overlay
    }
}

/// Lets touches through wherever the overlay draws nothing.
private final class PassthroughWindow: UIWindow {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === rootViewController?.view ? nil : hit
    }
}

private struct ToastOverlay: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        ZStack {
            if let toast = store.toast {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture { dismiss() }
                    .transition(.opacity)
                VStack(spacing: 10) {
                    Text(toast.title)
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                        .foregroundColor(Theme.ink)
                        .multilineTextAlignment(.center)
                    Text(toast.message)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Theme.muted)
                        .multilineTextAlignment(.center)
                    Button("Tuyệt!") { dismiss() }
                        .buttonStyle(ChunkyButtonStyle.green)
                        .accessibilityIdentifier("toast-ok")
                        .padding(.top, 6)
                }
                .padding(22)
                .frame(maxWidth: 320)
                .cardStyle(radius: 26)
                .shadow(color: .black.opacity(0.18), radius: 24, y: 10)
                .transition(.scale(scale: 0.9).combined(with: .opacity))
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("toast")
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: store.toast?.id)
    }

    private func dismiss() {
        store.toast = nil
    }
}
