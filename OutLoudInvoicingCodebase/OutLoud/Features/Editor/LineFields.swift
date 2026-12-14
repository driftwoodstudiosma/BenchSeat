import OutLoudDomain
import SwiftUI

enum LineField: Hashable {
    case description, quantity, price
}

/// A bordered input at least 52 pt tall (LINE-02). The border says focused or needs fixing.
struct FieldBox: ViewModifier {
    var isFocused: Bool
    var hasProblem = false

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(minHeight: 52)
            .background(Palette.card, in: .rect(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        hasProblem ? Palette.danger : isFocused ? Palette.accent : Palette.separator,
                        lineWidth: hasProblem || isFocused ? 2 : 1)
            }
    }
}

/// The fields both line sheets share, so they follow the same Charge by rules (TD-11).
struct LineFields: View {
    @Binding var draft: LineDraft
    let model: EditorModel
    let laborWord: LaborWord
    /// The problems to mark and explain. Empty until Preview or Add line has asked for them.
    var issues: [ValidationIssue] = []
    var focus: FocusState<LineField?>.Binding

    private var choices: [LineUnit] {
        let offered = LineUnit.choices(for: draft.category)
        // A choice the category does not offer stays selectable until the user changes it (LINE-11).
        return offered.contains(draft.unit) ? offered : offered + [draft.unit]
    }

    private func problem(_ field: ValidationIssue.Field) -> String? {
        issues.first { $0.field == field }?.message(for: draft.unit)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            labeled("Description", problem: problem(.description)) {
                TextField("Description", text: $draft.description, axis: .vertical)
                    .lineLimit(1...5)
                    .labelsHidden()
                    .focused(focus, equals: .description)
                    .modifier(
                        FieldBox(
                            isFocused: focus.wrappedValue == .description, hasProblem: problem(.description) != nil)
                    )
                    .accessibilityIdentifier("line-description")
            }

            Picker("Category", selection: categoryBinding) {
                ForEach(LineCategory.allCases, id: \.self) { Text($0.title(laborWord)).tag($0) }
            }
            .pickerStyle(.segmented)
            .controlSize(.large)

            VStack(alignment: .leading, spacing: 6) {
                Text("Charge by").font(.subheadline).foregroundStyle(Palette.secondary)
                Picker("Charge by", selection: $draft.unit) {
                    ForEach(choices, id: \.self) { Text($0.choiceTitle).tag($0) }
                }
                .pickerStyle(.segmented)
                .controlSize(.large)
            }

            numbers

            if model.showsTaxable {
                Toggle("Taxable", isOn: $draft.isTaxable)
                    .tint(Palette.accent)
                    .frame(minHeight: 44)
            }
        }
        .font(.body)
        .foregroundStyle(Palette.ink)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                if focus.wrappedValue == .quantity {
                    ForEach(draft.unit.quickAmounts, id: \.self) { amount in
                        Button(amount.quickAmountTitle) { draft.addToQuantity(amount, locale: model.locale) }
                            .accessibilityLabel(amount.quickAmountSpoken)
                    }
                }
                Spacer()
                Button("Done") { Keyboard.dismiss() }.fontWeight(.semibold).accessibilityIdentifier("keyboard-done")
            }
        }
    }

    @ViewBuilder private var numbers: some View {
        let quantityProblem = draft.unit.usesQuantity ? problem(.quantity) : nil
        HStack(alignment: .top, spacing: 10) {
            if draft.unit.usesQuantity {
                labeled(draft.unit.quantityLabel, problem: quantityProblem) {
                    TextField(draft.unit.quantityLabel, text: quantityBinding)
                        .keyboardType(.decimalPad)
                        .monospacedDigit()
                        .focused(focus, equals: .quantity)
                        .modifier(
                            FieldBox(isFocused: focus.wrappedValue == .quantity, hasProblem: quantityProblem != nil)
                        )
                        .accessibilityIdentifier("line-quantity")
                }
                .frame(width: 110)
                Image(systemName: "multiply")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.secondary)
                    .frame(height: 52)
                    .padding(.top, 26)
                    .accessibilityHidden(true)
            }
            labeled(draft.unit.priceLabel, problem: problem(.price)) {
                TextField(draft.unit.priceLabel, text: priceBinding)
                    .keyboardType(model.currency.minorUnits == 0 ? .numberPad : .decimalPad)
                    .monospacedDigit()
                    .focused(focus, equals: .price)
                    .modifier(FieldBox(isFocused: focus.wrappedValue == .price, hasProblem: problem(.price) != nil))
                    .accessibilityIdentifier("line-price")
            }
        }
    }

    private func labeled(_ label: String, problem: String?, @ViewBuilder field: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.subheadline).foregroundStyle(Palette.secondary).accessibilityHidden(true)
            field()
            if let problem {
                Text(problem)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.danger)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var categoryBinding: Binding<LineCategory> {
        Binding(
            get: { draft.category },
            set: { draft.setCategory($0, taxableByDefault: model.taxSettings.taxableByDefault) })
    }

    // Text the number rules refuse never reaches the draft, so the field cannot hold a letter
    // or a minus sign (LINE-10).
    private var quantityBinding: Binding<String> {
        Binding(
            get: { draft.quantityText },
            set: { if LineDraft.accepts(quantity: $0, locale: model.locale) { draft.quantityText = $0 } })
    }

    private var priceBinding: Binding<String> {
        Binding(
            get: { draft.priceText },
            set: {
                if LineDraft.accepts(price: $0, currency: model.currency, locale: model.locale) { draft.priceText = $0 }
            })
    }
}
