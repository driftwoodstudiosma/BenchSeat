import Foundation
import OSLog
import OutLoudDomain
import OutLoudPersistence
import OutLoudServices

/// What the finalize confirmation asks about: the page as it will be finalized, and the notes that apply.
struct FinalizeQuestion: Identifiable, Equatable {
    let id = UUID()
    var plan: FinalizePlan
    var prompt: FinalizePrompt
    var kind: DocumentKind
    var term: DocumentTerm
    var defaultTerms: DraftTerms
    /// The number of the version this draft replaces (SEND-10).
    var replacedNumber: String?
}

/// A question asked before an action on one document.
struct DocumentQuestion: Identifiable {
    enum Kind {
        case void(paidOn: Date?, versionDraft: String?)
        case startFromDeclined
        case startWithInvoice(invoiceID: UUID, invoiceNumber: String?, InvoiceAgainQuestion)
        case newVersion(NewVersionQuestion)
    }
    let id = UUID()
    var documentID: UUID
    var number: String
    var term: DocumentTerm
    var kind: Kind
}

/// A PDF written out for the share sheet.
struct ShareItem: Identifiable {
    let id = UUID()
    /// nil for a file that is not a document, such as the diagnostics text.
    var documentID: UUID?
    var url: URL
}

/// What a question needs to know about a document, read once on the store's thread.
nonisolated struct DocumentFacts: Sendable {
    var kind: DocumentKind
    var state: DocumentState
    var number: DocumentNumber?
    var term: DocumentTerm
    var paidAt: Date?
    var customerName: String
    /// The id and number of the document's open version draft, if it has one.
    var versionDraft: (id: UUID, number: String?)?
    var existingInvoice: ExistingInvoice?
}

extension AppModel {
    // MARK: Finalize (SEND-02, SEND-10)

    /// nil when the draft cannot be finalized as it stands.
    func finalizeQuestion(for id: UUID) async -> FinalizeQuestion? {
        guard let store else { return nil }
        let (now, calendar, defaults) = (now, calendar, profileDefaults)
        guard
            let plan = try? await store.finalizePlan(for: id, now: now, calendar: calendar, profileDefaults: defaults)
        else { return nil }
        let read = try? await store.read(id, profileDefaults: defaults) { document, profile in
            let terms = profile.defaultTerms(for: document.kind)
            let fallback: Date? =
                switch terms {
                case .invoice(let terms):
                    EndDateResolver.dueDate(issueDate: plan.issueDate, terms: terms, calendar: calendar)
                case .estimate(let period):
                    EndDateResolver.validUntil(issueDate: plan.issueDate, period: period, calendar: calendar)
                }
            let original = document.previousVersion
            let businessName = profile.name.trimmingCharacters(in: .whitespacesAndNewlines)
            let input = FinalizePrompt.Input(
                customerName: document.customerName, remindMissingCustomer: profile.remindMissingCustomer,
                businessIsMissing: businessName.isEmpty && profile.logoData == nil,
                endDatePickedByUser: document.endDatePickedByUser, endDate: document.endDate,
                defaultEndDate: fallback, issueDate: plan.issueDate, replacing: original?.state,
                total: plan.totals.total.amount,
                unfinishedLineCount: LineValidator.documentIssues(
                    document.lineValues, currency: document.currency, taxRate: plan.taxRate
                ).unfinishedLines.count)
            return (
                FinalizePrompt(input, calendar: calendar), document.kind, profile.documentTerm, terms,
                original?.number?.display
            )
        }
        guard let read else { return nil }
        return FinalizeQuestion(
            plan: plan, prompt: read.0, kind: read.1, term: plan.issuedTerm ?? read.2, defaultTerms: read.3,
            replacedNumber: read.4)
    }

    /// Finalizes exactly the page the question was asked about. False leaves the draft as it
    /// was, with no number used (ERR-01).
    func finalize(_ question: FinalizeQuestion, _ action: FinalizePrompt.Action) async -> Bool {
        guard let store else { return false }
        let id = question.plan.documentID
        do {
            var plan = question.plan
            if action == .useDefaultDateAndFinalize {
                try await store.resetEndDateToDefault(id, now: plan.issueDate, profileDefaults: profileDefaults)
                plan = try await store.finalizePlan(
                    for: id, now: plan.issueDate, calendar: calendar, profileDefaults: profileDefaults)
            }
            let rendered = try await render(id, plan: plan, with: store)
            try await store.finalize(
                plan: plan, rendered: rendered, calendar: calendar, profileDefaults: profileDefaults)
            // The editor and the preview close for good (SEND-11); the sheet rises over the finished document.
            router.pushed = nil
            router.shareCard = nil
            router.sheet = .finalized(id)
            return true
        } catch {
            log.error("Finalize failed: \(String(describing: type(of: error)), privacy: .public)")
            return false
        }
    }

    private func render(_ id: UUID, plan: FinalizePlan, with store: DocumentStore) async throws -> RenderedDocument {
        let (now, calendar, locale) = (now, calendar, locale)
        return try await store.read(id, profileDefaults: profileDefaults) { document, profile in
            let source = RenderSource(
                document: document, profile: profile, plan: plan, provisional: false, now: now, calendar: calendar,
                locale: locale)
            return DocumentRenderer().rendered(source)
        }
    }

    /// Finalize in a draft's row menu, and the share button on a draft's row: both open Preview
    /// and assign nothing (SEND-01). Only a draft with no lines or a blocking problem opens in
    /// the editor instead, which shows what to fix (SEND-13); unfinished lines do not stop it.
    func previewOrEdit(_ id: UUID) async {
        if await provisionalNumber(for: id) != nil {
            // The editor has to be on screen before Preview can be pushed over it.
            if router.selection?.documentID != id {
                router.open(id)
                try? await Task.sleep(for: .milliseconds(600))
                guard router.selection?.documentID == id else { return }
            }
            router.showPreview(of: id)
        } else {
            router.open(id)
        }
    }

    // MARK: Share (SEND-04, SEND-05, ERR-05)

    /// Opens the share sheet with the stored PDF. A draft has no PDF to send, so it opens Preview (LIST-10).
    func share(_ id: UUID) async {
        guard let store else { return }
        let url = try? await store.read(id, profileDefaults: profileDefaults) { document, _ -> URL? in
            guard let data = SharePreparer.shownPDF(of: document) else { return nil }
            let name = FileNamer.pdfName(number: document.number?.display, customer: document.customerName)
            return try SharePreparer.write(data, named: name)
        }
        if let url = url ?? nil {
            shareItem = ShareItem(documentID: id, url: url)
        } else {
            shareFailure = id
        }
    }

    /// The share sheet closed, sent or not: nothing is recorded (SEND-06), and the share card is done (SEND-09).
    func shareEnded() {
        guard let item = shareItem else { return }
        shareItem = nil
        if let id = item.documentID, router.shareCard == id { router.shareCard = nil }
        SharePreparer.remove(item.url)
    }

    // MARK: Questions before an action

    private func facts(_ id: UUID) async -> DocumentFacts? {
        guard let store else { return nil }
        let invoice = try? await store.existingInvoice(for: id)
        return try? await store.read(id, profileDefaults: profileDefaults) { document, profile in
            DocumentFacts(
                kind: document.kind, state: document.state, number: document.number,
                term: document.issuedTerm ?? profile.documentTerm, paidAt: document.paidAt,
                customerName: document.customerName,
                versionDraft: (document.versions ?? []).first { $0.state == .draft }.map {
                    ($0.id, $0.number?.display)
                },
                existingInvoice: document.kind == .estimate ? invoice ?? nil : nil)
        }
    }

    private func ask(_ kind: DocumentQuestion.Kind, about id: UUID, _ facts: DocumentFacts) {
        question = DocumentQuestion(
            documentID: id, number: facts.number?.display ?? "", term: facts.term, kind: kind)
    }

    /// Start invoice (NEW-06): asks first when the estimate already has an invoice or was declined.
    func requestInvoice(from id: UUID) async {
        guard let facts = await facts(id) else { return }
        if let invoice = facts.existingInvoice {
            let question = InvoiceAgainQuestion(
                invoice, customerName: facts.customerName, today: now, calendar: calendar)
            ask(
                .startWithInvoice(invoiceID: invoice.id, invoiceNumber: invoice.number?.display, question), about: id,
                facts)
        } else if facts.state == .declined {
            ask(.startFromDeclined, about: id, facts)
        } else {
            await startInvoice(from: id)
        }
    }

    func requestVoid(_ id: UUID) async {
        guard let facts = await facts(id) else { return }
        ask(
            .void(paidOn: facts.state == .paid ? facts.paidAt : nil, versionDraft: facts.versionDraft?.number),
            about: id, facts)
    }

    /// Replace with new version (LIFE-04, LIFE-05): asks first whenever a new draft would be made,
    /// since the button does not show that the original stays as it is until the new one is
    /// finalized. A version draft that already exists opens with no question.
    func requestNewVersion(of id: UUID) async {
        guard let facts = await facts(id) else { return }
        if let draft = facts.versionDraft {
            router.open(draft.id)
        } else if let number = facts.number,
            let question = NewVersionQuestion(
                kind: facts.kind, state: facts.state, number: number, customerName: facts.customerName)
        {
            ask(.newVersion(question), about: id, facts)
        }
    }

    /// Every delete goes at once, with Undo (LIFE-07): a draft, and a finalized estimate with its
    /// whole version chain. Only Delete Now and Void ask first.
    func requestDelete(_ id: UUID) async {
        guard let facts = await facts(id) else { return }
        if facts.state == .draft {
            await deleteDraft(id)
        } else {
            await delete(id, message: String(localized: "\(facts.number?.display ?? "") deleted"))
        }
    }

    // MARK: Lifecycle actions

    /// Discard on a version draft's banner (LIFE-05): deleted as Delete Draft does, then the original.
    func discardVersion(_ id: UUID, returningTo original: UUID) async {
        await attempt { [self] store in
            try await store.softDelete(id, now: now)
            router.open(original)
            toast = Toast(message: String(localized: "New version discarded")) { [self] in
                await undoDelete(id)
            }
        }
    }

    func startNewVersion(of id: UUID) async {
        await attempt { [self] store in
            router.open(try await store.newVersion(of: id, now: now))
        }
    }

    /// Final: no Undo and no message (LIFE-06).
    func void(_ id: UUID) async {
        await apply(.void, to: id, message: nil)
    }

    /// To Recently Deleted, and back to the list when the document was open, with Undo (LIFE-07).
    /// Undo puts the row back in its place and does not reopen it.
    func delete(_ id: UUID, message: String) async {
        await attempt { [self] store in
            try await store.softDelete(id, now: now)
            if router.selection?.documentID == id { router.close() }
            toast = Toast(message: message) { [self] in
                await undoDelete(id)
            }
        }
    }

    func restore(_ id: UUID) async {
        await attempt { [self] store in try await store.restore(id, now: now) }
    }

    private func undoDelete(_ id: UUID) async {
        await attempt { [self] store in try await store.restore(id, now: now, keepingPlace: true) }
    }

    func deleteNow(_ id: UUID) async {
        await attempt { store in try await store.deleteNow(id) }
    }

    /// Thirty days after deletion a document is removed for good (LIFE-08).
    func purgeExpired() async {
        guard let store else { return }
        _ = try? await store.purgeExpired(now: now, calendar: calendar)
    }

    /// Use 7%, Remove tax or Add sales tax on a version draft (LIFE-04).
    func useCurrentTax(for id: UUID) async -> Bool {
        var done = false
        await attempt { [self] store in
            try await store.useCurrentTax(for: id, now: now, profileDefaults: profileDefaults)
            done = true
        }
        return done
    }

    // MARK: Invoice from a draft estimate (NEW-04, screens 11c and 14e)

    /// The number a draft estimate would be finalized with. nil when it cannot be finalized yet.
    func provisionalNumber(for id: UUID) async -> String? {
        guard let store else { return nil }
        let plan = try? await store.finalizePlan(
            for: id, now: now, calendar: calendar, profileDefaults: profileDefaults)
        return plan?.number.display
    }

    func startInvoice(finalizingDraft estimateID: UUID) async {
        await attempt { [self] store in
            let plan = try await store.finalizePlan(
                for: estimateID, now: now, calendar: calendar, profileDefaults: profileDefaults)
            let rendered = try await render(estimateID, plan: plan, with: store)
            let result = try await store.convertToInvoice(
                estimateID: estimateID, finalizingDraft: (plan: plan, rendered: rendered), now: now,
                calendar: calendar, profileDefaults: profileDefaults)
            router.open(result.invoiceID)
            guard let undo = result.undo else { return }
            toast = Toast(message: String(localized: "\(plan.number.display) finalized and accepted")) { [self] in
                if router.selection == .document(result.invoiceID) { router.selection = nil }
                await attempt { try await $0.undoDraftConversion(undo) }
                router.sheet = .chooseEstimate
            }
        }
    }
}

extension InvoiceAgainQuestion {
    init(_ invoice: ExistingInvoice, customerName: String, today: Date, calendar: Calendar) {
        self.init(
            invoiceState: invoice.state, issueDate: invoice.issueDate, dueDate: invoice.dueDate,
            paidAt: invoice.paidAt, total: invoice.total, customerName: customerName, today: today, calendar: calendar)
    }
}

/// Reads and writes the PDF a share sends. Off the main thread, so nothing here touches the interface.
nonisolated enum SharePreparer {
    /// The stored bytes, with PAID or VOID over them when that is the invoice's state now
    /// (PDF-06, PDF-11). An earlier version goes out exactly as finalized (LIFE-09).
    static func shownPDF(of document: Document) -> Data? {
        guard document.state.isFinalized, let stored = document.pdfData else { return nil }
        switch document.state {
        case .paid: return StatusStamper().stamped(stored, with: .paid)
        case .void: return StatusStamper().stamped(stored, with: .void)
        default: return stored
        }
    }

    /// Each share gets its own folder, so the file keeps its plain name (SEND-05).
    static func write(_ data: Data, named name: String) throws -> URL {
        #if DEBUG
            if FailOnce.take() { throw CocoaError(.fileWriteOutOfSpace) }
        #endif
        let folder = FileManager.default.temporaryDirectory
            .appending(path: "Shared PDFs", directoryHint: .isDirectory)
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appending(path: name, directoryHint: .notDirectory)
        try data.write(to: url, options: .atomic)
        return url
    }

    static func remove(_ url: URL) {
        try? FileManager.default.removeItem(at: url.deletingLastPathComponent())
    }

    #if DEBUG
        /// `-failFirstShare` makes the first write fail, to show ERR-05 in UI tests.
        private enum FailOnce {
            nonisolated(unsafe) private static var armed = ProcessInfo.processInfo.arguments.contains("-failFirstShare")
            private static let lock = NSLock()

            static func take() -> Bool {
                lock.withLock {
                    defer { armed = false }
                    return armed
                }
            }
        }
    #endif
}
