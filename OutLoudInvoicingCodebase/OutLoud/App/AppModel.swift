import Foundation
import OSLog
import OutLoudDomain
import OutLoudPersistence
import OutLoudServices
import SwiftData
import UIKit

/// A brief message with Undo, shown for about five seconds after a quick, reversible action.
struct Toast: Identifiable {
    let id = UUID()
    var message: String
    /// The message's one button: Undo, or Show after a restore (Styling Guidelines 8.1).
    var undo: (@MainActor () async -> Void)?
    var actionTitle = String(localized: "Undo")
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
    /// A question about one document, asked before the action it names (LIFE-05 to LIFE-07, NEW-04).
    var question: DocumentQuestion?
    /// The PDF file the share sheet is showing (SEND-04).
    var shareItem: ShareItem?
    /// The PDF the print panel is showing (SEND-07).
    var printItem: PrintItem?
    /// The PDF the system's save screen is showing (SEND-15).
    var saveItem: SaveItem?
    /// A PDF that could not be prepared for Share, Print or Save to Files (ERR-05).
    var pdfFailure: PDFFailure?
    /// Counts the changes to settings in this run. A draft's miniature is drawn from the
    /// settings (template, paper, logo, tax), so it is part of what its row waits on.
    private(set) var settingsStamp = 0

    @ObservationIgnored let calendar: Calendar
    @ObservationIgnored let locale: Locale
    @ObservationIgnored let store: DocumentStore?
    @ObservationIgnored let profileDefaults: ProfileStore.Defaults
    @ObservationIgnored private let fixedNow: Date?
    @ObservationIgnored private let thumbnails = NSCache<NSString, UIImage>()
    @ObservationIgnored let log = Logger(subsystem: "OutLoudInvoicing", category: "store")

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
                UserDefaults.standard.removeObject(forKey: LineStatusHint.key)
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
        Task { [self] in await purgeExpired() }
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

    func duplicate(_ id: UUID, for recipient: DuplicateRecipient = .sameCustomer, message: String) async {
        await attempt { [self] store in
            let copy = try await store.duplicate(id, for: recipient, now: now, profileDefaults: profileDefaults)
            // Undo goes back to what was open: the original's screen, or the list (NEW-07).
            let before = router.selection
            router.open(copy)
            // A new customer's name is the one thing the copy is missing (EDIT-03).
            if recipient == .newCustomer { router.customerNameFocus = copy }
            toast = Toast(message: message) { [self] in
                if router.selection == .document(copy) { router.selection = before }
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

    // MARK: Editing a draft (EDIT-13, EDIT-14, NEW-03)

    /// The draft a route opens, as plain values. nil when it cannot be read or is no longer a draft.
    func draft(for route: DetailRoute) async -> DraftSnapshot? {
        guard let store else { return nil }
        switch route {
        case .document(let id):
            return try? await store.draftSnapshot(id, profileDefaults: profileDefaults)
        case .newDocument(let kind, let id):
            return try? await store.newDraftSnapshot(kind: kind, id: id, profileDefaults: profileDefaults)
        }
    }

    /// Writes the editor's content. A failure keeps the text on screen and offers Try Again (ERR-01).
    func saveDraft(id: UUID, kind: DocumentKind, content: DraftContent) async -> DraftSaveOutcome? {
        var outcome: DraftSaveOutcome?
        await attempt { [self] store in
            outcome = try await store.saveDraft(
                id: id, kind: kind, content: content, now: now, profileDefaults: profileDefaults)
        }
        return outcome
    }

    func finishEditing(_ id: UUID) async {
        guard let store else { return }
        try? await store.finishEditing(id, now: now)
    }

    /// Delete Draft: at once, to Recently Deleted, back to the list, with Undo (LIFE-07).
    func deleteDraft(_ id: UUID) async {
        await delete(id, message: String(localized: "Draft deleted"))
    }

    func customerSuggestions(matching text: String, excluding id: UUID) async -> [CustomerSuggestion] {
        guard let store else { return [] }
        return (try? await store.customerSuggestions(matching: text, excluding: id)) ?? []
    }

    func addressSuggestions(matching text: String, excluding id: UUID) async -> [String] {
        guard let store else { return [] }
        return (try? await store.addressSuggestions(matching: text, excluding: id)) ?? []
    }

    func addressUses(excluding id: UUID) async -> [AddressUse] {
        guard let store else { return [] }
        return (try? await store.addressUses(excluding: id)) ?? []
    }

    func recentEmailDomains(excluding id: UUID?) async -> [String] {
        guard let store else { return [] }
        return (try? await store.recentEmailDomains(excluding: id)) ?? []
    }

    // MARK: Pages (TD-08, TD-09)

    /// The miniature for a list row, made off the main thread and kept in memory. A finished
    /// document's is the one stored at finalize; a draft's is drawn from its current content.
    func thumbnail(for id: UUID, key: String) async -> UIImage? {
        if let cached = thumbnails.object(forKey: key as NSString) { return cached }
        guard let store else { return nil }
        let (now, calendar, locale) = (now, calendar, locale)
        let image = try? await store.read(id, profileDefaults: profileDefaults) { document, profile -> UIImage? in
            // A deleted draft has no stored miniature, so it is drawn like any draft.
            guard document.state == .draft || document.thumbnailData == nil else {
                return document.thumbnailData.flatMap(UIImage.init(data:))?.preparingForDisplay()
            }
            let source = RenderSource(
                document: document, profile: profile, provisional: false, now: now, calendar: calendar, locale: locale)
            return ThumbnailService().image(for: DocumentRenderer().pages(source), isDraft: true)
        }
        if let image { thumbnails.setObject(image, forKey: key as NSString) }
        return image ?? nil
    }

    /// The PDF to show for a document: the stored bytes of a finished one, with PAID or VOID
    /// over them when that is its state now (PDF-06, PDF-11), or a draft as it would be finalized.
    func pagePDF(for id: UUID) async -> Data? {
        guard let store else { return nil }
        let (now, calendar, locale, defaults) = (now, calendar, locale, profileDefaults)
        // nil while the draft cannot be finalized yet; the page then reads Draft.
        let plan = try? await store.finalizePlan(for: id, now: now, calendar: calendar, profileDefaults: defaults)
        let data = try? await store.read(id, profileDefaults: defaults) { document, profile -> Data? in
            guard document.state == .draft else { return ShownPDF.finished(document) }
            let source = RenderSource(
                document: document, profile: profile, plan: plan, provisional: true, now: now,
                calendar: calendar, locale: locale)
            return DocumentRenderer().pdf(source)
        }
        return data ?? nil
    }

    func settingsChanged() {
        settingsStamp += 1
    }

    // MARK: Failure

    func attempt(_ work: @escaping @MainActor (DocumentStore) async throws -> Void) async {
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
