import OutLoudDomain
import SwiftUI

/// The actions a document's state allows (Requirements 9.2), for the long-press menu of a row
/// (LIST-10) and the More menu of a finished document. The screen leaves out what its own
/// buttons already offer.
struct DocumentMenu: View {
    enum Place { case row, screen }

    @Environment(AppModel.self) private var app
    let snapshot: RowSnapshot
    let place: Place
    /// The stored PDF is not on this device, so there is nothing to print or save.
    var pdfMissing = false

    private var id: UUID { snapshot.id }
    private var number: String { snapshot.number ?? "" }

    private func can(_ transition: Transition) -> Bool {
        StateMachine.canApply(transition, kind: snapshot.kind, state: snapshot.state)
    }

    private func act(_ transition: Transition, _ message: String?) {
        Task { await app.apply(transition, to: id, message: message) }
    }

    var body: some View {
        if snapshot.state == .replaced {
            printButton
            saveButton
            duplicate
        } else {
            if place == .row { rowLead }
            if place == .screen {
                Section {
                    printButton
                    saveButton
                }
            }
            status
            Section {
                if can(.newVersion) {
                    Button("Replace with New Version", systemImage: "pencil") {
                        Task { await app.requestNewVersion(of: id) }
                    }
                }
                duplicate
                if snapshot.hasEarlierVersions {
                    Button("Previous Versions", systemImage: "clock.arrow.circlepath") {
                        app.router.showPreviousVersions(of: id)
                    }
                }
            }
            Section { destructive }
        }
    }

    /// What the document's own screen shows as buttons.
    @ViewBuilder private var rowLead: some View {
        if snapshot.isDraft {
            Button("Finalize", systemImage: "lock") { Task { await app.previewOrEdit(id) } }
        } else {
            Button("Share", systemImage: "square.and.arrow.up") { Task { await app.share(id) } }
            printButton
            saveButton
        }
        if can(.markPaid) {
            Button("Mark Paid", systemImage: "checkmark") {
                act(.markPaid, String(localized: "\(number) marked paid"))
            }
        }
        if snapshot.kind == .estimate, snapshot.state.isFinalized {
            Button("Start Invoice", systemImage: "doc.text") {
                Task { await app.requestInvoice(from: id) }
            }
        }
    }

    @ViewBuilder private var status: some View {
        Section {
            if can(.markUnpaid) {
                Button("Mark Unpaid", systemImage: "arrow.uturn.backward") {
                    act(.markUnpaid, String(localized: "\(number) marked unpaid"))
                }
            }
            if snapshot.kind == .invoice, snapshot.state == .paid {
                Button("Paid On…", systemImage: "calendar") { app.router.sheet = .paidOn(id) }
            }
            if can(.markAccepted) {
                Button("Mark Accepted", systemImage: "checkmark") {
                    act(.markAccepted, String(localized: "\(number) marked accepted"))
                }
            }
            if can(.markDeclined) {
                Button("Mark Declined", systemImage: "xmark") {
                    act(.markDeclined, String(localized: "\(number) marked declined"))
                }
            }
            if can(.reopen) {
                Button("Mark Open Again", systemImage: "arrow.uturn.backward") {
                    act(.reopen, String(localized: "\(number) marked open"))
                }
            }
        }
    }

    /// The same PDF as Share, through the system panel; no question and no toast (SEND-07,
    /// Styling Guidelines 8.1). Never on a draft (SEND-07).
    @ViewBuilder private var printButton: some View {
        if app.canPrint, snapshot.state.isFinalized {
            // iOS reads a menu item by its title; the menu itself names the document.
            Button("Print", systemImage: "printer") { Task { await app.printDocument(id) } }
                .disabled(pdfMissing)
        }
    }

    /// The same PDF, through the system's own save screen (SEND-15).
    @ViewBuilder private var saveButton: some View {
        if snapshot.state.isFinalized {
            Button("Save to Files", systemImage: "folder") { Task { await app.saveToFiles(id) } }
                .disabled(pdfMissing)
        }
    }

    private var duplicate: some View {
        DuplicateChoices(snapshot: snapshot)
    }

    @ViewBuilder private var destructive: some View {
        if can(.void) {
            Button("Void Invoice", systemImage: "xmark.circle", role: .destructive) {
                Task { await app.requestVoid(id) }
            }
        }
        if can(.delete) {
            let title = snapshot.isDraft ? String(localized: "Delete Draft") : LifecycleWords.delete(snapshot.term)
            Button(title, systemImage: "trash", role: .destructive) {
                Task { await app.requestDelete(id) }
            }
        }
    }
}

/// The question an action asks first, and the share that could not be prepared. Standard iOS
/// presentations; the golden screens fix their words, not their layout (ADAPT-05).
struct DocumentQuestions: ViewModifier {
    @Environment(AppModel.self) private var app

    func body(content: Content) -> some View {
        @Bindable var app = app
        content
            .confirmationDialog(
                app.question?.title(calendar: app.calendar, locale: app.locale, today: app.now) ?? "",
                isPresented: Binding(get: { app.question != nil }, set: { if !$0 { app.question = nil } }),
                titleVisibility: .visible, presenting: app.question
            ) { question in
                buttons(for: question)
                Button("Cancel", role: .cancel) {}
            } message: { question in
                Text(question.message(calendar: app.calendar, locale: app.locale, today: app.now))
            }
            .confirmationDialog(
                "Couldn't Prepare the PDF",
                isPresented: Binding(get: { app.pdfFailure != nil }, set: { if !$0 { app.pdfFailure = nil } }),
                titleVisibility: .visible, presenting: app.pdfFailure
            ) { failure in
                Button("Try Again") { Task { await app.retry(failure) } }
                Button("Cancel", role: .cancel) {}
            } message: { _ in
                Text("Nothing was changed. Check that your \(DeviceWords.name) has free space, then try again.")
            }
    }

    @ViewBuilder private func buttons(for question: DocumentQuestion) -> some View {
        let id = question.documentID
        switch question.kind {
        case .void:
            Button("Void Invoice", role: .destructive) { Task { await app.void(id) } }
        case .startFromDeclined:
            Button("Start Invoice") { Task { await app.startInvoice(from: id) } }
        case .startWithInvoice(let invoiceID, let number, _):
            Button(number.map { String(localized: "Open \($0)") } ?? String(localized: "Open Draft")) {
                app.router.open(invoiceID)
            }
            Button("Start Another Invoice") { Task { await app.startInvoice(from: id) } }
        case .newVersion:
            Button("Start New Version") { Task { await app.startNewVersion(of: id) } }
        }
    }
}
