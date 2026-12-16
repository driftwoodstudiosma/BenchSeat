import OutLoudDomain
import SwiftUI

/// Edits a line on the page, new or existing (LINE-02, screens 17 and 18). There is no Done:
/// swiping down, tapping the page or tapping another line keeps what was typed (LINE-08).
struct LineSheet: View {
    @Bindable var model: EditorModel
    let laborWord: LaborWord
    @Environment(\.undoManager) private var undoManager
    @FocusState private var focus: LineField?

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
                    HStack(alignment: .firstTextBaseline) {
                        Text("Line \(model.openLineNumber ?? 1)").font(.title3.bold())
                        Spacer()
                        Text(amount)
                            .font(.title.bold())
                            .monospacedDigit()
                            .accessibilityIdentifier("line-amount")
                    }
                    .foregroundStyle(Palette.ink)
                    if model.lineDraft != nil {
                        LineFields(
                            draft: model.binding(\.lineDraft), model: model, laborWord: laborWord, issues: issues,
                            focus: $focus)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 12)
            }
            .scrollDismissesKeyboard(.interactively)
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
        // A line set as the panel rises is an open, not a switch: a switch would take back a field
        // tapped meanwhile. The iPad panel can stay in place between opens, so the task may not run.
        .onChange(of: model.openLineID) { old, new in
            guard new != nil else { return }
            Task { await focusOnOpen(switched: old != nil) }
        }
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
            Spacer()
            Button {
                model.anotherLine()
            } label: {
                Text("+ Another Line").accessibilityLabel("Another Line")
            }
            .foregroundStyle(Palette.accent)
            .accessibilityIdentifier("another-line")
        }
        .font(.headline)
        .buttonStyle(LineActionStyle())
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(Palette.card)
    }

    /// A new row starts typing at once; a line Preview opened goes to the field with the
    /// problem (VAL-02); any other line waits for a tap.
    private func focusOnOpen(switched: Bool) async {
        if model.openLineIsNew {
            // Focus taken while the sheet is still rising can be dropped. A field the user
            // tapped in the meantime keeps the cursor; + Another Line always starts afresh.
            if focus == nil { try? await Task.sleep(for: .milliseconds(450)) }
            if switched || focus == nil { focus = .description }
            return
        }
        guard let first = issues.first else { return }
        switch first.field {
        case .description: focus = .description
        case .quantity: focus = .quantity
        case .price: focus = .price
        }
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
