import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// Preview (SEND-01, screen 24): the exact page that will be finalized, and the only place
/// finalizing happens, so nobody finalizes a document without seeing it.
struct PreviewView: View {
    @Environment(AppModel.self) private var app
    @Query private var profiles: [CompanyProfile]
    @Query private var found: [Document]
    let id: UUID

    @State private var pdf: Data?
    @State private var provisional: String?
    @State private var question: FinalizeQuestion?
    /// Asked before `question` when a business name or customer is missing (SEND-10).
    @State private var nameQuestion: FinalizeQuestion?
    /// Its answer, acted on once the sheet has closed; a swipe down leaves it nil.
    @State private var nameAnswer: NameAnswer?
    @State private var failed: FinalizePrompt.Action?
    @State private var isFinalizing = false
    @State private var confirmsDelete = false

    init(id: UUID) {
        self.id = id
        _found = Query(DocumentQueries.byID(id))
    }

    private var profile: CompanyProfile? { profiles.first }
    private var term: DocumentTerm { profile?.documentTerm ?? .estimate }
    private var kind: DocumentKind { found.first?.kind ?? .estimate }

    /// Changes whenever the page would: an edit here or from another device, or a setting it prints.
    private var stamp: String {
        "\(found.first?.modifiedAt.timeIntervalSinceReferenceDate ?? 0)|\(profile?.editedAt.timeIntervalSinceReferenceDate ?? 0)"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 4) {
                HStack {
                    Text(pageLine)
                    Spacer()
                    Text("Pinch to zoom")
                }
                .font(.subheadline)
                .foregroundStyle(Palette.secondary)
                .padding(.horizontal, 20)
                .padding(.top, 8)
                if let pdf {
                    InlinePDFPage(data: pdf).accessibilityIdentifier("preview-page")
                }
                if let provisional {
                    Text(LifecycleWords.previewNote(provisional, kind, term))
                        .font(.subheadline)
                        .foregroundStyle(Palette.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 12)
                        .accessibilityIdentifier("provisional-note")
                }
            }
        }
        .background(Palette.background)
        .safeAreaInset(edge: .bottom) { finalizeBar }
        .navigationTitle("Preview")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Delete Draft", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                } label: {
                    Label("More", systemImage: "ellipsis")
                }
            }
        }
        .task(id: stamp) {
            // What is on screen is what gets finalized: a draft that changed under an open
            // confirmation closes it, and nothing is finalized (SEND-01).
            question = nil
            nameQuestion = nil
            nameAnswer = nil
            pdf = await app.pagePDF(for: id)
            provisional = await app.provisionalNumber(for: id)
        }
        .onChange(of: found.first?.state) { _, state in
            // Finalized or deleted on another device: there is no draft left to preview.
            if state != .draft, !isFinalizing { app.router.pushed = nil }
        }
        .alert("Couldn't Finalize", isPresented: failedBinding, presenting: failed) { action in
            Button("Try Again") { retry(action) }
            Button("OK", role: .cancel) {}
        } message: { _ in
            Text("Your draft is safe and no number was used.")
        }
        .confirmationDialog("Delete this draft?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete Draft", role: .destructive) { Task { await app.deleteDraft(id) } }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("It moves to Recently Deleted, where it is kept for 30 days.")
        }
    }

    /// Classic · Letter: the template and paper this page is drawn with.
    private var pageLine: String {
        let template: String =
            switch profile?.templateID {
            case "compact": String(localized: "Compact")
            case "statement": String(localized: "Statement")
            default: String(localized: "Classic")
            }
        let paper = profile?.paperSize == .a4 ? String(localized: "A4") : String(localized: "Letter")
        return "\(template) · \(paper)"
    }

    private var finalizeBar: some View {
        Button {
            Task {
                guard let asked = await app.finalizeQuestion(for: id) else { return }
                if asked.prompt.missing == .none { question = asked } else { nameQuestion = asked }
            }
        } label: {
            Label("Finalize", systemImage: "lock")
        }
        .buttonStyle(PrimaryButtonStyle())
        .disabled(provisional == nil || isFinalizing)
        .opacity(provisional == nil ? 0.4 : 1)
        .accessibilityIdentifier("finalize-button")
        // On the button, so iOS points the question at it.
        .confirmationDialog(
            question?.title ?? "", isPresented: questionBinding, titleVisibility: .visible, presenting: question
        ) { question in
            ForEach(question.actions, id: \.self) { action in
                Button(question.label(for: action, today: app.now, calendar: app.calendar, locale: app.locale)) {
                    run(action, for: question)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: { question in
            Text(question.message(today: app.now, calendar: app.calendar, locale: app.locale))
        }
        .sheet(item: $nameQuestion, onDismiss: nameQuestionClosed) { asked in
            MissingNameSheet(question: asked) { action in
                nameAnswer = NameAnswer(question: asked, action: action)
                nameQuestion = nil
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Palette.background)
        .overlay(alignment: .top) { Divider() }
    }

    /// After the sheet is gone, so the date question or the company profile can follow it.
    private func nameQuestionClosed() {
        guard let answer = nameAnswer else { return }
        nameAnswer = nil
        switch answer.action {
        case .addBusinessName: app.router.askForBusinessName()
        case .addCustomer: app.router.askForCustomerName(of: id)
        case .addBusinessAndCustomer: app.router.askForBusinessName(thenCustomerOf: id)
        default:
            // The passed date is asked next; the document is finalized only after that answer.
            if answer.question.prompt.asksAboutDate {
                question = answer.question
            } else {
                run(.finalize, for: answer.question)
            }
        }
    }

    private var questionBinding: Binding<Bool> {
        Binding(get: { question != nil }, set: { if !$0 { question = nil } })
    }

    private var failedBinding: Binding<Bool> {
        Binding(get: { failed != nil }, set: { if !$0 { failed = nil } })
    }

    private func run(_ action: FinalizePrompt.Action, for question: FinalizeQuestion) {
        isFinalizing = true
        Task {
            if await !app.finalize(question, action) {
                isFinalizing = false
                failed = action
            }
        }
    }

    /// The draft may have moved since the question was asked, so the page is planned again.
    private func retry(_ action: FinalizePrompt.Action) {
        Task {
            guard let question = await app.finalizeQuestion(for: id) else { return }
            run(action, for: question)
        }
    }
}

private struct NameAnswer {
    var question: FinalizeQuestion
    var action: FinalizePrompt.Action
}

/// Right after finalizing (SEND-08, screen 25b). Finalizing and sharing are separate steps:
/// the share sheet opens only if the user asks for it here.
struct FinalizedSheet: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Query private var found: [Document]
    let id: UUID
    @State private var shares = false
    @AccessibilityFocusState private var headingFocused: Bool

    init(id: UUID) {
        self.id = id
        _found = Query(DocumentQueries.byID(id))
    }

    var body: some View {
        let document = found.first
        let kind = document?.kind ?? .estimate
        let term = document?.issuedTerm ?? .estimate
        let customer = (document?.customerName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        VStack(spacing: 12) {
            Image(systemName: "checkmark")
                .font(.title2.weight(.semibold))
                .foregroundStyle(Palette.paid)
                .frame(width: 56, height: 56)
                .background(Palette.paidFill, in: .circle)
                .accessibilityHidden(true)
                .padding(.top, 28)
            Text("\(document?.number?.display ?? "") is finalized")
                .font(.title2.bold())
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($headingFocused)
                .accessibilityIdentifier("finalized-heading")
            Text(LifecycleWords.finalizedLine(customer: customer, kind, term))
                .font(.body)
                .foregroundStyle(Palette.secondary)
                .multilineTextAlignment(.center)
            Button {
                shares = true
                dismiss()
            } label: {
                Label(LifecycleWords.share(kind, term), systemImage: "square.and.arrow.up")
            }
            .buttonStyle(PrimaryButtonStyle())
            .accessibilityIdentifier("finalized-share")
            .padding(.top, 8)
            Button("Done") { dismiss() }
                .font(.headline)
                .foregroundStyle(Palette.accent)
                .frame(maxWidth: .infinity, minHeight: 52)
                .accessibilityIdentifier("finalized-done")
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Palette.background)
        .presentationDetents([.height(380), .large])
        .presentationDragIndicator(.visible)
        .onAppear { headingFocused = true }
        // Done and a swipe down both leave the share card on the document (SEND-09).
        .onDisappear {
            if shares {
                Task { await app.share(id) }
            } else {
                // Only while the document is still the one on screen.
                if app.router.selection?.documentID == id, app.router.pushed == nil { app.router.shareCard = id }
            }
        }
    }
}
