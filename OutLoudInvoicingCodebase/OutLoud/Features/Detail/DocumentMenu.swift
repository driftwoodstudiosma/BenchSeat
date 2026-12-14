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
            duplicate
        } else {
            if place == .row { rowLead }
            status
            Section {
                if can(.newVersion) {
                    Button("Replace with new version", systemImage: "pencil") {
                        Task { await app.requestNewVersion(of: id) }
                    }
                }
                duplicate
                if snapshot.hasEarlierVersions {
                    Button("Previous versions", systemImage: "clock.arrow.circlepath") {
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
        }
        if can(.markPaid) {
            Button("Mark paid", systemImage: "checkmark") {
                act(.markPaid, String(localized: "\(number) marked paid"))
            }
        }
        if snapshot.kind == .estimate, snapshot.state.isFinalized {
            Button("Start invoice", systemImage: "doc.text") {
                Task { await app.requestInvoice(from: id) }
            }
        }
    }

    @ViewBuilder private var status: some View {
        Section {
            if can(.markUnpaid) {
                Button("Mark unpaid", systemImage: "arrow.uturn.backward") {
                    act(.markUnpaid, String(localized: "\(number) marked unpaid"))
                }
            }
            if can(.markAccepted) {
                Button("Mark accepted", systemImage: "checkmark") {
                    act(.markAccepted, String(localized: "\(number) marked accepted"))
                }
            }
            if can(.markDeclined) {
                Button("Mark declined", systemImage: "xmark") {
                    act(.markDeclined, String(localized: "\(number) marked declined"))
                }
            }
            if can(.reopen) {
                Button("Mark Open again", systemImage: "arrow.uturn.backward") { act(.reopen, nil) }
            }
        }
    }

    private var duplicate: some View {
        Button("Duplicate", systemImage: "square.on.square") {
            let message =
                snapshot.number.map { String(localized: "Copied from \($0)") }
                ?? String(localized: "Copied from draft")
            Task { await app.duplicate(id, message: message) }
        }
    }

    @ViewBuilder private var destructive: some View {
        if can(.void) {
            Button("Void invoice", systemImage: "xmark.circle", role: .destructive) {
                Task { await app.requestVoid(id) }
            }
        }
        if can(.delete) {
            let title = snapshot.isDraft ? String(localized: "Delete draft") : LifecycleWords.delete(snapshot.term)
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
                if let message = question.message { Text(message) }
            }
            .confirmationDialog(
                "Couldn't prepare the PDF",
                isPresented: Binding(get: { app.shareFailure != nil }, set: { if !$0 { app.shareFailure = nil } }),
                titleVisibility: .visible, presenting: app.shareFailure
            ) { id in
                Button("Try again") { Task { await app.share(id) } }
                Button("Cancel", role: .cancel) {}
            } message: { _ in
                Text("Nothing was changed. Check that your \(DeviceWords.name) has free space, then try again.")
            }
    }

    @ViewBuilder private func buttons(for question: DocumentQuestion) -> some View {
        let id = question.documentID
        switch question.kind {
        case .void:
            Button("Void invoice", role: .destructive) { Task { await app.void(id) } }
        case .replace:
            Button("Replace with new version") { Task { await app.startNewVersion(of: id) } }
        case .deleteEstimate:
            Button(LifecycleWords.delete(question.term), role: .destructive) { Task { await app.delete(id) } }
        case .deleteDraft:
            Button("Delete draft", role: .destructive) { Task { await app.delete(id) } }
        case .startFromDeclined:
            Button("Start invoice") { Task { await app.startInvoice(from: id) } }
        case .startWithInvoice(let invoiceID, let number):
            Button(number.map { String(localized: "Open \($0)") } ?? String(localized: "Open draft")) {
                app.router.open(invoiceID)
            }
            Button("Start another invoice") { Task { await app.startInvoice(from: id) } }
        }
    }
}
