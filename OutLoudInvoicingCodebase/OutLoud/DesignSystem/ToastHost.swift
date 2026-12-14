import SwiftUI

/// The dark message with Undo that confirms a quick, reversible action for about five seconds
/// (Styling Guidelines 8). One at a time; a new one replaces the old.
struct ToastHost: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if let toast = app.toast {
                HStack(spacing: 20) {
                    Text(toast.message)
                        .foregroundStyle(Palette.background)
                    if let undo = toast.undo {
                        Button("Undo") {
                            app.toast = nil
                            Task { await undo() }
                        }
                        .fontWeight(.semibold)
                        .foregroundStyle(Palette.tint)
                    }
                }
                .font(.callout)
                .padding(.horizontal, 20)
                .frame(minHeight: 52)
                .background(Palette.ink, in: .capsule)
                .padding(.horizontal, 20)
                .padding(.bottom, 76)
                .transition(reduceMotion ? .identity : .opacity)
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("toast")
                .task(id: toast.id) {
                    AccessibilityNotification.Announcement(announcement(for: toast)).post()
                    try? await Task.sleep(for: .seconds(5))
                    if !Task.isCancelled, app.toast?.id == toast.id { app.toast = nil }
                }
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: app.toast?.id)
    }

    private func announcement(for toast: Toast) -> String {
        toast.undo == nil ? toast.message : String(localized: "\(toast.message). Undo available")
    }
}
