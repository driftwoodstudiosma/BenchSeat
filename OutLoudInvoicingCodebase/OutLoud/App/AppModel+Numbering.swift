import Foundation
import OutLoudDomain
import OutLoudPersistence

/// Numbering (NUM-02 to NUM-07). Every next number a view shows comes from the store's one
/// function, so no view works one out.
extension AppModel {
    /// The true next number of each type: the first unused at or above its Next Number.
    func nextNumbers() async -> [DocumentKind: DocumentNumber] {
        guard let store else { return [:] }
        var numbers: [DocumentKind: DocumentNumber] = [:]
        for kind in DocumentKind.allCases {
            numbers[kind] = try? await store.nextNumber(for: kind, profileDefaults: profileDefaults)
        }
        return numbers
    }

    func nextEstimateNumber(ifTerm term: DocumentTerm) async -> DocumentNumber? {
        guard let store else { return nil }
        return try? await store.nextEstimateNumber(ifTerm: term, profileDefaults: profileDefaults)
    }

    /// The numbering sheet's rules and facts, read once when it opens.
    func numberingSheet(for kind: DocumentKind) async -> NumberingSheet? {
        guard let store else { return nil }
        return try? await store.numberingSheet(for: kind, profileDefaults: profileDefaults)
    }

    /// Save in the numbering sheet. `finished` runs after the store answered, on Try Again too,
    /// so the sheet closes or shows the refusal whichever attempt got through (ERR-01).
    func saveNumbering(
        for kind: DocumentKind, prefixText: String, nextText: String,
        finished: @escaping @MainActor (NumberingSaveOutcome) -> Void
    ) async {
        await attempt { [self] store in
            let outcome = try await store.saveNumbering(
                for: kind, prefixText: prefixText, nextText: nextText, now: now, profileDefaults: profileDefaults)
            if case .saved = outcome { settingsChanged() }
            finished(outcome)
        }
    }

    #if TESTER_TOOLS
        func documentCount() async -> Int {
            guard let store else { return 0 }
            return (try? await store.documentCount()) ?? 0
        }

        /// Reset Test Data: every document goes and numbering starts again at 0001. The business
        /// details and settings stay. Tester builds only; never in the App Store build.
        func resetTestData() async {
            await attempt { [self] store in
                try await store.resetTestData(now: now, profileDefaults: profileDefaults)
                router.selection = nil
                clearThumbnails()
                settingsChanged()
            }
        }
    #endif
}

/// What a screen showing next numbers waits on: anything that can move one.
enum NextNumbers {
    @MainActor static func stamp(_ profile: CompanyProfile, _ app: AppModel) -> [String] {
        [
            profile.estimatePrefix, profile.invoicePrefix, String(profile.nextEstimateNumber),
            String(profile.nextInvoiceNumber), String(app.settingsStamp),
        ]
    }
}
