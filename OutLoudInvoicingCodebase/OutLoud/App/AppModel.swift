import Foundation
import OSLog
import OutLoudDomain
import OutLoudPersistence
import SwiftData

/// A brief message with Undo, shown for about five seconds after a quick, reversible action.
struct Toast: Identifiable {
    let id = UUID()
    var message: String
    var undo: (@MainActor () async -> Void)?
}

/// A change that could not be saved, kept so Try Again can repeat it (ERR-01).
struct FailedAction: Identifiable {
    let id = UUID()
    var retry: @MainActor () async -> Void
}

/// Creates the store once and holds what views share. Views call these methods for anything
/// that writes, so no business rule lives in a view.
@Observable
final class AppModel {
    let container: ModelContainer?
    let router = Router()
    var toast: Toast?
    var failedAction: FailedAction?

    @ObservationIgnored let calendar: Calendar
    @ObservationIgnored let locale: Locale
    @ObservationIgnored private let store: DocumentStore?
    @ObservationIgnored private let profileDefaults: ProfileStore.Defaults
    @ObservationIgnored private let fixedNow: Date?
    @ObservationIgnored private let log = Logger(subsystem: "OutLoudInvoicing", category: "store")

    /// Today for status lines. Fixed only when fixtures are loaded, so screenshots and UI tests do not drift.
    var now: Date { fixedNow ?? Date() }

    init() {
        let locale = Locale.autoupdatingCurrent
        let defaults = ProfileStore.Defaults(locale: locale, taxLabel: String(localized: "Sales tax"))
        self.locale = locale
        self.calendar = .autoupdatingCurrent
        self.profileDefaults = defaults

        var container: ModelContainer?
        var fixedNow: Date?
        #if DEBUG
            if let fixture = Fixture.requested {
                container = try? StoreFactory.make(mode: .deviceOnly, inMemory: true)
                // A fixture run starts from a fresh install's settings.
                UserDefaults.standard.removeObject(forKey: "listFilter")
                fixedNow = Fixture.today
                if let container { fixture.seed(container.mainContext, defaults: defaults) }
            }
        #endif
        if container == nil, fixedNow == nil {
            // iCloud mode waits for the container name (Steps still to do, round 1).
            container = try? StoreFactory.make(mode: .deviceOnly)
        }
        if let container {
            _ = try? ProfileStore.current(in: container.mainContext, defaults: defaults)
        }
        self.container = container
        self.fixedNow = fixedNow
        self.store = container.map { DocumentStore(modelContainer: $0) }
    }

    // MARK: Status changes (LIST-05, LIFE-03)

    /// Applies the change at once. `message` is the toast with Undo; nil shows none.
    func apply(_ transition: Transition, to id: UUID, message: String?) async {
        await attempt { [self] store in
            let receipt = try await store.transition(id, transition, now: now)
            guard let message else { return }
            toast = Toast(message: message) { [self] in
                await attempt { try await $0.undo(receipt) }
            }
        }
    }

    // MARK: Copies (NEW-04 to NEW-07)

    func duplicate(_ id: UUID, message: String) async {
        await attempt { [self] store in
            let copy = try await store.duplicate(id, now: now, profileDefaults: profileDefaults)
            router.open(copy)
            toast = Toast(message: message) { [self] in
                if router.selection == .document(copy) { router.selection = nil }
                await attempt { try await $0.discardDraft(copy) }
            }
        }
    }

    func startInvoice(from estimateID: UUID) async {
        await attempt { [self] store in
            let result = try await store.convertToInvoice(
                estimateID: estimateID, now: now, calendar: calendar, profileDefaults: profileDefaults)
            router.open(result.invoiceID)
        }
    }

    // MARK: Failure

    private func attempt(_ work: @escaping @MainActor (DocumentStore) async throws -> Void) async {
        guard let store else { return }
        do {
            try await work(store)
        } catch {
            // The error type only: documents and customers never go to the log.
            log.error("Store operation failed: \(String(describing: type(of: error)), privacy: .public)")
            failedAction = FailedAction { [self] in await attempt(work) }
        }
    }
}
