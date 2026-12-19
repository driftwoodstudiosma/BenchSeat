import Foundation
import OutLoudDomain
import SwiftData

/// Stores written before December 18 held a document's dates as moments. This fills each
/// calendar day from its old moment once and clears the moment, so those documents keep their
/// dates. The day is read in the calendar given, the device's, which is where the document was
/// most likely made. Removed with the six old properties at the schema review before release.
public enum LegacyDates {
    @discardableResult
    public static func convert(in context: ModelContext, calendar: Calendar) throws -> Int {
        // One short predicate per fetch: together they are more than the compiler will check.
        var found: [PersistentIdentifier: Document] = [:]
        let predicates: [Predicate<Document>] = [
            #Predicate { $0.issueDate != nil }, #Predicate { $0.dueDate != nil },
            #Predicate { $0.validUntil != nil }, #Predicate { $0.paidAt != nil },
            #Predicate { $0.acceptedAt != nil }, #Predicate { $0.declinedAt != nil },
        ]
        for predicate in predicates {
            for document in try context.fetch(FetchDescriptor(predicate: predicate)) {
                found[document.persistentModelID] = document
            }
        }
        let documents = Array(found.values)
        for document in documents {
            func day(_ date: Date?, keeping current: Int?) -> Int? {
                current ?? date.map { CalendarDay($0, calendar: calendar).rawValue }
            }
            document.issueDayRaw = day(document.issueDate, keeping: document.issueDayRaw)
            document.dueDayRaw = day(document.dueDate, keeping: document.dueDayRaw)
            document.validUntilDayRaw = day(document.validUntil, keeping: document.validUntilDayRaw)
            document.paidDayRaw = day(document.paidAt, keeping: document.paidDayRaw)
            document.acceptedDayRaw = day(document.acceptedAt, keeping: document.acceptedDayRaw)
            document.declinedDayRaw = day(document.declinedAt, keeping: document.declinedDayRaw)
            document.issueDate = nil
            document.dueDate = nil
            document.validUntil = nil
            document.paidAt = nil
            document.acceptedAt = nil
            document.declinedAt = nil
        }
        if !documents.isEmpty { try context.save() }
        return documents.count
    }
}
