import SwiftUI
import UIKit

/// Shows the toast in a window of its own just above the scene's, so it is seen and its Undo can
/// be reached over sheets too, such as the company profile opened from a document (PROF-05,
/// Styling Guidelines 8.1). Still one toast for the scene; touches anywhere else fall through.
struct ToastLayer: UIViewRepresentable {
    let app: AppModel

    func makeUIView(context: Context) -> Anchor { Anchor(app: app) }

    func updateUIView(_ view: Anchor, context: Context) {}

    /// Holds the toast window for as long as the scene's root view is on screen.
    final class Anchor: UIView {
        private let app: AppModel
        private var overlay: ToastWindow?

        init(app: AppModel) {
            self.app = app
            super.init(frame: .zero)
            isUserInteractionEnabled = false
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("Not used from a storyboard") }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard overlay == nil, let scene = window?.windowScene else { return }
            let overlay = ToastWindow(windowScene: scene)
            let host = UIHostingController(
                rootView: ToastHost { [weak overlay] frame in overlay?.touchable = frame }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .environment(app))
            host.view.backgroundColor = .clear
            overlay.rootViewController = host
            // Above the app and its sheets; alerts and the keyboard still sit above it.
            overlay.windowLevel = .normal + 1
            // Shown without becoming key, so typing and focus stay in the app's window.
            overlay.isHidden = false
            self.overlay = overlay
        }
    }
}

/// Takes touches only on the toast itself.
final class ToastWindow: UIWindow {
    var touchable: CGRect = .zero

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard touchable.contains(point) else { return nil }
        return super.hitTest(point, with: event)
    }
}
