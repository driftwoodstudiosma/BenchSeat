import OutLoudDomain
import SwiftUI

/// New line item (EDIT-15, screens 15 and 16): a full-height sheet that covers the page, so the
/// new line cannot be confused with lines already on the document.
struct NewLineSheet: View {
    @Bindable var model: EditorModel
    let term: DocumentTerm
    let laborWord: LaborWord
    @FocusState private var focus: LineField?
    @State private var confirmsDiscard = false

    private var hasContent: Bool { !(model.newLineDraft?.hasNoContent ?? true) }

    private var lineAmount: Decimal {
        model.newLineDraft?.values(currency: model.currency, locale: model.locale).amount(in: model.currency).amount
            ?? 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    summary
                    if model.newLineDraft != nil {
                        LineFields(
                            draft: model.binding(\.newLineDraft), model: model, laborWord: laborWord,
                            issues: model.newLineNeedsDescription ? [.missingDescription] : [], focus: $focus)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            .scrollDismissesKeyboard(.interactively)
            // While the keyboard is up it covers the buttons, so the fields keep the room (screen 15b).
            .safeAreaInset(edge: .bottom) { if focus == nil { footer } }
            .background(Palette.card)
            .navigationTitle("New line item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        if hasContent { confirmsDiscard = true } else { model.cancelNewLine() }
                    }
                }
            }
            .confirmationDialog("Discard this line?", isPresented: $confirmsDiscard, titleVisibility: .visible) {
                Button("Discard line", role: .destructive) { model.cancelNewLine() }
                Button("Keep editing", role: .cancel) {}
            }
        }
        .presentationDetents([.large])
        // Swiping down would drop typed work without asking; Cancel asks first (LINE-08).
        .interactiveDismissDisabled(hasContent)
        .task {
            // Focus taken while the sheet is still rising leaves the keyboard without its Done bar.
            try? await Task.sleep(for: .milliseconds(450))
            if focus == nil { focus = .description }
        }
        .onChange(of: model.newLineDraft?.description) { _, description in
            if description?.isEmpty == false { model.newLineNeedsDescription = false }
        }
    }

    private var summary: some View {
        HStack(spacing: 10) {
            Image(systemName: "doc.text").foregroundStyle(Palette.secondary).accessibilityHidden(true)
            Text(model.summaryLine(term)).foregroundStyle(Palette.secondary).lineLimit(1)
            Spacer(minLength: 8)
            Text(model.money(model.totals.total.amount))
                .fontWeight(.semibold)
                .monospacedDigit()
                .foregroundStyle(Palette.ink)
        }
        .font(.subheadline)
        .padding(.horizontal, 12)
        .frame(minHeight: 40)
        .background(Palette.background, in: .rect(cornerRadius: 10))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("new-line-summary")
    }

    private var footer: some View {
        VStack(spacing: 10) {
            Divider()
            HStack(alignment: .firstTextBaseline) {
                Text("This line").foregroundStyle(Palette.secondary)
                Spacer()
                Text(model.money(lineAmount))
                    .font(.title2.bold())
                    .monospacedDigit()
                    .foregroundStyle(Palette.ink)
                    .accessibilityIdentifier("new-line-amount")
            }
            .accessibilityElement(children: .combine)
            HStack {
                Text(model.newTotalLabel(term))
                Spacer()
                Text(model.money(model.totalWithNewLine.total.amount))
                    .monospacedDigit()
                    .accessibilityIdentifier("new-line-total")
            }
            .font(.subheadline)
            .foregroundStyle(Palette.secondary)
            .accessibilityElement(children: .combine)
            HStack(spacing: 10) {
                Button("Add + another") {
                    if model.addNewLine(keepOpen: true) { focus = .description }
                }
                .buttonStyle(OutlinedButtonStyle())
                Button("Add line") { model.addNewLine(keepOpen: false) }
                    .buttonStyle(PrimaryButtonStyle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
        .background(Palette.card)
    }
}
