import Foundation

/// Where Choose an Estimate puts an estimate, and what choosing it does (NEW-04, option F).
/// The grouping comes from linked invoices only; estimates have no Invoiced status.
public struct PickerPlacement: Equatable, Sendable {
    public enum Group: Equatable, Sendable {
        case main
        case alreadyInvoiced
        case hidden
    }

    public enum Tap: Equatable, Sendable {
        case startInvoice
        /// A draft estimate is finalized and accepted on the way (screen 11c).
        case finalizeAndAcceptFirst
        case askDeclined
        /// The only live invoice is a draft: open it where it was left, create nothing.
        case reopenInvoiceDraft(UUID)
        /// Screen 11b. `number` is nil when the most recent live invoice is a draft.
        case askAlreadyInvoiced(open: UUID, number: String?)
    }

    public var group: Group
    public var tap: Tap
    /// What the status line shows after the status word in place of its date: an invoice number,
    /// or nil for "Invoice draft" when `showsInvoiceDraft`, or the usual detail.
    public var invoiceNumber: String?
    public var showsInvoiceDraft: Bool
    /// Already Invoiced is ordered by this, newest first.
    public var latestInvoiceDate: Date?

    public struct LinkedInvoice: Equatable, Sendable {
        public var id: UUID
        public var state: DocumentState
        public var number: String?
        public var isVersionDraft: Bool
        public var createdAt: Date
        public var issueDate: Date?

        public init(
            id: UUID, state: DocumentState, number: String?, isVersionDraft: Bool = false, createdAt: Date,
            issueDate: Date? = nil
        ) {
            self.id = id
            self.state = state
            self.number = number
            self.isVersionDraft = isVersionDraft
            self.createdAt = createdAt
            self.issueDate = issueDate
        }
    }

    /// `invoices` are those linked to any version of the estimate. A version draft of an invoice
    /// stands in for its original, so it never counts on its own.
    public init(estimateState: DocumentState, isVersionDraft: Bool, invoices: [LinkedInvoice]) {
        invoiceNumber = nil
        showsInvoiceDraft = false
        latestInvoiceDate = nil
        let hiddenStates: Set<DocumentState> = [.deleted, .replaced]
        guard !isVersionDraft, !hiddenStates.contains(estimateState) else {
            group = .hidden
            tap = .startInvoice
            return
        }
        let live = invoices.filter { !$0.isVersionDraft && ![.void, .deleted, .replaced].contains($0.state) }
        let finalized = live.filter { $0.state != .draft }
        latestInvoiceDate = live.map { $0.issueDate ?? $0.createdAt }.max()
        if let newest = live.max(by: { $0.createdAt < $1.createdAt }), !finalized.isEmpty {
            group = .alreadyInvoiced
            invoiceNumber = finalized.max { $0.createdAt < $1.createdAt }?.number
            tap = .askAlreadyInvoiced(open: newest.id, number: newest.state == .draft ? nil : newest.number)
        } else if let draft = live.max(by: { $0.createdAt < $1.createdAt }) {
            group = .main
            showsInvoiceDraft = true
            tap = .reopenInvoiceDraft(draft.id)
        } else {
            group = .main
            switch estimateState {
            case .draft: tap = .finalizeAndAcceptFirst
            case .declined: tap = .askDeclined
            default: tap = .startInvoice
            }
        }
    }
}
