import UIKit

/// Asks iOS for the time to finish a save that starts as the app leaves the screen, so the
/// write is not cut off when the app is suspended (EDIT-13).
@MainActor
final class BackgroundSave {
    private var task = UIBackgroundTaskIdentifier.invalid

    static func run(_ save: @escaping @MainActor () async -> Void) {
        let holder = BackgroundSave()
        holder.task = UIApplication.shared.beginBackgroundTask(withName: "Save") { holder.end() }
        Task {
            await save()
            holder.end()
        }
    }

    private func end() {
        guard task != .invalid else { return }
        UIApplication.shared.endBackgroundTask(task)
        task = .invalid
    }
}
