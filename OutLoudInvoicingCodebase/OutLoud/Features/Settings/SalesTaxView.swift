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
                Section("Example") { example }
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
        for character in text {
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

    /// $280.00 of work and $500.00 of materials, taxed as the switches above say.
    private var example: some View {
        let current = typed()
        let currency = profile.currency
        let lines = [
            LineValues(
                description: "", category: .labor, unit: .flat, quantity: nil, price: 280,
                isTaxable: current.taxableByDefault.contains(.labor)),
            LineValues(
                description: "", category: .materials, unit: .flat, quantity: nil, price: 500,
                isTaxable: current.taxableByDefault.contains(.materials)),
        ]
        let totals = Totals.compute(lines, currency: currency, taxRate: current.rate)
        func money(_ value: Decimal) -> String {
            value.formatted(.currency(code: currency.identifier).locale(app.locale))
        }
        let rate = SettingsWords.percent(current.rate, locale: app.locale)
        let taxLabel =
            totals.taxableBase == totals.subtotal
            ? "\(current.label) (\(rate))"
            : String(localized: "\(current.label) (\(rate)) on \(money(totals.taxableBase.amount))")
        return VStack(spacing: 8) {
            exampleRow(String(localized: "Subtotal"), money(totals.subtotal.amount))
            exampleRow(taxLabel, money(totals.tax?.amount ?? 0))
            Divider()
            exampleRow(String(localized: "Total"), money(totals.total.amount)).fontWeight(.semibold)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("tax-example")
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
