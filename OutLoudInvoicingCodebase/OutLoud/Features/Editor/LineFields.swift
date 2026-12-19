import OutLoudDomain
import SwiftUI

/// A field of the line sheet: the Domain's, so Next follows the rule its tests check (LINE-02).
typealias LineField = ValidationIssue.Field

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
                    .onChange(of: draft.description) { _, new in
                        let kept = TextRules.limited(new, to: TextLimit.lineDescription)
                        if kept != new { draft.description = kept }
                    }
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
                    // Return on a hardware keyboard, from the last field: Add Another Line (ADAPT-04).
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
/// inset, not a keyboard toolbar: iOS leaves that off when focus is set as the sheet rises. Next
/// goes to the next empty field; once the line is complete, Add Another Line takes its place.
/// The keyboard is put away with the checkmark in the sheet's header, not from here.
struct LineKeyboardBar: View {
    @Binding var draft: LineDraft
    let model: EditorModel
    var focus: FocusState<LineField?>.Binding

    var body: some View {
        let complete = draft.isComplete(currency: model.currency, locale: model.locale)
        HStack(spacing: 8) {
            if focus.wrappedValue == .quantity, !draft.unit.quickAmounts.isEmpty {
                // Done is one of the helpers: it follows the quick amounts and scrolls with them
                // under the fade (LINE-14).
                KeyboardHelperRow {
                    ForEach(draft.unit.quickAmounts, id: \.self) { amount in
                        KeyboardHelper(
                            title: amount.quickAmountTitle, spoken: amount.quickAmountSpoken(draft.unit),
                            identifier: amount.quickAmountIdentifier
                        ) { draft.addToQuantity(amount, locale: model.locale) }
                    }
                    if complete { done }
                }
            } else {
                // With no quick amounts Done has the leading edge to itself, away from Add
                // Another Line at the trailing edge (LINE-14; owner, December 19).
                if complete { done }
                Spacer(minLength: 0)
            }
            if complete {
                // Beside the quick amounts on a narrow screen the symbol gives way to the words.
                ViewThatFits(in: .horizontal) {
                    anotherLine(showsSymbol: true)
                    anotherLine(showsSymbol: false)
                }
            } else if let next = draft.nextEmptyField(
                after: focus.wrappedValue, currency: model.currency, locale: model.locale)
            {
                // A helper too: the one filled shape on a bar only ever means the line is done (LINE-02).
                KeyboardHelper(
                    title: String(localized: "Next"), spoken: String(localized: "Next field"), identifier: "bar-next"
                ) {
                    focus.wrappedValue = next
                }
            }
        }
        .frame(minHeight: 44)
        .padding(.horizontal, 16)
        .padding(.vertical, 2)
        .background(Palette.card)
        .overlay(alignment: .top) { Rectangle().fill(Palette.separator).frame(height: 0.5) }
    }

    /// Finish: exactly what the sheet's checkmark does, and only once the line is complete (LINE-14).
    private var done: some View {
        KeyboardHelper(
            title: String(localized: "Done"), systemImage: "checkmark", spoken: String(localized: "Done"),
            hint: String(localized: "Closes the line"), identifier: "bar-done"
        ) {
            model.finishLine(focus: focus)
        }
    }

    private func anotherLine(showsSymbol: Bool) -> some View {
        Button {
            model.anotherLine()
        } label: {
            HStack(spacing: 4) {
                if showsSymbol { Image(systemName: "plus").accessibilityHidden(true) }
                Text("Add Another Line").lineLimit(1)
            }
        }
        .buttonStyle(FilledCapsuleStyle())
        .fixedSize()
        .accessibilityIdentifier("keyboard-another-line")
    }
}

extension EditorModel {
    /// Closes the line in one tap, keyboard and all, as a swipe does. The sheet's checkmark and
    /// the keyboard bar's Done are this one path (LINE-08, LINE-14).
    func finishLine(focus: FocusState<LineField?>.Binding) {
        focus.wrappedValue = nil
        Keyboard.dismiss()
        closeLine()
    }
}

/// Add Another Line once the line is complete: the one filled control in the sheet (LINE-07).
struct FilledCapsuleStyle: ButtonStyle {
    /// 44 on the keyboard's bar; 52 in the bottom row, which the resting sheet draws slightly reduced.
    var minHeight: CGFloat = 44

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(Palette.card)
            .padding(.horizontal, 14)
            .frame(minHeight: minHeight)
            .background(Palette.accent.opacity(configuration.isPressed ? 0.8 : 1), in: .capsule)
            .contentShape(.capsule)
    }
}
