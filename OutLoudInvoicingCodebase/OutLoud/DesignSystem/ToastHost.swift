import SwiftUI

/// The dark message with Undo that confirms a quick, reversible action for about five seconds
/// (Styling Guidelines 8). One at a time; a new one replaces the old.
struct ToastHost: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AccessibilityFocusState private var hasAccessibilityFocus: Bool
    /// Where the message is, in its window, so only that spot takes touches; .zero when none shows.
    var onFrame: (CGRect) -> Void = { _ in }

    var body: some View {
        ZStack {
            if let toast = app.toast {
                HStack(spacing: 20) {
                    Text(toast.message)
                        .foregroundStyle(Palette.background)
                    if let undo = toast.undo {
                        Button(toast.actionTitle) {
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
                .onGeometryChange(for: CGRect.self) {
                    $0.frame(in: .global)
                } action: {
                    onFrame($0)
                }
                .onDisappear { onFrame(.zero) }
                .padding(.horizontal, 20)
                .padding(.bottom, 76)
                .transition(reduceMotion ? .identity : .opacity)
                .accessibilityElement(children: .contain)
                .accessibilityFocused($hasAccessibilityFocus)
                .accessibilityIdentifier("toast")
                .task(id: toast.id) {
                    AccessibilityNotification.Announcement(announcement(for: toast)).post()
                    // Reaching Undo takes longer with an assistive technology, and the message
                    // never leaves from under its focus.
                    try? await Task.sleep(for: .seconds(Self.usesAssistiveTechnology ? 15 : 5))
                    while !Task.isCancelled, hasAccessibilityFocus {
                        try? await Task.sleep(for: .seconds(1))
                    }
                    if !Task.isCancelled, app.toast?.id == toast.id { app.toast = nil }
                }
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: app.toast?.id)
    }

    /// VoiceOver or Switch Control. iOS gives an app no way to tell that Voice Control is on.
    private static var usesAssistiveTechnology: Bool {
        UIAccessibility.isVoiceOverRunning || UIAccessibility.isSwitchControlRunning
    }

    private func announcement(for toast: Toast) -> String {
        toast.undo == nil ? toast.message : String(localized: "\(toast.message). Undo available")
    }
}
