import Foundation
import OutLoudDomain
import SwiftData

/// The small writes the finalize confirmation and a version draft can ask for before the
/// document itself is finalized.
extension DocumentStore {
    /// Use 30 days and finalize (SEND-10): the picked date is dropped, so the end date follows
    /// the default in Settings again and is worked out from the issue date.
    public func resetEndDateToDefault(_ id: UUID, now: Date, profileDefaults: ProfileStore.Defaults) throws {
        try transaction {
            let document = try require(id)
            guard document.state == .draft else { throw StoreError.notAllowed(.finalize, document.state) }
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            document.applyDefaultTerms(from: profile)
            document.modifiedAt = now
        }
    }

    /// Finalize and don't mention it again (SEND-10, SET-03).
    public func setRemindMissingCustomer(_ remind: Bool, now: Date, profileDefaults: ProfileStore.Defaults) throws {
        try transaction {
            let profile = try ProfileStore.current(in: modelContext, defaults: profileDefaults)
            guard profile.remindMissingCustomer != remind else { return }
            profile.remindMissingCustomer = remind
            profile.editedAt = now
        }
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
