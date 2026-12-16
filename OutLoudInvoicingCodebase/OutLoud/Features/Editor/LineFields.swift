import OutLoudDomain
import SwiftUI

enum LineField: Hashable {
    case description, quantity, price
}

/// A bordered input at least 52 pt tall (LINE-02). The border says focused or needs fixing.
struct FieldBox: ViewModifier {
    var isFocused: Bool
    var hasProblem = false
    /// The text field only takes taps on its text; the whole box is the target (A11Y-03).
    var focusOnTap: (() -> Void)?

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
            .contentShape(.rect(cornerRadius: 12))
            // Simultaneous, so a tap in the text still places the cursor.
            .simultaneousGesture(TapGesture().onEnded { focusOnTap?() }, isEnabled: focusOnTap != nil)
    }
}

/// The line sheet's fields, which follow the Charge By rules (TD-11).
struct LineFields: View {
    @Binding var draft: LineDraft
    let model: EditorModel
    let laborWord: LaborWord
    /// Blocking problems to mark and explain, once Preview has asked for them (VAL-02).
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
                            isFocused: focus.wrappedValue == .description, hasProblem: problem(.description) != nil,
                            focusOnTap: { focus.wrappedValue = .description })
                    )
                    .accessibilityIdentifier("line-description")
            }

            Picker("Category", selection: categoryBinding) {
                ForEach(LineCategory.allCases, id: \.self) { Text($0.title(laborWord)).tag($0) }
            }
            .pickerStyle(.segmented)
            .controlSize(.large)

            VStack(alignment: .leading, spacing: 6) {
                Text("Charge By").font(.subheadline).foregroundStyle(Palette.secondary)
                Picker("Charge By", selection: $draft.unit) {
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
                            FieldBox(
                                isFocused: focus.wrappedValue == .quantity, hasProblem: quantityProblem != nil,
                                focusOnTap: { focus.wrappedValue = .quantity })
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
                    // Return on a hardware keyboard, from the last field (ADAPT-04).
                    .onSubmit { model.anotherLine() }
                    .modifier(
                        FieldBox(
                            isFocused: focus.wrappedValue == .price, hasProblem: problem(.price) != nil,
                            focusOnTap: { focus.wrappedValue = .price })
                    )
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

/// The bar over the keyboard while a line field has focus (LINE-02). It is the sheet's own
/// inset, not a keyboard toolbar: iOS leaves that off when focus is set as the sheet rises. No
/// Done: Next walks the fields, and the last offers + Another Line and Hide Keyboard.
struct LineKeyboardBar: View {
    @Binding var draft: LineDraft
    let model: EditorModel
    var focus: FocusState<LineField?>.Binding

    var body: some View {
        HStack(spacing: 18) {
            if focus.wrappedValue == .quantity {
                ForEach(draft.unit.quickAmounts, id: \.self) { amount in
                    Button(amount.quickAmountTitle) { draft.addToQuantity(amount, locale: model.locale) }
                        .accessibilityLabel(amount.quickAmountSpoken)
                }
            }
            Spacer(minLength: 0)
            if let next = nextField {
                Button("Next") { focus.wrappedValue = next }
                    .fontWeight(.semibold)
                    .accessibilityIdentifier("keyboard-next")
            } else {
                Button {
                    model.anotherLine()
                } label: {
                    Text("+ Another Line").accessibilityLabel("Another Line")
                }
                .fontWeight(.semibold)
                .accessibilityIdentifier("keyboard-another-line")
                Button("Hide Keyboard", systemImage: "keyboard.chevron.compact.down") { Keyboard.dismiss() }
                    .labelStyle(.iconOnly)
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityIdentifier("keyboard-hide")
            }
        }
        .font(.body)
        .foregroundStyle(Palette.accent)
        .buttonStyle(KeyboardBarButtonStyle())
        .frame(minHeight: 44)
        .padding(.horizontal, 20)
        .padding(.vertical, 2)
        .background(Palette.card)
        .overlay(alignment: .top) { Rectangle().fill(Palette.separator).frame(height: 0.5) }
    }

    /// Description, then the quantity where the unit has one, then the price (LINE-02).
    private var nextField: LineField? {
        switch focus.wrappedValue {
        case .description: draft.unit.usesQuantity ? .quantity : .price
        case .quantity: .price
        case .price, nil: nil
        }
    }
}

// The bar's words are short; each still needs a 44 by 44 target (A11Y-03).
private struct KeyboardBarButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(.rect)
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}
