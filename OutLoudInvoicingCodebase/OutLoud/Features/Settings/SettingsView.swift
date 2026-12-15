import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// One screen of Settings, pushed from the document list (screen 35). Each reads the one
/// company profile, so a route needs to carry nothing but which screen it is.
struct SettingsDestination: View {
    @Query private var profiles: [CompanyProfile]
    let route: SettingsRoute

    var body: some View {
        if let profile = profiles.first { destination(route, profile) } else { Palette.background.ignoresSafeArea() }
    }

    @ViewBuilder private func destination(_ route: SettingsRoute, _ profile: CompanyProfile) -> some View {
        switch route {
        case .root: SettingsView(profile: profile)
        case .profile: CompanyProfileView(profile: profile)
        case .template: TemplatePickerView(profile: profile)
        case .templatePreview(let id): TemplatePreviewView(templateID: id, profile: profile)
        case .estimateOrQuote: EstimateOrQuoteView(profile: profile)
        case .laborOrTime: LaborOrTimeView(profile: profile)
        case .invoicesDue: InvoicesDueView(profile: profile)
        case .estimatesValidFor: EstimatesValidForView(profile: profile)
        case .customDays(let kind): CustomDaysView(kind: kind, profile: profile)
        case .currency: CurrencyView(profile: profile)
        case .paperSize: PaperSizeView(profile: profile)
        case .recentlyDeleted: RecentlyDeletedView()
        case .numbering: NumberingView(profile: profile)
        case .tax: SalesTaxView(profile: profile)
        case .acknowledgements: AcknowledgementsView()
        }
    }
}

/// The company profile on its own, over the editor or the preview (EDIT-06, SEND-10): Done
/// returns to the document, which a push from the list could not do.
struct CompanyProfileSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [CompanyProfile]

    var body: some View {
        NavigationStack {
            Group {
                if let profile = profiles.first { CompanyProfileView(profile: profile) }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

/// Settings (Requirements section 14, screen 35). The iCloud and Export rows arrive with
/// sync (M9) and the Describe the job group with voice (M7).
struct SettingsView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.openURL) private var openURL
    @Query(DocumentQueries.deleted()) private var deleted: [Document]
    let profile: CompanyProfile

    var body: some View {
        list(profile)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
    }

    private func list(_ profile: CompanyProfile) -> some View {
        let term = profile.documentTerm
        let tax = profile.taxSettings
        let heads = DocumentQueries.recentlyDeletedHeads(deleted)
        return Form {
            Section("Company") {
                NavigationLink(value: SettingsRoute.profile) {
                    HStack(spacing: 12) {
                        Image(systemName: "doc.text")
                            .foregroundStyle(Palette.accent)
                            .frame(width: 32, height: 32)
                            .background(Palette.tint, in: .rect(cornerRadius: 7))
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(profile.name.isEmpty ? String(localized: "Company Profile") : profile.name)
                                .foregroundStyle(Palette.ink)
                            Text("Logo, address, ID numbers, payment")
                                .font(.footnote)
                                .foregroundStyle(Palette.secondary)
                        }
                    }
                }
                .accessibilityIdentifier("settings-profile")
                row("Template", SettingsWords.templateName(profile.templateID), .template, id: "settings-template")
            }
            Section {
                row("Estimate or Quote", term.choiceTitle, .estimateOrQuote, id: "settings-term")
                row(
                    "Labor or Time", LineCategory.labor.title(profile.laborWord), .laborOrTime,
                    id: "settings-labor-word")
                row("Invoices Due", profile.invoiceTerms.label, .invoicesDue, id: "settings-invoices-due")
                row(
                    LocalizedStringKey(term.validForTitle), profile.estimateValidity.label, .estimatesValidFor,
                    id: "settings-valid-for")
                row(
                    "Currency", SettingsWords.currencyName(profile.currency.identifier, locale: app.locale), .currency,
                    id: "settings-currency")
                row("Paper Size", profile.paperSize.shortLabel, .paperSize, id: "settings-paper")
                Toggle(
                    "Remind If No Customer",
                    isOn: Binding(
                        get: { profile.remindMissingCustomer },
                        set: { value in Task { await app.update(.remindMissingCustomer(value)) } })
                )
                .tint(Palette.accent)
                .accessibilityIdentifier("settings-remind")
            } header: {
                Text("Documents")
            } footer: {
                Text("Mentions it when you finalize a document without a customer name.")
            }
            Section("Data") {
                row(
                    "Recently Deleted", heads.isEmpty ? "" : heads.count.formatted(.number.locale(app.locale)),
                    .recentlyDeleted, id: "recently-deleted")
            }
            Section("Numbering") {
                row(
                    LocalizedStringKey(term.nextLabel), number(profile, .estimate), .numbering,
                    id: "settings-next-estimate")
                row("Next Invoice", number(profile, .invoice), .numbering, id: "settings-next-invoice")
            }
            Section("Tax") {
                row(
                    "Sales Tax",
                    tax.isEnabled ? SettingsWords.percent(tax.rate, locale: app.locale) : String(localized: "Off"),
                    .tax, id: "settings-tax")
            }
            Section {
                Button {
                    app.router.sheet = .sample(.invoice, canStart: false)
                } label: {
                    LabeledContent("View Sample Document") { chevron }.foregroundStyle(Palette.ink)
                }
                .accessibilityIdentifier("settings-sample")
                Button {
                    if let url = SupportPage.url { openURL(url) }
                } label: {
                    LabeledContent("Help and Support") { chevron }.foregroundStyle(Palette.ink)
                }
                .accessibilityIdentifier("settings-help")
                Button {
                    Task { await app.shareDiagnostics() }
                } label: {
                    LabeledContent("Share Diagnostics") { chevron }.foregroundStyle(Palette.ink)
                }
                .accessibilityIdentifier("settings-diagnostics")
                Button {
                    if let url = SupportPage.privacyPolicy { openURL(url) }
                } label: {
                    LabeledContent("Privacy") { chevron }.foregroundStyle(Palette.ink)
                }
                .accessibilityIdentifier("settings-privacy")
                row("Acknowledgements", "", .acknowledgements, id: "settings-acknowledgements")
                LabeledContent("Version", value: app.versionLabel)
                    .accessibilityIdentifier("settings-version")
            } header: {
                Text("About")
            } footer: {
                // The app has no lock of its own (PRIV-05).
                Text(
                    "To keep others out of Out Loud Invoicing, touch and hold its icon on the Home Screen and choose Require Face ID."
                )
                .accessibilityIdentifier("settings-lock-note")
            }
        }
        .settingsForm()
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.tertiary)
            .accessibilityHidden(true)
    }

    private func number(_ profile: CompanyProfile, _ kind: DocumentKind) -> String {
        DocumentNumber(prefix: profile.prefix(for: kind), value: profile.nextNumber(for: kind)).display
    }

    private func row(_ title: LocalizedStringKey, _ value: String, _ route: SettingsRoute, id: String) -> some View {
        NavigationLink(value: route) {
            LabeledContent(title) {
                Text(value).monospacedDigit()
            }
        }
        .accessibilityIdentifier(id)
    }
}

extension View {
    /// The grouped list every Settings screen uses, on the app's background.
    func settingsForm() -> some View {
        scrollContentBackground(.hidden)
            .background(Palette.background)
    }

    func settingsScreen(_ title: String) -> some View {
        settingsForm()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
    }
}

/// One row of a choice list: the value, an optional detail line, and a checkmark on the current one.
struct ChoiceRow: View {
    let title: String
    var detail: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).foregroundStyle(Palette.ink)
                    if let detail {
                        Text(detail)
                            .font(.footnote)
                            .monospacedDigit()
                            .foregroundStyle(Palette.secondary)
                    }
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .fontWeight(.semibold)
                        .foregroundStyle(Palette.accent)
                        .accessibilityHidden(true)
                }
            }
            .contentShape(.rect)
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("choice-\(title)")
    }
}
