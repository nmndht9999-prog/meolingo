import SwiftUI

extension View {
    /// Shows `AppStore.toast` above this view. Attached to the root view and to the lesson sheet, so a
    /// message raised when an activity ends is seen whether or not the sheet is still open.
    /// (A separate overlay UIWindow made the whole app disappear from the screen on recent iOS versions.)
    func toastHost() -> some View {
        overlay(ToastOverlay())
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
                        .font(.app(20, weight: .heavy, design: .rounded))
                        .foregroundColor(Theme.ink)
                        .multilineTextAlignment(.center)
                    Text(toast.message)
                        .font(.app(15, weight: .medium))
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
