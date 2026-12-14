import OutLoudDomain
import SwiftUI

/// Edits a line that is already on the page (LINE-02, screens 17 and 18). New lines use NewLineSheet.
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
        return model.money(line?.values.amount(in: model.currency).amount ?? 0)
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
            .safeAreaInset(edge: .bottom) { if focus == nil { actions } }
            .background(Palette.card)
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear(perform: focusProblem)
        .onChange(of: model.openLineID) { focusProblem() }
    }

    private var actions: some View {
        HStack(spacing: 20) {
            Button("Delete", role: .destructive) {
                if let id = model.openLineID { model.deleteLine(id, undoManager: undoManager) }
            }
            .foregroundStyle(Palette.danger)
            .accessibilityLabel("Delete line item")
            Button("Duplicate") { model.duplicateOpenLine() }
                .foregroundStyle(Palette.accent)
            Spacer()
            Button("Done") { model.closeLine() }
                .buttonStyle(PrimaryButtonStyle())
                .frame(width: 120)
                .accessibilityIdentifier("line-done")
        }
        .font(.headline)
        .frame(minHeight: 52)
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(Palette.card)
    }

    /// Preview opened this line because of a problem: the cursor goes to the field that has it (VAL-02).
    private func focusProblem() {
        guard let first = issues.first else { return }
        switch first.field {
        case .description: focus = .description
        case .quantity: focus = .quantity
        case .price: focus = .price
        }
    }
}
