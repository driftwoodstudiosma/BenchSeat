import Foundation

/// Coalesces saves: one write a second after typing stops, and at once when the editor closes
/// or the app goes to the background. Never a save per keystroke (EDIT-13, PERF-04).
final class SaveScheduler {
    private var waiting: Task<Void, Never>?
    private var running: Task<Void, Never>?
    private let save: @MainActor () async -> Void

    init(save: @escaping @MainActor () async -> Void) {
        self.save = save
    }

    func schedule(after delay: Duration = .seconds(1)) {
        waiting?.cancel()
        waiting = Task { [weak self] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
            await self?.flush()
        }
    }

    /// Saves now and returns when the write, and any write already under way, has finished.
    func flush() async {
        waiting?.cancel()
        waiting = nil
        // One write at a time, in order, so an older save can never land after a newer one.
        let previous = running
        let save = save
        let task = Task {
            await previous?.value
            await save()
        }
        running = task
        await task.value
    }
}
