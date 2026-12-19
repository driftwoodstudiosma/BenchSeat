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
    /// The cause, when the app knows it: no space left (ERR-01).
    var message: String?
    var retry: @MainActor () async -> Void
}

/// Creates the store once and holds what views share. Views call these methods for anything
/// that writes, so no business rule lives in a view.
@Observable
final class AppModel {
    private(set) var container: ModelContainer?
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
    @ObservationIgnored private(set) var store: DocumentStore?
    @ObservationIgnored let profileDefaults: ProfileStore.Defaults
    @ObservationIgnored private let fixedNow: Date?
    @ObservationIgnored private let thumbnails = NSCache<NSString, UIImage>()
    @ObservationIgnored let log = Logger(subsystem: "OutLoudInvoicing", category: "store")
    /// Why the store did not open, as the error's type and code, for the diagnostics report.
    @ObservationIgnored private(set) var storeOpenFailure: String?

    /// Today for status lines. Fixed only when fixtures are loaded, so screenshots and UI tests do not drift.
    var now: Date { fixedNow ?? Date() }

    /// Today as a day on the device: what statuses are worked out against (DATE-03).
    var today: CalendarDay { CalendarDay(now, calendar: calendar) }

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
                // `-failStoreOpen`: the first try fails, to show the recovery screen (ERR-06).
                if StoreOpenFailsOnce.take() { container = nil }
                if let container {
                    fixture.seed(container.mainContext, defaults: defaults)
                    // `-withoutPDFs`: finished documents as they arrive before their PDF does.
                    if ProcessInfo.processInfo.arguments.contains("-withoutPDFs") {
                        let all = (try? container.mainContext.fetch(FetchDescriptor<Document>())) ?? []
                        for document in all { document.pdfData = nil }
                        try? container.mainContext.save()
                    }
                }
            }
        #endif
        var openFailure: String?
        if container == nil, fixedNow != nil { openFailure = "CocoaError NSCocoaErrorDomain 259" }
        if container == nil, fixedNow == nil {
            // iCloud mode waits for the container name (Steps still to do, round 1).
            do {
                container = try StoreFactory.make(mode: .deviceOnly)
            } catch {
                // The error's type and code only: documents and customers never go to the log.
                openFailure = FailureKind.summary(of: error)
                log.error("Store did not open: \(openFailure ?? "", privacy: .public)")
            }
        }
        self.storeOpenFailure = openFailure
        // About 150 miniatures at three times scale; older ones are drawn again when scrolled to.
        thumbnails.totalCostLimit = 48 * 1024 * 1024
        // A copy made for a share that the app did not outlive carries a customer's name (SEND-05).
        SharePreparer.removeLeftovers()
        if let container {
            _ = try? ProfileStore.current(in: container.mainContext, defaults: defaults)
            // Before any row is drawn: a store from an earlier test build gets its days (DATE-01).
            _ = try? LegacyDates.convert(in: container.mainContext, calendar: .autoupdatingCurrent)
        }
        self.container = container
        self.fixedNow = fixedNow
        self.store = container.map { DocumentStore(modelContainer: $0) }
        Task { [self] in
            await purgeExpired()
            await refreshSearchTextOnce()
        }
    }

    private func openStore() throws -> ModelContainer {
        #if DEBUG
            if let fixture = Fixture.requested {
                let container = try StoreFactory.make(mode: .deviceOnly, inMemory: true)
                fixture.seed(container.mainContext, defaults: profileDefaults)
                return container
            }
        #endif
        return try StoreFactory.make(mode: .deviceOnly)
    }

    /// Try Again on the screen shown when the store did not open (ERR-06): the store is made
    /// again and, when that works, the app carries on with no restart.
    func retryOpeningStore() {
        guard container == nil else { return }
        do {
            let opened = try openStore()
            _ = try? ProfileStore.current(in: opened.mainContext, defaults: profileDefaults)
            _ = try? LegacyDates.convert(in: opened.mainContext, calendar: calendar)
            store = DocumentStore(modelContainer: opened)
            storeOpenFailure = nil
            container = opened
            Task { [self] in await purgeExpired() }
        } catch {
            let summary = FailureKind.summary(of: error)
            storeOpenFailure = summary
            log.error("Store did not open: \(summary, privacy: .public)")
        }
    }

    /// Documents saved before search learned phone digits, number forms and totals get their
    /// search text once per device; documents saved since already have it (LIST-07).
    private func refreshSearchTextOnce() async {
        let key = "searchTextVersion"
        guard fixedNow == nil, let store, UserDefaults.standard.integer(forKey: key) < Search.textVersion else {
            return
        }
        guard (try? await store.rebuildSearchText()) != nil else { return }
        UserDefaults.standard.set(Search.textVersion, forKey: key)
    }

    // MARK: Status changes (LIST-05, LIFE-03)

    /// Applies the change at once. `message` is the toast with Undo; nil shows none.
    func apply(_ transition: Transition, to id: UUID, message: String?) async {
        await attempt { [self] store in
            let receipt = try await store.transition(id, transition, now: now, calendar: calendar)
            guard let message else { return }
            toast = Toast(message: message) { [self] in
                await attempt(isUndo: true) { try await $0.undo(receipt) }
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
                await attempt(isUndo: true) { try await $0.discardDraft(copy) }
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
            #if DEBUG
                // `-loseDraft`: the draft is deleted behind the editor's back, as sync will do.
                if DraftLostOnce.take() { try? await store.softDelete(id, now: now) }
            #endif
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
        if let image {
            // Costed by its pixels, so the cache stays inside its limit however many rows pass by.
            let pixels = Int(image.size.width * image.scale * image.size.height * image.scale)
            thumbnails.setObject(image, forKey: key as NSString, cost: pixels * 4)
        }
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

    func clearThumbnails() {
        thumbnails.removeAllObjects()
    }

    // MARK: Failure

    /// Runs a change. A failed save asks to try again; a change that no longer applies (the
    /// document is gone, or in another state) ends quietly, since trying again cannot help, and
    /// an Undo that no longer applies says so (ERR-01).
    func attempt(isUndo: Bool = false, _ work: @escaping @MainActor (DocumentStore) async throws -> Void) async {
        guard let store else { return }
        do {
            try await work(store)
        } catch {
            // The error's type and code only: documents and customers never go to the log.
            log.error("Store operation failed: \(FailureKind.summary(of: error), privacy: .public)")
            switch FailureKind(error) {
            case .cannotBeRetried:
                if case StoreError.documentNotFound(let id) = error, router.selection?.documentID == id {
                    router.close()
                }
                if isUndo { toast = Toast(message: String(localized: "That Undo is no longer available.")) }
            case .canBeRetried(let noSpace):
                failedAction = FailedAction(
                    message: noSpace ? String(localized: "There's no space left on this \(DeviceWords.name).") : nil
                ) { [self] in await attempt(isUndo: isUndo, work) }
            }
        }
    }
}

/// The two kinds of failure, sorted in one place (ERR-01).
enum FailureKind: Equatable {
    /// The change no longer applies. No alert: asking again would fail the same way.
    case cannotBeRetried
    case canBeRetried(noSpace: Bool)

    init(_ error: Error) {
        switch error {
        case StoreError.documentNotFound, StoreError.notAllowed, StoreError.undoNoLongerPossible,
            StoreError.notADuplicateNumber:
            self = .cannotBeRetried
        default: self = .canBeRetried(noSpace: Self.isOutOfSpace(error))
        }
    }

    /// Lack of space, as Foundation reports it or as SQLite's "disk full" underneath.
    static func isOutOfSpace(_ error: Error) -> Bool {
        var next: NSError? = error as NSError
        var depth = 0
        while let current = next, depth < 6 {
            if current.domain == NSCocoaErrorDomain, current.code == NSFileWriteOutOfSpaceError { return true }
            if current.domain == NSPOSIXErrorDomain, current.code == Int(ENOSPC) { return true }
            if current.domain == "NSSQLiteErrorDomain", current.code == 13 { return true }
            next = current.userInfo[NSUnderlyingErrorKey] as? NSError
            depth += 1
        }
        return false
    }

    /// The type, domain and code, which name the failure without any of the user's data.
    static func summary(of error: Error) -> String {
        let bridged = error as NSError
        return "\(String(describing: type(of: error))) \(bridged.domain) \(bridged.code)"
    }
}

#if DEBUG
    private enum DraftLostOnce {
        @MainActor private static var armed = ProcessInfo.processInfo.arguments.contains("-loseDraft")

        @MainActor static func take() -> Bool {
            defer { armed = false }
            return armed
        }
    }

    private enum StoreOpenFailsOnce {
        @MainActor private static var armed = ProcessInfo.processInfo.arguments.contains("-failStoreOpen")

        @MainActor static func take() -> Bool {
            defer { armed = false }
            return armed
        }
    }
#endif
