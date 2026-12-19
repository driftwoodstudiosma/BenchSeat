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
    @State private var provisionalTerm: DocumentTerm?
    @State private var question: FinalizeQuestion?
    /// Asked before `question`: unfinished lines, then a missing business name or customer (SEND-10).
    @State private var ask: Ask?
    /// Its answer, acted on once the sheet has closed; a swipe down leaves it nil.
    @State private var askAnswer: AskAnswer?
    @State private var failed: FinalizePrompt.Action?
    @State private var isFinalizing = false
    /// Finalize and Don't Ask Again was tapped: the message shows once the document is finalized.
    @State private var stoppedAsking = false
    /// The setting it turns off is one the page's stamp follows; the question that comes next stays up.
    @State private var keepsQuestionOnce = false

    init(id: UUID) {
        self.id = id
        _found = Query(DocumentQueries.byID(id))
    }

    private var profile: CompanyProfile? { profiles.first }
    private var term: DocumentTerm { provisionalTerm ?? profile?.documentTerm ?? .estimate }
    private var kind: DocumentKind { found.first?.kind ?? .estimate }

    /// Lines with no description, price or quantity, for the strip (SEND-01). Read from the
    /// stored lines, which are few; no file is touched.
    private var unfinishedCount: Int {
        guard let document = found.first else { return 0 }
        return LineValidator.documentIssues(document.lineValues, currency: document.currency, taxRate: nil)
            .unfinishedLines.count
    }

    /// Changes whenever the page would: an edit here or from another device, a setting it
    /// prints, or the day, since the page shows the date it would be finalized with (DATE-01).
    private var stamp: String {
        "\(found.first?.modifiedAt.timeIntervalSinceReferenceDate ?? 0)|\(profile?.editedAt.timeIntervalSinceReferenceDate ?? 0)|\(app.today.rawValue)"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 4) {
                if unfinishedCount > 0 { unfinishedStrip }
                Text(pageLine)
                    .font(.subheadline)
                    .foregroundStyle(Palette.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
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
        .navigationTitle("Preview")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaBar(edge: .bottom) {
            finalizeButton
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
        }
        .toolbar { moreMenu }
        .sheet(item: $ask, onDismiss: askClosed) { asked in
            FinalizeAskSheet(question: asked.question, step: asked.step) { action in
                askAnswer = AskAnswer(ask: asked, action: action)
                ask = nil
            }
        }
        .task(id: stamp) {
            // What is on screen is what gets finalized: a draft that changed under an open
            // confirmation closes it, and nothing is finalized (SEND-01).
            if keepsQuestionOnce {
                keepsQuestionOnce = false
            } else {
                question = nil
                ask = nil
                askAnswer = nil
            }
            pdf = await app.pagePDF(for: id)
            let next = await app.provisional(for: id)
            provisional = next?.number
            provisionalTerm = next?.term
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
    }

    /// A draft never prints (SEND-07), so Delete Draft is the menu's one action (SEND-01).
    @ToolbarContentBuilder private var moreMenu: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Button("Delete Draft", systemImage: "trash", role: .destructive) {
                    Task { await app.deleteDraft(id) }
                }
            } label: {
                Label("More", systemImage: "ellipsis")
            }
            .accessibilityIdentifier("preview-more")
        }
    }

    /// In the app's chrome, never on the page or the PDF (SEND-01).
    private var unfinishedStrip: some View {
        HStack(spacing: 12) {
            Text(
                unfinishedCount == 1
                    ? String(localized: "1 line is unfinished")
                    : String(localized: "\(unfinishedCount) lines are unfinished")
            )
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Palette.due)
            .accessibilityIdentifier("unfinished-strip")
            Spacer(minLength: 8)
            Button("Show") { app.router.showUnfinishedLines(of: id) }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.accent)
                .buttonStyle(.borderless)
                .frame(minHeight: 44)
                .accessibilityIdentifier("unfinished-show")
        }
        .padding(.horizontal, 14)
        .background(Palette.dueFill, in: .rect(cornerRadius: 12))
        .padding(.horizontal, 16)
        .padding(.top, 8)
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

    /// The one tinted button, full width, in a bar the app pins; no background or divider of its
    /// own (SEND-02, VIS-04).
    private var finalizeButton: some View {
        Button {
            Task {
                guard let asked = await app.finalizeQuestion(for: id) else { return }
                if asked.prompt.unfinishedLineCount > 0 {
                    ask = Ask(question: asked, step: .unfinishedLines)
                } else {
                    proceed(after: nil, asked)
                }
            }
        } label: {
            Label("Finalize", systemImage: "lock").pinnedBarLabel(fills: true)
        }
        .barMainAction()
        .disabled(provisional == nil || isFinalizing)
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
    }

    /// After the sheet is gone, so the next question or the company profile can follow it.
    private func askClosed() {
        guard let answer = askAnswer else { return }
        askAnswer = nil
        let question = answer.ask.question
        switch answer.action {
        case .fixUnfinishedLines: app.router.showUnfinishedLines(of: id)
        case .addBusinessDetails: app.router.askForBusinessDetails()
        case .addCustomer: app.router.askForCustomerName(of: id)
        case .addBusinessAndCustomer: app.router.askForBusinessDetails(thenCustomerOf: id)
        case .finalizeAndStopAsking:
            // Off at the tap, whatever a later question's answer is (SEND-10; owner, December 19).
            stoppedAsking = true
            keepsQuestionOnce = true
            Task {
                await app.update(.remindMissingCustomer(false))
                proceed(after: answer.ask.step, question)
            }
        default: proceed(after: answer.ask.step, question)
        }
    }

    /// Each question's Finalize leads to the next one that applies; the last one finalizes.
    /// Two sets of choice buttons never show at once (SEND-10).
    private func proceed(after step: FinalizeAskSheet.Step?, _ asked: FinalizeQuestion) {
        if step == nil || step == .unfinishedLines, asked.prompt.asksAboutNames {
            // A sheet that has just closed needs a moment before the next one can rise.
            Task {
                if step != nil { try? await Task.sleep(for: .milliseconds(100)) }
                ask = Ask(question: asked, step: .names)
            }
        } else if asked.prompt.asksAboutDate {
            question = asked
        } else if step != nil {
            // The confirmation was this sheet: Finalize finalizes.
            run(.finalize, for: asked)
        } else {
            question = asked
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
        keepsQuestionOnce = false
        Task {
            if await !app.finalize(question, action) {
                isFinalizing = false
                failed = action
            } else if stoppedAsking {
                // No Undo: on a finished document it could be read as undoing the finalize.
                app.toast = Toast(message: String(localized: "Won't ask again. Change it in Settings › Documents."))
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

private struct Ask: Identifiable {
    var question: FinalizeQuestion
    var step: FinalizeAskSheet.Step
    var id: String { "\(question.id)-\(step)" }
}

private struct AskAnswer {
    var ask: Ask
    var action: FinalizePrompt.Action
}
