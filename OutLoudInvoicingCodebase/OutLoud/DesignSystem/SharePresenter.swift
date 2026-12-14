import SwiftUI
import UIKit

/// The system share sheet (SEND-04), presented the way iOS presents it. It reports when it
/// closes, sent or not, which a ShareLink cannot.
struct SharePresenter: UIViewControllerRepresentable {
    let app: AppModel
    /// Passed in, so a new item reaches `updateUIViewController`.
    let item: ShareItem?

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
        let sheet = UIActivityViewController(activityItems: [item.url], applicationActivities: nil)
        sheet.completionWithItemsHandler = { _, _, _, _ in
            Task { @MainActor in app.shareEnded() }
        }
        // Where the pane is wide enough for a popover, it points at the top bar's share button.
        sheet.popoverPresentationController?.sourceView = host.view
        sheet.popoverPresentationController?.sourceRect = CGRect(
            x: host.view.bounds.maxX - 80, y: host.view.safeAreaInsets.top + 22, width: 1, height: 1)
        // The topmost screen presents, so a sheet that is still closing does not swallow it.
        var top = host.view.window?.rootViewController ?? host
        while let next = top.presentedViewController, !next.isBeingDismissed { top = next }
        top.present(sheet, animated: true)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator {
        var presented: UUID?
    }
}

/// Sets the title of the back button that leads to this screen: Edit on Preview (SEND-01).
/// iOS decides whether a back button shows its title at all.
struct BackButtonTitle: UIViewControllerRepresentable {
    let title: String

    func makeUIViewController(context: Context) -> UIViewController { UIViewController() }

    func updateUIViewController(_ controller: UIViewController, context: Context) {
        let title = title
        Task { @MainActor in controller.parent?.navigationItem.backButtonTitle = title }
    }
}
