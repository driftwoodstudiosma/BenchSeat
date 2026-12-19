import Foundation
import OutLoudDomain
import SwiftData

/// The small writes the finalize confirmation and a version draft can ask for before the
/// document itself is finalized.
/// A draft's end date as it was before Use the Default Date, kept until the finalize succeeds.
public struct PickedEndDate: Equatable, Sendable {
    var documentID: UUID
    var paymentTerms: PaymentTerms
    var validityPeriod: ValidityPeriod
    var pickedByUser: Bool
    var dueDay: CalendarDay?
    var validUntilDay: CalendarDay?
    var modifiedAt: Date
}

/// What Undo needs after Paid On… changed a paid invoice's day.
public struct PaidDayReceipt: Equatable, Sendable {
    var documentID: UUID
    var previous: CalendarDay?
    var new: CalendarDay
    var previousModifiedAt: Date
}

extension DocumentStore {
    /// Use 30 days and finalize (SEND-10): the picked date is dropped, so the end date follows
    /// the default in Settings again and is worked out from the issue date.
    @discardableResult
    public func resetEndDateToDefault(
        _ id: UUID, now: Date, profileDefaults: ProfileStore.Defaults
    ) throws -> PickedEndDate {
        try transaction {
            let document = try require(id)
            guard document.state == .draft else { throw StoreError.notAllowed(.finalize, document.state) }
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            let before = PickedEndDate(
                documentID: id, paymentTerms: document.paymentTerms, validityPeriod: document.validityPeriod,
                pickedByUser: document.endDatePickedByUser, dueDay: document.dueDay,
                validUntilDay: document.validUntilDay, modifiedAt: document.modifiedAt)
            document.applyDefaultTerms(from: profile)
            document.modifiedAt = now
            return before
        }
    }

    /// The finalize that followed Use the Default Date failed: the draft gets its picked date
    /// back, so a failed finalize changes nothing (ERR-01).
    public func restoreEndDate(_ before: PickedEndDate) throws {
        try transaction {
            guard let document = try modelContext.fetch(DocumentQueries.byID(before.documentID)).first,
                document.state == .draft
            else { return }
            document.paymentTerms = before.paymentTerms
            document.validityPeriod = before.validityPeriod
            document.endDatePickedByUser = before.pickedByUser
            document.dueDay = before.dueDay
            document.validUntilDay = before.validUntilDay
            document.modifiedAt = before.modifiedAt
        }
    }

    /// An invoice draft takes the tax its estimate was accepted with, in place of the current
    /// setting, and the question is settled. It then holds its tax the way a version draft does.
    public func useSourceTax(for id: UUID, now: Date, profileDefaults: ProfileStore.Defaults) throws -> DraftTax? {
        try transaction {
            let document = try require(id)
            guard document.state == .draft, document.kind == .invoice, let source = document.sourceEstimate,
                source.state.isFinalized
            else { return nil }
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            document.taxFromOriginal = true
            document.taxRate = source.taxRate
            document.taxLabel = source.taxLabel
            document.sourceTaxSettled = true
            document.refreshDerived(settings: profile.taxSettings)
            document.modifiedAt = now
            return DraftTax(rate: source.taxRate, label: source.taxLabel)
        }
    }

    // MARK: The paid date (LIFE-11)

    /// Paid On…: the day the money came, any day up to today. It may be before the issue day:
    /// an invoice is often written after the money arrived. Mark Paid itself still stamps today.
    public func setPaidDay(_ id: UUID, to day: CalendarDay, today: CalendarDay, now: Date) throws -> PaidDayReceipt {
        try transaction {
            let document = try require(id)
            guard document.kind == .invoice, document.state == .paid else {
                throw StoreError.notAllowed(.markPaid, document.state)
            }
            guard day <= today else {
                throw StoreError.notAllowed(.markPaid, document.state)
            }
            let receipt = PaidDayReceipt(
                documentID: id, previous: document.paidDay, new: day, previousModifiedAt: document.modifiedAt)
            document.paidDay = day
            document.modifiedAt = now
            return receipt
        }
    }

    /// Only while the invoice is still paid on the day the change set.
    public func undoPaidDay(_ receipt: PaidDayReceipt) throws {
        try transaction {
            guard let document = try modelContext.fetch(DocumentQueries.byID(receipt.documentID)).first,
                document.state == .paid, document.paidDay == receipt.new
            else { throw StoreError.undoNoLongerPossible }
            document.paidDay = receipt.previous
            document.modifiedAt = receipt.previousModifiedAt
        }
    }

    // MARK: The device's date (SEND-10)

    /// The newest finalized document of this type, by its issue day: what a finalize is checked
    /// against, since a device date before it is probably wrong.
    public func newestIssued(_ kind: DocumentKind) throws -> FinalizePrompt.Input.Newest? {
        let raw = kind.rawValue
        var descriptor = FetchDescriptor<Document>(
            predicate: #Predicate { $0.kindRaw == raw && $0.issueDayRaw != nil },
            sortBy: [SortDescriptor(\.issueDayRaw, order: .reverse), SortDescriptor(\.numberValue, order: .reverse)])
        descriptor.fetchLimit = 1
        guard let newest = try modelContext.fetch(descriptor).first, let day = newest.issueDay,
            let number = newest.number
        else { return nil }
        return .init(number: number.display, issueDay: day)
    }

    /// Use 7%, Remove tax or Add sales tax on a version draft (LIFE-04): from now on this draft
    /// follows the tax setting like any other draft. Only this draft changes.
    public func useCurrentTax(for id: UUID, now: Date, profileDefaults: ProfileStore.Defaults) throws {
        try transaction {
            let document = try require(id)
            guard document.state == .draft, document.taxFromOriginal else { return }
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            document.taxFromOriginal = false
            document.taxRate = nil
            document.taxLabel = nil
            document.refreshDerived(settings: profile.taxSettings)
            document.modifiedAt = now
        }
    }
}
