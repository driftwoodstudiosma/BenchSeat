import SwiftUI
import UIKit

/// The system print panel (SEND-07): a sheet where the width is compact, a popover elsewhere
/// (ADAPT-05). Never rebuilt or restyled; copies, pages, sides and color are chosen there.
struct PrintPresenter: UIViewControllerRepresentable {
    let app: AppModel
    /// Passed in, so a new item reaches `updateUIViewController`.
    let item: PrintItem?

    func makeUIViewController(context: Context) -> UIViewController {
        let host = UIViewController()
        host.view.isUserInteractionEnabled = false
        return host
    }

    func updateUIViewController(_ host: UIViewController, context: Context) {
        guard let item, host.view.window != nil else { return }
        guard context.coordinator.presented != item.id else { return }
        context.coordinator.presented = item.id
        let app = app
        let info = UIPrintInfo.printInfo()
        // General, not photo, so the panel offers black and white.
        info.outputType = .general
        info.jobName = item.jobName
        let panel = UIPrintInteractionController.shared
        panel.printInfo = info
        panel.printingItem = item.data
        let done: UIPrintInteractionController.CompletionHandler = { _, _, _ in
            Task { @MainActor in app.printEnded() }
        }
        if host.traitCollection.horizontalSizeClass == .compact {
            panel.present(animated: true, completionHandler: done)
        } else {
            // Points at the top bar's trailing buttons, where Print and its menus are.
            let anchor = CGRect(
                x: host.view.bounds.maxX - 80, y: host.view.safeAreaInsets.top + 22, width: 1, height: 1)
            panel.present(from: anchor, in: host.view, animated: true, completionHandler: done)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator {
        var presented: UUID?
    }
}
