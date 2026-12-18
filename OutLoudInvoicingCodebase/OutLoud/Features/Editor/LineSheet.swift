import OutLoudDomain
import SwiftUI

/// Edits a line on the page, new or existing (LINE-02, screens 17 and 18). Nothing has to be
/// tapped to keep a line: swiping down, the checkmark, tapping the page or tapping another line
/// all keep what was typed (LINE-08).
struct LineSheet: View {
    @Bindable var model: EditorModel
    let laborWord: LaborWord
    let term: DocumentTerm
    /// The height of everything in the sheet with the keyboard down, for its resting detent (LINE-01).
    var contentHeight: Binding<CGFloat>?
    @Environment(\.undoManager) private var undoManager
    @FocusState private var focus: LineField?
    @State private var bodyHeight: CGFloat = 0
    @State private var actionsHeight: CGFloat = 0
    @State private var announcedLineID: UUID?
    /// Lines completed with the status showing, on this device. The status teaches that the sheet
    /// has no Save; after a few lines it has done that, and the room goes back to the fields (LINE-02).
    @AppStorage(LineStatusHint.key) private var completedLinesSeen = 0
    /// The line the status shows for, decided when the line opens, so it never vanishes mid-line.
    @State private var statusLineID: UUID?

    private var issues: [ValidationIssue] {
        model.openLineID.flatMap { model.problems[$0] } ?? []
    }

    private var amount: String {
        let line = model.lines.first { $0.id == model.openLineID }
        guard let values = line?.values, values.hasAmount else { return model.money(0) }
        return model.money(values.amount(in: model.currency).amount)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    header
                    if model.lineDraft != nil {
                        LineFields(
                            draft: model.binding(\.lineDraft), model: model, laborWord: laborWord, issues: issues,
                            focus: $focus)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 12)
                .onGeometryChange(for: CGFloat.self, of: \.size.height) {
                    bodyHeight = $0; reportHeight()
                }
            }
            .scrollDismissesKeyboard(.interactively)
            // Sized to its content, so there is nothing to scroll unless the content is taller than the room.
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if focus == nil {
                    actions
                } else if model.lineDraft != nil {
                    LineKeyboardBar(draft: model.binding(\.lineDraft), model: model, focus: $focus)
                }
            }
            .background(Palette.card)
            .toolbar(.hidden, for: .navigationBar)
        }
        .task { await focusOnOpen(switched: false) }
        .onAppear { decideStatus() }
        // Said once, when the line first becomes complete, never on every keystroke (LINE-02).
        .onChange(of: model.openLineIsComplete) { wasComplete, isComplete in
            guard isComplete, !wasComplete, let id = model.openLineID, id != announcedLineID else { return }
            announcedLineID = id
            if id == statusLineID { completedLinesSeen += 1 }
            var words = AttributedString(LineStatusWords.onDocument(model.kind, term))
            words.accessibilitySpeechAnnouncementPriority = .low
            AccessibilityNotification.Announcement(words).post()
        }
        // A line set as the panel rises is an open, not a switch: a switch would take back a field
        // tapped meanwhile. The iPad panel can stay in place between opens, so the task may not run.
        .onChange(of: model.openLineID) { old, new in
            decideStatus()
            guard new != nil else { return }
            Task { await focusOnOpen(switched: old != nil) }
        }
    }

    /// The label, the live amount with the document total under it, and the checkmark; the status
    /// runs the full width under them, so it stays on one line beside a large amount.
    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .center, spacing: 12) {
                Text("Line \(model.openLineNumber ?? 1)")
                    .font(.title3.bold())
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(amount)
                        .font(.title.bold())
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .accessibilityIdentifier("line-amount")
                    if model.showsDocumentTotalInSheet {
                        documentTotal
                    }
                }
                doneButton
            }
            if statusLineID != nil, statusLineID == model.openLineID {
                status
            }
        }
        .foregroundStyle(Palette.ink)
    }

    /// The figure in the page's total band, which the sheet covers, live with the open line
    /// (LINE-02, LINE-05). Read in order after the amount; never announced on its own.
    private var documentTotal: some View {
        Text(verbatim: "\(model.totalLabel(term)) \(model.money(model.totals.total.amount))")
            .font(.subheadline)
            .monospacedDigit()
            .foregroundStyle(Palette.secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .accessibilityIdentifier("line-document-total")
    }

    private func decideStatus() {
        guard statusLineID != model.openLineID else { return }
        statusLineID = completedLinesSeen < LineStatusHint.lines ? model.openLineID : nil
    }

    /// The visible sign that the page is keeping up (LINE-05): typing, then on the document.
    /// VoiceOver hears the completion on every line, shown or not.
    @ViewBuilder private var status: some View {
        if model.openLineIsComplete {
            Label(LineStatusWords.onDocument(model.kind, term), systemImage: "checkmark")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.paid)
                .labelStyle(StatusLabelStyle())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(LineStatusWords.onDocument(model.kind, term))
                .accessibilityIdentifier("line-status")
        } else {
            Text(LineStatusWords.typing(model.kind, term))
                .font(.subheadline)
                .foregroundStyle(Palette.secondary)
                .accessibilityIdentifier("line-status")
        }
    }

    /// Closes the line in one tap, keyboard and all, as a swipe does (owner, December 17: a
    /// checkmark reads as done). It never decides whether the line is kept (LINE-08).
    private var doneButton: some View {
        let complete = model.openLineIsComplete
        return Button {
            focus = nil
            Keyboard.dismiss()
            model.closeLine()
        } label: {
            Image(systemName: "checkmark")
                .font(.body.weight(.semibold))
                .foregroundStyle(complete ? Palette.card : Palette.accent)
                // 46, so the target stays at least 44 in the resting sheet, which iOS draws
                // slightly reduced (A11Y-03).
                .frame(width: 46, height: 46)
                .background(complete ? Palette.accent : Palette.tint, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Done")
        .accessibilityIdentifier("line-done")
    }

    private var actions: some View {
        HStack(spacing: 20) {
            Button("Delete", role: .destructive) {
                if let id = model.openLineID { model.deleteLine(id, undoManager: undoManager) }
            }
            .foregroundStyle(Palette.danger)
            .accessibilityLabel("Delete Line Item")
            Button("Duplicate") { model.duplicateOpenLine() }
                .foregroundStyle(model.canDuplicateOpenLine ? Palette.accent : Palette.secondary)
                .disabled(!model.canDuplicateOpenLine)
            Spacer(minLength: 0)
            anotherLineButton
        }
        .font(.headline)
        .buttonStyle(LineActionStyle())
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(Palette.card)
        .onGeometryChange(for: CGFloat.self, of: \.size.height) {
            actionsHeight = $0; reportHeight()
        }
    }

    /// Filled once the line is complete, plain until then; never required (LINE-07).
    @ViewBuilder private var anotherLineButton: some View {
        if model.openLineIsComplete {
            Button("Add Another Line", systemImage: "plus") { model.anotherLine() }
                .buttonStyle(FilledCapsuleStyle(minHeight: 52))
                .accessibilityIdentifier("another-line")
        } else {
            Button("Add Another Line", systemImage: "plus") { model.anotherLine() }
                .foregroundStyle(Palette.accent)
                .accessibilityIdentifier("another-line")
        }
    }

    private func reportHeight() {
        guard let contentHeight, actionsHeight > 0 else { return }
        let height = (bodyHeight + actionsHeight).rounded(.up)
        if abs(contentHeight.wrappedValue - height) > 0.5 { contentHeight.wrappedValue = height }
    }

    /// A new row starts typing at once; a line Preview opened goes to the field with the
    /// problem (VAL-02); any other line waits for a tap.
    private func focusOnOpen(switched: Bool) async {
        if model.openLineIsNew {
            // Focus taken while the sheet is still rising can be dropped. A field the user
            // tapped in the meantime keeps the cursor; Add Another Line always starts afresh.
            if focus == nil { try? await Task.sleep(for: .milliseconds(450)) }
            if switched || focus == nil { focus = .description }
            return
        }
        guard let first = issues.first else { return }
        focus = first.field
    }
}

// Text buttons get the full 52 pt row as their target, not just the height of the words (LINE-02).
private struct LineActionStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(minHeight: 52)
            .contentShape(.rect)
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

// The checkmark sits close to the words, at the status text's size.
private struct StatusLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon
            configuration.title
        }
    }
}

/// How long the line sheet shows its status (LINE-02): until this many lines have been completed
/// with it showing, on this device.
enum LineStatusHint {
    static let key = "lineStatusLinesSeen"
    static let lines = 3
}
