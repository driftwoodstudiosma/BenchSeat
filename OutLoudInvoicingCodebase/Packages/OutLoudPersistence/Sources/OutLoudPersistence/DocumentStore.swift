import Foundation
import OutLoudDomain
import SwiftData

/// Everything finalize decides before the page is drawn. The caller lays the document out with
/// these values, then hands the plan back with the rendered bytes; rendering is slow and pure, so
/// it stays outside the transaction (Technical Design 5.8).
public struct FinalizePlan: Equatable, Sendable {
    public var documentID: UUID
    public var number: DocumentNumber
    /// The moment of the finalize, for the record's own times.
    public var issueDate: Date
    /// The day printed as the issue date: that moment's day on the device (DATE-01).
    public var issueDay: CalendarDay
    public var endDay: CalendarDay?
    public var issuedTerm: DocumentTerm?
    public var taxRate: Decimal?
    public var taxLabel: String?
    public var totals: Totals
    public var company: CompanySnapshot
    public var templateID: String
    public var paperSize: PaperSize
}

public struct RenderedDocument: Sendable {
    public var pdf: Data
    public var thumbnail: Data?

    public init(pdf: Data, thumbnail: Data?) {
        self.pdf = pdf
        self.thumbnail = thumbnail
    }
}

/// What Undo needs after a status change (LIST-05, LIFE-03): the earlier state, its date, and the
/// row's earlier place in the list (LIST-09).
public struct TransitionReceipt: Equatable, Sendable {
    public var documentID: UUID
    public var previousState: DocumentState
    public var previousPaidDay: CalendarDay?
    public var previousAcceptedDay: CalendarDay?
    public var previousDeclinedDay: CalendarDay?
    public var previousModifiedAt: Date
    public var previousLastActivityAt: Date
    /// The state the change produced. Undo applies only while the document is still in it.
    public var resultingState: DocumentState
}

/// What Undo needs after an invoice was started from a draft estimate (NEW-04).
public struct DraftConversionUndo: Equatable, Sendable {
    public var invoiceID: UUID
    public var estimateID: UUID
    public var allocatedNumber: DocumentNumber
    /// Next Number before the conversion took one, so Undo leaves no gap (NUM-06).
    var previousNext: Int
    var previousNextEditedAt: Date?
    var previousValidUntil: CalendarDay?
    var previousModifiedAt: Date
    var previousLastActivityAt: Date
    var previousSubtotal: Decimal
    var previousTax: Decimal
    var previousTotal: Decimal
}

public struct ConversionResult: Equatable, Sendable {
    public var invoiceID: UUID
    /// Set only when the source was a draft that this call finalized and accepted.
    public var undo: DraftConversionUndo?
}

/// The invoice an estimate already has, as plain values for the question Start Invoice asks (NEW-06).
public struct ExistingInvoice: Equatable, Sendable {
    public var id: UUID
    /// nil while the invoice is still a draft.
    public var number: DocumentNumber?
    public var state: DocumentState
    public var issueDay: CalendarDay?
    public var dueDay: CalendarDay?
    public var paidDay: CalendarDay?
    /// The stored total in the invoice's own currency (MONEY-03, SYNC-06), never worked out from its lines.
    public var total: Money

    /// Read on the invoice's own context.
    public init(_ invoice: Document) {
        id = invoice.id
        number = invoice.number
        state = invoice.state
        issueDay = invoice.issueDay
        dueDay = invoice.dueDay
        paidDay = invoice.paidDay
        total = Money(amount: invoice.totalAmount, currency: invoice.currency)
    }
}

/// All multi-step writes. Each operation saves completely or rolls back and throws, so a failed
/// finalize consumes no number and changes nothing (ERR-01).
@ModelActor
public actor DocumentStore {
    // MARK: Finalize

    public func finalizePlan(
        for id: UUID, now: Date, calendar: Calendar, profileDefaults: ProfileStore.Defaults
    ) throws -> FinalizePlan {
        let document = try require(id)
        let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
        return try plan(for: document, profile: profile, now: now, calendar: calendar)
    }

    @discardableResult
    public func finalize(
        plan: FinalizePlan, rendered: RenderedDocument, calendar: Calendar, profileDefaults: ProfileStore.Defaults
    ) throws -> DocumentNumber {
        try transaction {
            let document = try require(plan.documentID)
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            try applyFinalize(document, plan: plan, rendered: rendered, profile: profile, calendar: calendar)
            return plan.number
        }
    }

    private func plan(for document: Document, profile: CompanyProfile, now: Date, calendar: Calendar) throws
        -> FinalizePlan
    {
        guard StateMachine.canApply(.finalize, kind: document.kind, state: document.state) else {
            throw StoreError.notAllowed(.finalize, document.state)
        }
        let settings = profile.taxSettings
        let tax = document.effectiveTax(settings: settings)
        let issues = LineValidator.documentIssues(document.lineValues, currency: document.currency, taxRate: tax.rate)
        guard issues.isEmpty else { throw StoreError.validationFailed(issues) }

        let number: DocumentNumber
        let term: DocumentTerm?
        if let original = document.previousVersion, let kept = document.number {
            // A version keeps its original's number and word for good (LIFE-04, TERM-05).
            number = kept
            term = original.issuedTerm
        } else {
            number = try NumberingQueries.nextNumber(for: document.kind, profile: profile, in: modelContext)
            term = document.kind == .estimate ? profile.documentTerm : nil
        }
        let issueDay = CalendarDay(now, calendar: calendar)
        return FinalizePlan(
            documentID: document.id, number: number, issueDate: now, issueDay: issueDay,
            endDay: document.resolvedEndDay(issueDay: issueDay),
            issuedTerm: term, taxRate: tax.rate, taxLabel: tax.label,
            totals: document.totals(settings: settings), company: profile.snapshot,
            templateID: profile.templateID, paperSize: profile.paperSize)
    }

    private func applyFinalize(
        _ document: Document, plan: FinalizePlan, rendered: RenderedDocument, profile: CompanyProfile,
        calendar: Calendar
    ) throws {
        // The page was drawn from the plan. If anything it printed has moved since, the bytes are
        // stale and the caller must lay the document out again.
        let current = try self.plan(for: document, profile: profile, now: plan.issueDate, calendar: calendar)
        guard current.number == plan.number else {
            throw StoreError.numberChanged(expected: plan.number.value, next: current.number.value)
        }
        guard current == plan else { throw StoreError.planOutOfDate }

        let original = document.previousVersion
        document.state = try StateMachine.apply(.finalize, kind: document.kind, state: document.state)
        document.number = plan.number
        document.issuedTerm = plan.issuedTerm
        document.issueDay = plan.issueDay
        document.endDay = plan.endDay
        document.finalizedAt = plan.issueDate
        document.taxRate = plan.taxRate
        document.taxLabel = plan.taxLabel
        document.taxFromOriginal = false
        document.companySnapshot = plan.company
        document.templateID = plan.templateID
        document.paperSize = plan.paperSize
        document.subtotalAmount = plan.totals.subtotal.amount
        document.taxAmount = plan.totals.tax?.amount ?? 0
        document.totalAmount = plan.totals.total.amount
        document.pdfData = rendered.pdf
        document.thumbnailData = rendered.thumbnail
        document.modifiedAt = plan.issueDate
        document.lastActivityAt = plan.issueDate
        document.rebuildSearchText()

        if let original {
            original.state = try StateMachine.apply(.replace, kind: original.kind, state: original.state)
            original.modifiedAt = plan.issueDate
        } else {
            // Counting goes on from the number taken; used numbers ahead are stepped over when
            // they are reached, so Next Number never has to know about them (NUM-02).
            profile.setConfiguredNext(plan.number.value + 1, for: document.kind, at: plan.issueDate)
            profile.editedAt = plan.issueDate
        }

        // LIFE-10: the estimate an invoice came from is accepted on the invoice's finalize date.
        if document.kind == .invoice, let source = document.sourceEstimate {
            let estimate = currentVersion(of: source)
            if let accepted = StateMachine.estimateStateAfterInvoicing(estimate.state) {
                estimate.state = accepted
                estimate.acceptedDay = plan.issueDay
                estimate.modifiedAt = plan.issueDate
            }
        }
    }

    // MARK: Reading

    /// Reads one document and the profile on the store's own thread and hands back plain
    /// values, so drawing a page or a thumbnail never loads lines on the main thread (PERF-02).
    public func read<Value: Sendable>(
        _ id: UUID, profileDefaults: ProfileStore.Defaults,
        _ body: @Sendable (Document, CompanyProfile) throws -> Value
    ) throws -> Value {
        let document = try require(id)
        let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
        return try body(document, profile)
    }

    /// The stored page miniature of a finished document, read off the main thread (TD-09).
    public func thumbnailData(for id: UUID) throws -> Data? {
        try require(id).thumbnailData
    }

    /// The exact bytes finalized (LIFE-02).
    public func pdfData(for id: UUID) throws -> Data? {
        try require(id).pdfData
    }

    // MARK: Status changes

    /// Mark accepted, declined, open again, paid, unpaid, and Void. Each bumps the row to the top
    /// of the list and returns what Undo needs.
    @discardableResult
    public func transition(
        _ id: UUID, _ transition: Transition, now: Date, calendar: Calendar
    ) throws -> TransitionReceipt {
        // The day a status is dated: today on the device where it was changed.
        let today = CalendarDay(now, calendar: calendar)
        return try self.transaction {
            let document = try require(id)
            switch transition {
            case .markAccepted, .markDeclined, .reopen, .markPaid, .markUnpaid, .void: break
            case .finalize, .newVersion, .replace, .delete, .restore:
                throw StoreError.notAllowed(transition, document.state)
            }
            guard StateMachine.canApply(transition, kind: document.kind, state: document.state) else {
                throw StoreError.notAllowed(transition, document.state)
            }
            let result = try StateMachine.apply(transition, kind: document.kind, state: document.state)
            let receipt = TransitionReceipt(
                documentID: id, previousState: document.state, previousPaidDay: document.paidDay,
                previousAcceptedDay: document.acceptedDay, previousDeclinedDay: document.declinedDay,
                previousModifiedAt: document.modifiedAt, previousLastActivityAt: document.lastActivityAt,
                resultingState: result)
            document.state = result
            switch transition {
            case .markAccepted: document.acceptedDay = today
            case .markDeclined: document.declinedDay = today
            case .reopen:
                document.acceptedDay = nil
                document.declinedDay = nil
            case .markPaid: document.paidDay = today
            case .markUnpaid: document.paidDay = nil
            case .void:
                document.voidedAt = now
                // A version draft of a void invoice has nothing left to replace (LIFE-06).
                for draft in (document.versions ?? []) where draft.state == .draft { modelContext.delete(draft) }
            case .finalize, .newVersion, .replace, .delete, .restore: break
            }
            document.modifiedAt = now
            document.lastActivityAt = now
            return receipt
        }
    }

    /// Puts a status change back exactly: the state, its original date and the row's place.
    /// Void has no Undo. Only while the document is still as the change left it: after another
    /// change, from this device or another, the earlier Undo would overwrite it.
    public func undo(_ receipt: TransitionReceipt) throws {
        try transaction {
            guard let document = try modelContext.fetch(DocumentQueries.byID(receipt.documentID)).first,
                document.state == receipt.resultingState, receipt.resultingState != .void
            else { throw StoreError.undoNoLongerPossible }
            document.state = receipt.previousState
            document.paidDay = receipt.previousPaidDay
            document.acceptedDay = receipt.previousAcceptedDay
            document.declinedDay = receipt.previousDeclinedDay
            document.modifiedAt = receipt.previousModifiedAt
            document.lastActivityAt = receipt.previousLastActivityAt
        }
    }

    // MARK: Copies

    /// Invoice from an estimate (NEW-04 to NEW-06). A draft source is finalized and accepted in
    /// the same transaction, which needs its plan and rendered page.
    public func convertToInvoice(
        estimateID: UUID, finalizingDraft: (plan: FinalizePlan, rendered: RenderedDocument)? = nil,
        now: Date, calendar: Calendar, profileDefaults: ProfileStore.Defaults
    ) throws -> ConversionResult {
        try transaction {
            let estimate = try require(estimateID)
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            guard estimate.kind == .estimate, estimate.state != .deleted, estimate.state != .replaced else {
                throw StoreError.notAllowed(.finalize, estimate.state)
            }
            if estimate.state == .draft {
                guard let finalizingDraft else { throw StoreError.notAllowed(.finalize, .draft) }
                var token = DraftConversionUndo(
                    invoiceID: UUID(), estimateID: estimateID, allocatedNumber: finalizingDraft.plan.number,
                    previousNext: profile.configuredNext(for: .estimate),
                    previousNextEditedAt: profile.nextNumberEditedAt(for: .estimate),
                    previousValidUntil: estimate.validUntilDay, previousModifiedAt: estimate.modifiedAt,
                    previousLastActivityAt: estimate.lastActivityAt, previousSubtotal: estimate.subtotalAmount,
                    previousTax: estimate.taxAmount, previousTotal: estimate.totalAmount)
                try applyFinalize(
                    estimate, plan: finalizingDraft.plan, rendered: finalizingDraft.rendered, profile: profile,
                    calendar: calendar)
                estimate.state = .accepted
                estimate.acceptedDay = CalendarDay(now, calendar: calendar)
                let invoice = copy(estimate, as: .invoice, profile: profile, now: now)
                link(invoice, to: estimate)
                token.invoiceID = invoice.id
                return ConversionResult(invoiceID: invoice.id, undo: token)
            }
            let invoice = copy(estimate, as: .invoice, profile: profile, now: now)
            link(invoice, to: estimate)
            return ConversionResult(invoiceID: invoice.id, undo: nil)
        }
    }

    /// Only while the message shows and the invoice is untouched. The estimate is a draft again, so
    /// its number is free, and Next Number goes back unless another estimate was finalized since:
    /// then it is left alone and the free number waits to be chosen (NEW-04, NUM-06).
    public func undoDraftConversion(_ token: DraftConversionUndo, profileDefaults: ProfileStore.Defaults) throws {
        try transaction {
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            if profile.configuredNext(for: .estimate) == token.allocatedNumber.value + 1 {
                profile.setConfiguredNext(token.previousNext, for: .estimate, at: token.previousNextEditedAt)
            }
            let invoice = try require(token.invoiceID)
            let estimate = try require(token.estimateID)
            guard invoice.state == .draft, invoice.modifiedAt == invoice.createdAt, estimate.state == .accepted,
                estimate.number == token.allocatedNumber
            else { throw StoreError.undoNoLongerPossible }
            modelContext.delete(invoice)
            estimate.state = .draft
            estimate.number = nil
            estimate.issuedTerm = nil
            estimate.issueDay = nil
            estimate.finalizedAt = nil
            estimate.acceptedDay = nil
            estimate.validUntilDay = token.previousValidUntil
            estimate.taxRate = nil
            estimate.taxLabel = nil
            estimate.companySnapshotData = nil
            estimate.pdfData = nil
            estimate.thumbnailData = nil
            estimate.subtotalAmount = token.previousSubtotal
            estimate.taxAmount = token.previousTax
            estimate.totalAmount = token.previousTotal
            estimate.modifiedAt = token.previousModifiedAt
            estimate.lastActivityAt = token.previousLastActivityAt
            estimate.rebuildSearchText()
        }
    }

    /// The most recent invoice made from this estimate, in any of its versions, that is neither
    /// void nor deleted (NEW-04). Version drafts of an invoice are not separate invoices.
    public func existingInvoice(for estimateID: UUID) throws -> ExistingInvoice? {
        try require(estimateID).existingInvoice.map(ExistingInvoice.init)
    }

    /// A fresh draft of the same type: today's date, the default end date, no number, no version,
    /// no link to the original (NEW-07). For a new customer the customer's details stay behind
    /// (`CopiedContent`). Returns the copy's id.
    public func duplicate(
        _ id: UUID, for recipient: DuplicateRecipient = .sameCustomer, now: Date, profileDefaults: ProfileStore.Defaults
    ) throws -> UUID {
        try transaction {
            let original = try require(id)
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            return copy(original, as: original.kind, for: recipient, profile: profile, now: now).id
        }
    }

    /// Undo for Duplicate and for a version draft that was never changed: removes a draft for
    /// good, not to Recently Deleted.
    public func discardDraft(_ id: UUID) throws {
        try transaction {
            let document = try require(id)
            guard document.state == .draft else { throw StoreError.notAllowed(.delete, document.state) }
            modelContext.delete(document)
        }
    }

    /// Replace with new version (LIFE-04). A document has at most one version draft, so asking
    /// again returns the draft that is already open.
    public func newVersion(of id: UUID, now: Date) throws -> UUID {
        try transaction {
            let original = try require(id)
            guard StateMachine.canApply(.newVersion, kind: original.kind, state: original.state) else {
                throw StoreError.notAllowed(.newVersion, original.state)
            }
            if let open = (original.versions ?? []).first(where: { $0.state == .draft }) { return open.id }
            let draft = Document()
            draft.kind = original.kind
            copyContent(from: original, to: draft)
            draft.number = original.number.map {
                DocumentNumber(prefix: $0.prefix, value: $0.value, version: $0.version + 1)
            }
            draft.previousVersion = original
            draft.sourceEstimate = original.sourceEstimate
            draft.sourceEstimateNumberDisplay = original.sourceEstimateNumberDisplay
            draft.currencyCode = original.currencyCode
            draft.termsData = original.termsData
            draft.endDatePickedByUser = original.endDatePickedByUser
            draft.dueDay = original.endDatePickedByUser ? original.dueDay : nil
            draft.validUntilDay = original.endDatePickedByUser ? original.validUntilDay : nil
            // The one draft that does not follow the current tax setting: it corrects a document
            // the customer has already seen.
            draft.taxRate = original.taxRate
            draft.taxLabel = original.taxLabel
            draft.taxFromOriginal = true
            stamp(draft, now: now)
            return draft.id
        }
    }

    /// For a flagged duplicate number (NUM-05): opens a copy that takes the next number at
    /// finalize, and retires this one. An invoice is voided; an estimate cannot be, so it goes to
    /// Recently Deleted. Returns the copy's id.
    public func reissue(_ id: UUID, now: Date, profileDefaults: ProfileStore.Defaults) throws -> UUID {
        try transaction {
            let document = try require(id)
            guard document.duplicateNumberFlag, document.state.isFinalized, document.state != .replaced else {
                throw StoreError.notADuplicateNumber
            }
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            let copy = copy(document, as: document.kind, profile: profile, now: now)
            switch document.kind {
            case .invoice:
                document.state = .void
                document.voidedAt = now
                for draft in (document.versions ?? []) where draft.state == .draft { modelContext.delete(draft) }
            case .estimate:
                for member in chain(of: document) { markDeleted(member, now: now) }
            }
            document.reissuedAs = copy.id
            document.modifiedAt = now
            try DuplicateNumberDetector.run(in: modelContext)
            return copy.id
        }
    }

    // MARK: Delete, restore, purge

    /// Moves a draft, or an estimate with its whole version chain, to Recently Deleted (LIFE-07).
    public func softDelete(_ id: UUID, now: Date) throws {
        try transaction {
            let document = try require(id)
            guard StateMachine.canApply(.delete, kind: document.kind, state: document.state) else {
                throw StoreError.notAllowed(.delete, document.state)
            }
            let members = document.state == .draft ? [document] : chain(of: document)
            for member in members { markDeleted(member, now: now) }
        }
    }

    /// Brings a document back with every version that was deleted with it (LIFE-08). Restore in
    /// Recently Deleted moves it to the top of the list; Undo right after a delete keeps its
    /// earlier place, since deleting never changed it (LIST-09).
    public func restore(_ id: UUID, now: Date, keepingPlace: Bool = false) throws {
        try transaction {
            let document = try require(id)
            guard document.state == .deleted else { throw StoreError.notAllowed(.restore, document.state) }
            let group = deletedTogether(with: document)
            for member in group where member.stateBeforeDeletion == .draft {
                if let original = member.previousVersion, !group.contains(original) {
                    if let refusal = Self.refusal(restoring: member, of: original) {
                        throw StoreError.cannotRestore(refusal)
                    }
                }
            }
            for member in group {
                member.state = try StateMachine.apply(
                    .restore, kind: member.kind, state: .deleted, stateBeforeDeletion: member.stateBeforeDeletion)
                member.stateBeforeDeletion = nil
                member.deletedAt = nil
                member.modifiedAt = now
                if !keepingPlace { member.lastActivityAt = now }
            }
        }
    }

    /// Delete Now in Recently Deleted: removes one row for good, the versions deleted with it and no others.
    public func deleteNow(_ id: UUID, profileDefaults: ProfileStore.Defaults) throws {
        try transaction {
            let document = try require(id)
            guard document.state == .deleted else { throw StoreError.notAllowed(.delete, document.state) }
            try removeForGood(deletedTogether(with: document), profileDefaults: profileDefaults)
        }
    }

    /// Removes documents deleted more than 30 days ago (LIFE-08). Returns how many were removed.
    @discardableResult
    public func purgeExpired(now: Date, calendar: Calendar, profileDefaults: ProfileStore.Defaults) throws -> Int {
        try transaction {
            guard let cutoff = calendar.date(byAdding: .day, value: -PurgeJob.retentionDays, to: now) else { return 0 }
            let expired = try modelContext.fetch(DocumentQueries.deleted()).filter { ($0.deletedAt ?? now) < cutoff }
            try removeForGood(expired, profileDefaults: profileDefaults)
            return expired.count
        }
    }

    // MARK: Derived data

    /// After the tax setting changes: every draft's stored amounts follow at once (TAX-01).
    public func refreshDraftAmounts(profileDefaults: ProfileStore.Defaults) throws {
        try transaction {
            let settings = try ProfileStore.current(in: modelContext, defaults: profileDefaults).taxSettings
            for draft in try modelContext.fetch(DocumentQueries.list(filter: .drafts)) {
                draft.refreshDerived(settings: settings)
            }
        }
    }

    public func detectDuplicateNumbers() throws {
        try transaction { try DuplicateNumberDetector.run(in: modelContext) }
    }

    // MARK: Helpers

    func transaction<T>(_ body: () throws -> T) throws -> T {
        do {
            let result = try body()
            try modelContext.save()
            return result
        } catch {
            modelContext.rollback()
            throw error
        }
    }

    func require(_ id: UUID) throws -> Document {
        guard let document = try modelContext.fetch(DocumentQueries.byID(id)).first else {
            throw StoreError.documentNotFound(id)
        }
        return document
    }

    /// The newest finalized member of a version chain: what an estimate's invoice should mark accepted.
    private func currentVersion(of document: Document) -> Document {
        var current = document
        while let next = (current.versions ?? []).first(where: { $0.state.isFinalized }) { current = next }
        return current
    }

    private func chain(of document: Document) -> [Document] { document.versionChain }

    /// The versions deleted in the same action as this one: one row in Recently Deleted. A
    /// version draft discarded on another day is a separate row, restored and deleted on its own.
    private func deletedTogether(with document: Document) -> [Document] {
        chain(of: document).filter { $0.state == .deleted && $0.deletedAt == document.deletedAt }
    }

    /// A version draft comes back only while its original could still have one (LIFE-04): never a
    /// second draft, and never a draft that could not be finalized.
    static func refusal(restoring draft: Document, of original: Document) -> RestoreRefusal? {
        let number = original.number?.display ?? ""
        switch original.state {
        case .deleted: return .originalDeleted(number)
        case .void: return .originalVoided(number)
        case .replaced: return .originalReplaced(number)
        default: break
        }
        if (original.versions ?? []).contains(where: { $0 !== draft && $0.state == .draft }) {
            return .originalHasNewVersion(number)
        }
        guard StateMachine.canApply(.newVersion, kind: original.kind, state: original.state) else {
            return .originalUnavailable(number)
        }
        return nil
    }

    /// Deletes documents for good. A number no remaining document carries is remembered with the
    /// settings first, so it is never issued again (NUM-06). Versions share one number, which is
    /// remembered once, when the last of them goes.
    private func removeForGood(_ documents: [Document], profileDefaults: ProfileStore.Defaults) throws {
        let leaving = Set(documents.map(\.id))
        var retired: Set<RetiredNumber> = []
        for document in documents {
            guard let number = document.number else { continue }
            let entry = RetiredNumber(kind: document.kind, prefix: number.prefix, value: number.value)
            guard !retired.contains(entry) else { continue }
            let carriers = try NumberingQueries.carriers(of: entry, in: modelContext)
            if carriers.allSatisfy({ leaving.contains($0.id) }) { retired.insert(entry) }
        }
        if !retired.isEmpty {
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            profile.retiredNumbers = profile.retiredNumbers.union(retired)
        }
        for document in documents { modelContext.delete(document) }
    }

    private func markDeleted(_ document: Document, now: Date) {
        guard document.state != .deleted else { return }
        document.stateBeforeDeletion = document.state
        document.state = .deleted
        document.deletedAt = now
        document.modifiedAt = now
    }

    private func copy(
        _ source: Document, as kind: DocumentKind, for recipient: DuplicateRecipient = .sameCustomer,
        profile: CompanyProfile, now: Date
    ) -> Document {
        let copy = Document()
        copy.kind = kind
        copyContent(from: source, to: copy, for: recipient)
        copy.currencyCode = source.currencyCode
        copy.applyDefaultTerms(from: profile)
        stamp(copy, now: now)
        copy.refreshDerived(settings: profile.taxSettings)
        return copy
    }

    private func copyContent(
        from source: Document, to copy: Document, for recipient: DuplicateRecipient = .sameCustomer
    ) {
        let content = CopiedContent(
            customerName: source.customerName, customerPhone: source.customerPhone,
            customerEmail: source.customerEmail, address: source.address, jobName: source.jobName,
            notes: source.notes, lines: source.lineValues
        ).duplicated(for: recipient)
        copy.customerName = content.customerName
        copy.jobName = content.jobName
        copy.address = content.address
        copy.customerPhone = content.customerPhone
        copy.customerEmail = content.customerEmail
        copy.notes = content.notes
        modelContext.insert(copy)
        copy.setLines(content.lines, in: modelContext)
    }

    private func link(_ invoice: Document, to estimate: Document) {
        invoice.sourceEstimate = estimate
        // Kept as text so Re: survives the estimate being deleted (LIFE-07).
        invoice.sourceEstimateNumberDisplay = estimate.number?.base
    }

    private func stamp(_ draft: Document, now: Date) {
        draft.createdAt = now
        draft.modifiedAt = now
        draft.lastActivityAt = now
        draft.subtotalAmount = 0
        draft.rebuildSearchText()
    }
}

public enum PurgeJob {
    public static let retentionDays = 30
}

/// NUM-05: two devices can finalize the same number offline. Nothing is renumbered; both are
/// flagged, and the later one can be reissued.
public enum DuplicateNumberDetector {
    /// Groups by type, prefix and number: the printed number (NUM-05). Replaced versions, deleted
    /// documents and ones already reissued do not count.
    public static func run(in context: ModelContext) throws {
        let candidates = try context.fetch(FetchDescriptor<Document>(predicate: #Predicate { $0.numberValue != nil }))
        var groups: [String: [Document]] = [:]
        for document in candidates {
            guard let value = document.numberValue, let prefix = document.numberPrefix else { continue }
            let counts =
                document.state.isFinalized && document.state != .replaced && document.reissuedAs == nil
            if counts {
                groups["\(document.kindRaw)-\(prefix)-\(value)", default: []].append(document)
            } else if document.duplicateNumberFlag {
                document.duplicateNumberFlag = false
            }
        }
        for members in groups.values {
            let flag = members.count > 1
            for document in members where document.duplicateNumberFlag != flag { document.duplicateNumberFlag = flag }
        }
    }

    /// The member of a duplicate group that offers Reissue with a new number: the later finalize.
    public static func offersReissue(_ document: Document, among group: [Document]) -> Bool {
        guard document.duplicateNumberFlag else { return false }
        let latest = group.max {
            ($0.finalizedAt ?? .distantPast, $0.id.uuidString) < ($1.finalizedAt ?? .distantPast, $1.id.uuidString)
        }
        return latest?.id == document.id
    }
}
