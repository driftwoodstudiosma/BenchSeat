import OutLoudDomain
import OutLoudPersistence
import OutLoudServices
import UIKit

/// A PDF handed to the system print panel (SEND-07, SEND-14).
nonisolated struct PrintItem: Identifiable, Sendable {
    let id = UUID()
    var documentID: UUID
    var data: Data
    var jobName: String
}

/// A PDF that could not be prepared (ERR-05), and what it was for, so Try Again repeats it.
struct PDFFailure: Identifiable {
    enum Action { case share, print, printDraft }

    let id = UUID()
    var documentID: UUID
    var action: Action
}

extension AppModel {
    // MARK: Print (SEND-07, SEND-14, ERR-05)

    /// Apple leaves Print out where no printing is possible (HIG, Printing).
    var canPrint: Bool { UIPrintInteractionController.isPrintingAvailable }

    /// The same PDF Share sends, PAID or VOID included. Nothing is recorded (SEND-06). A draft
    /// is left alone: it prints only from Preview (SEND-14).
    func printDocument(_ id: UUID) async {
        guard let store else { return }
        let isDraft = try? await store.read(id, profileDefaults: profileDefaults) { document, _ in
            document.state == .draft
        }
        guard isDraft == false else { return }
        let item = try? await store.read(id, profileDefaults: profileDefaults) { document, _ -> PrintItem? in
            guard let data = ShownPDF.finished(document) else { return nil }
            try SharePreparer.failIfAsked()
            return PrintItem(
                documentID: id, data: data,
                jobName: FileNamer.printJobName(number: document.number?.display, customer: document.customerName))
        }
        hand(item ?? nil, id, .print)
    }

    /// The draft as Preview shows it, with Draft for its number and DRAFT over every page.
    /// Rendered here and never stored, so no number is used and the draft does not change.
    func printDraft(_ id: UUID) async {
        guard let store else { return }
        let (now, calendar, locale) = (now, calendar, locale)
        let item = try? await store.read(id, profileDefaults: profileDefaults) { document, profile -> PrintItem? in
            guard
                let data = ShownPDF.draft(document, profile: profile, now: now, calendar: calendar, locale: locale)
            else { return nil }
            try SharePreparer.failIfAsked()
            return PrintItem(
                documentID: id, data: data,
                jobName: FileNamer.printJobName(number: nil, customer: document.customerName))
        }
        hand(item ?? nil, id, .printDraft)
    }

    private func hand(_ item: PrintItem?, _ id: UUID, _ action: PDFFailure.Action) {
        if let item { printItem = item } else { pdfFailure = PDFFailure(documentID: id, action: action) }
    }

    /// The print panel closed, printed or not.
    func printEnded() {
        printItem = nil
    }

    func retry(_ failure: PDFFailure) async {
        switch failure.action {
        case .share: await share(failure.documentID)
        case .print: await printDocument(failure.documentID)
        case .printDraft: await printDraft(failure.documentID)
        }
    }
}
