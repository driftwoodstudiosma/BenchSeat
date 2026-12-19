import OutLoudDomain
import OutLoudPersistence
import OutLoudServices
import UIKit

/// A PDF handed to the system print panel (SEND-07).
nonisolated struct PrintItem: Identifiable, Sendable {
    let id = UUID()
    var documentID: UUID
    var data: Data
    var jobName: String
}

/// A PDF handed to the system's save screen (SEND-15).
nonisolated struct SaveItem: Identifiable, Sendable {
    let id = UUID()
    var documentID: UUID
    var data: Data
    var name: String
}

/// A PDF that could not be prepared (ERR-05), and what it was for, so Try Again repeats it.
struct PDFFailure: Identifiable {
    enum Action { case share, print, save }

    let id = UUID()
    var documentID: UUID
    var action: Action
}

extension AppModel {
    // MARK: Print (SEND-07, ERR-05)

    /// Apple leaves Print out where no printing is possible (HIG, Printing).
    var canPrint: Bool { UIPrintInteractionController.isPrintingAvailable }

    /// The same PDF Share sends, PAID or VOID included. Nothing is recorded (SEND-06). A draft
    /// never prints (SEND-07).
    func printDocument(_ id: UUID) async {
        guard let store, await isDraft(id) == false else { return }
        let item = try? await store.read(id, profileDefaults: profileDefaults) { document, _ -> PrintItem? in
            guard let data = ShownPDF.finished(document) else { return nil }
            try SharePreparer.failIfAsked()
            return PrintItem(
                documentID: id, data: data,
                jobName: FileNamer.printJobName(number: document.number?.display, customer: document.customerName))
        }
        if let item = item ?? nil { printItem = item } else { await pdfNotPrepared(id, .print) }
    }

    /// nil when the document cannot be read.
    private func isDraft(_ id: UUID) async -> Bool? {
        try? await store?.read(id, profileDefaults: profileDefaults) { document, _ in document.state == .draft }
    }

    /// Trying again helps when the file could not be written, never when the stored PDF is not
    /// on this device: that is said plainly, with nothing to retry (ERR-05, LIFE-02).
    func pdfNotPrepared(_ id: UUID, _ action: PDFFailure.Action) async {
        let missing = try? await store?.read(id, profileDefaults: profileDefaults) { document, _ in
            document.state.isFinalized && document.pdfData == nil
        }
        if missing == true {
            toast = Toast(message: String(localized: "This document's PDF isn't on this \(DeviceWords.name) yet."))
        } else {
            pdfFailure = PDFFailure(documentID: id, action: action)
        }
    }

    /// The print panel closed, printed or not.
    func printEnded() {
        printItem = nil
    }

    // MARK: Save to Files (SEND-15, ERR-05)

    /// The bytes Share and Print send, named as the shared file. Nothing is recorded (SEND-06),
    /// and a draft is never saved.
    func saveToFiles(_ id: UUID) async {
        guard let store, await isDraft(id) == false else { return }
        let item = try? await store.read(id, profileDefaults: profileDefaults) { document, _ -> SaveItem? in
            guard let data = ShownPDF.finished(document) else { return nil }
            try SharePreparer.failIfAsked()
            return SaveItem(
                documentID: id, data: data,
                name: FileNamer.pdfName(number: document.number?.display, customer: document.customerName))
        }
        if let item = item ?? nil {
            saveItem = item
        } else {
            await pdfNotPrepared(id, .save)
        }
    }

    func retry(_ failure: PDFFailure) async {
        switch failure.action {
        case .share: await share(failure.documentID)
        case .print: await printDocument(failure.documentID)
        case .save: await saveToFiles(failure.documentID)
        }
    }
}
