import OutLoudDomain
import OutLoudPersistence
import SwiftUI

/// Sales tax (TAX-01 to TAX-06, screen 38). The switch and the category switches save at
/// once; the rate and the label save when their field is left, never per keystroke (SET-01).
struct SalesTaxView: View {
    @Environment(AppModel.self) private var app
    let profile: CompanyProfile
    @State private var rateText = ""
    @State private var label = ""
    /// The settings last sent to the store, until the profile shows them. Every change starts from
    /// this, so one made right after another (the switch off, then the field it hid committing) never
    /// builds on the older value and undoes the first (TAX-01, TAX-02).
    @State private var pending: TaxSettings?
    @FocusState private var focus: Field?

    private enum Field { case rate, label }

    private var settings: TaxSettings { pending ?? profile.taxSettings }

    var body: some View {
        Form {
            Section {
                Toggle("Charge Sales Tax", isOn: binding(\.isEnabled))
                    .tint(Palette.accent)
                    .accessibilityIdentifier("tax-switch")
            } footer: {
                Text("Off by default. Turning it off removes tax from drafts. Finished documents keep theirs.")
            }
            if settings.isEnabled {
                Section {
                    LabeledContent("Rate") {
                        // The percent sign is part of the text while the field is not being
                        // edited, so the field is one plain control with nothing beside it.
                        TextField("Rate", text: $rateText, prompt: Text(verbatim: Self.shown("0")))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .monospacedDigit()
                            .focused($focus, equals: .rate)
                            .accessibilityIdentifier("tax-rate")
                    }
                    LabeledContent("Label on Documents") {
                        TextField("Label on Documents", text: $label, prompt: Text("Sales tax"))
                            .multilineTextAlignment(.trailing)
                            .focused($focus, equals: .label)
                            .submitLabel(.done)
                            .accessibilityIdentifier("tax-label")
                            .onChange(of: label) { _, new in
                                let kept = TextRules.limited(new, to: TextLimit.taxLabel)
                                if kept != new { label = kept }
                            }
                    }
                } footer: {
                    // On with no rate adds no tax, so the page says why none shows (TAX-02).
                    if !typed().applies {
                        Text("Tax is added to documents once a rate is entered.")
                    }
                }
                Section {
                    ForEach(LineCategory.allCases, id: \.self) { category in
                        Toggle(
                            category.title(profile.laborWord),
                            isOn: Binding(
                                get: { settings.taxableByDefault.contains(category) },
                                set: { isOn in
                                    var copy = settings
                                    if isOn {
                                        copy.taxableByDefault.insert(category)
                                    } else {
                                        copy.taxableByDefault.remove(category)
                                    }
                                    save(copy)
                                })
                        )
                        .tint(Palette.accent)
                        .accessibilityIdentifier("tax-default-\(category.rawValue)")
                    }
                } header: {
                    Text("Taxable by Default")
                } footer: {
                    Text(
                        "New lines start taxable or not based on their category. You can change it on any line. You decide the rate and which lines are taxable. Tax rules vary by place and by kind of job."
                    )
                }
                Section {
                    example
                } header: {
                    Text("Example with your settings")
                } footer: {
                    Text("A made-up job, so you can see how your switches work.")
                }
            }
        }
        .settingsScreen(String(localized: "Sales Tax"))
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focus = nil }
            }
        }
        .onAppear(perform: load)
        .onChange(of: focus) { old, new in
            if new == .rate { rateText = Self.plain(rateText) }
            if old != nil { commitText() }
            if old == .rate { rateText = Self.shown(Self.plain(rateText)) }
        }
        .onChange(of: rateText) { _, new in
            guard focus == .rate else { return }
            let kept = Self.rateInput(new, locale: app.locale)
            if kept != new { rateText = kept }
        }
        .onDisappear(perform: commitText)
        .onChange(of: profile.taxSettings) { _, live in
            if live == pending { pending = nil }
        }
    }

    /// Digits and one decimal separator, at most 2 digits before it and 3 after (TAX-02).
    static func rateInput(_ text: String, locale: Locale) -> String {
        let separator = locale.decimalSeparator ?? "."
        var whole = ""
        var fraction: String?
        for character in DigitInput.western(text) {
            if character.isASCII, character.isNumber {
                if fraction == nil {
                    if whole.count < 2 { whole.append(character) }
                } else if fraction!.count < 3 {
                    fraction!.append(character)
                }
            } else if String(character) == separator || character == ".", fraction == nil {
                fraction = ""
            }
        }
        return fraction.map { whole + separator + $0 } ?? whole
    }

    private static func plain(_ text: String) -> String { text.replacingOccurrences(of: "%", with: "") }

    private static func shown(_ number: String) -> String { number.isEmpty ? "" : number + "%" }

    private func load() {
        rateText = settings.rate == 0 ? "" : Self.shown(DecimalInput.format(settings.rate, locale: app.locale))
        label = settings.label
    }

    private func binding(_ keyPath: WritableKeyPath<TaxSettings, Bool>) -> Binding<Bool> {
        Binding(
            get: { settings[keyPath: keyPath] },
            set: { value in
                var copy = typed()
                copy[keyPath: keyPath] = value
                save(copy)
            })
    }

    /// The saved settings with whatever is typed in the two fields.
    private func typed() -> TaxSettings {
        var copy = settings
        copy.rate = DecimalInput.parse(Self.plain(rateText), locale: app.locale) ?? 0
        let trimmed = label.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.label = trimmed.isEmpty ? String(localized: "Sales tax") : trimmed
        return copy
    }

    private func commitText() {
        guard settings.isEnabled else { return }
        let copy = typed()
        if label != copy.label { label = copy.label }
        save(copy)
    }

    private func save(_ new: TaxSettings) {
        guard new != settings else { return }
        pending = new
        Task { await app.update(.tax(new)) }
    }

    /// $280.00 of work and $500.00 of materials, taxed as the switches above say, with the two lines
    /// shown so the subtotal and the taxed amount can be followed (TAX-07). Other is left out.
    private var example: some View {
        let current = typed()
        let currency = profile.currency
        let examples: [(LineCategory, Decimal)] = [(.labor, 280), (.materials, 500)]
        let lines = examples.map { category, price in
            LineValues(
                description: "", category: category, unit: .flat, quantity: nil, price: price,
                isTaxable: current.taxableByDefault.contains(category))
        }
        let totals = Totals.compute(lines, currency: currency, taxRate: current.rate)
        func money(_ value: Decimal) -> String {
            value.formatted(.currency(code: currency.identifier).locale(app.locale))
        }
        let rate = SettingsWords.percent(current.rate, locale: app.locale)
        // As on the document (PDF-03): the taxed amount only when part of the subtotal is taxed.
        let taxLabel =
            totals.taxableBase == totals.subtotal
            ? "\(current.label) (\(rate))"
            : String(localized: "\(current.label) (\(rate)) on \(money(totals.taxableBase.amount))")
        let spokenLines = zip(examples, lines).map { example, line in
            String(
                localized:
                    "\(example.0.title(profile.laborWord).lowercased()) \(Self.taxedWord(line.isTaxable)), \(money(example.1))"
            )
        }
        let spoken = String(
            localized: "Example, \(spokenLines.joined(separator: "; ")); total \(money(totals.total.amount))")
        return VStack(spacing: 8) {
            ForEach(Array(zip(examples, lines).enumerated()), id: \.offset) { _, pair in
                exampleLine(pair.0.0.title(profile.laborWord), taxed: pair.1.isTaxable, money(pair.0.1))
            }
            Divider()
            exampleRow(String(localized: "Subtotal"), money(totals.subtotal.amount))
            exampleRow(taxLabel, money(totals.tax?.amount ?? 0))
            exampleRow(String(localized: "Total"), money(totals.total.amount)).fontWeight(.semibold)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityIdentifier("tax-example")
    }

    private static func taxedWord(_ taxed: Bool) -> String {
        taxed ? String(localized: "taxed") : String(localized: "not taxed")
    }

    /// The category, then whether it is taxed: Paid green when taxed, secondary when not, never red.
    private func exampleLine(_ name: String, taxed: Bool, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            HStack(spacing: 0) {
                Text(verbatim: "\(name) · ").foregroundStyle(Palette.ink)
                Text(verbatim: Self.taxedWord(taxed))
                    .fontWeight(taxed ? .semibold : .regular)
                    .foregroundStyle(taxed ? Palette.paid : Palette.secondary)
            }
            Spacer()
            Text(value).monospacedDigit().foregroundStyle(Palette.ink)
        }
    }

    private func exampleRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).monospacedDigit()
        }
        .foregroundStyle(Palette.ink)
    }
}
