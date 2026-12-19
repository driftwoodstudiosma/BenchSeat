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
        case .companyPreview: CompanyPreviewView(profile: profile)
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
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [CompanyProfile]

    var body: some View {
        @Bindable var router = app.router
        NavigationStack(path: $router.companySheetPath) {
            Group {
                if let profile = profiles.first { CompanyProfileView(profile: profile) }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .navigationDestination(for: SettingsRoute.self) { SettingsDestination(route: $0) }
        }
    }
}

/// Settings (Requirements section 14, screen 35). The iCloud and Export rows arrive with
/// sync (M9) and the Describe the job group with voice (M7).
struct SettingsView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.openURL) private var openURL
    @Query(DocumentQueries.deleted()) private var deleted: [Document]
    @State private var nextNumbers: [DocumentKind: DocumentNumber] = [:]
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
            Section {
                NavigationLink(value: SettingsRoute.profile) { IdentityRow(profile: profile) }
                    .accessibilityIdentifier("settings-profile")
            }
            Section {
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
                Text("Asks when you finalize a document without a customer.")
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
                // Help after Privacy and Acknowledgements, so answers are looked for before support is
                // written to; Share Diagnostics beside it, since support asks for it (SET-04).
                Button {
                    if let url = SupportPage.privacyPolicy { openURL(url) }
                } label: {
                    LabeledContent("Privacy") { chevron }.foregroundStyle(Palette.ink)
                }
                .accessibilityIdentifier("settings-privacy")
                row("Acknowledgements", "", .acknowledgements, id: "settings-acknowledgements")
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
                LabeledContent("Version", value: app.versionLabel)
                    .accessibilityIdentifier("settings-version")
                #if TESTER_TOOLS
                    // Only on This Device is the one storage mode until M9; with iCloud on, erasing
                    // here would erase every device, so the row is not offered then.
                    ResetTestDataRow()
                #endif
            } header: {
                Text("About")
            }
        }
        .settingsForm()
        .task(id: NextNumbers.stamp(profile, app)) { nextNumbers = await app.nextNumbers() }
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.tertiary)
            .accessibilityHidden(true)
    }

    private func number(_ profile: CompanyProfile, _ kind: DocumentKind) -> String {
        nextNumbers[kind]?.display ?? ""
    }

    private func row(_ title: LocalizedStringKey, _ value: String, _ route: SettingsRoute, id: String) -> some View {
        NavigationLink(value: route) {
            LabeledContent(title) {
                // A long number keeps both ends: the prefix and the last digits.
                Text(value).monospacedDigit().lineLimit(1).truncationMode(.middle)
            }
        }
        .accessibilityIdentifier(id)
    }
}

/// Whose app this is, first in Settings (SET-05): the logo and the business name, as the iPhone's
/// own Settings opens with the person.
private struct IdentityRow: View {
    let profile: CompanyProfile

    var body: some View {
        let logo = profile.logoData.flatMap(UIImage.init(data:))
        HStack(spacing: 14) {
            if let logo {
                Image(uiImage: logo)
                    .resizable()
                    .scaledToFit()
                    .padding(5)
                    .frame(width: 56, height: 56)
                    // Paper in dark mode too: a transparent logo is drawn for white (PLAT-05).
                    .background(Palette.paper, in: .rect(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Palette.separator, lineWidth: 1))
                    .accessibilityLabel("Your logo")
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title(hasLogo: logo != nil))
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(profile.name.isEmpty && logo == nil ? Palette.accent : Palette.ink)
                Text("Logo, address, ID numbers, payment")
                    .font(.footnote)
                    .foregroundStyle(Palette.secondary)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private func title(hasLogo: Bool) -> String {
        if !profile.name.isEmpty { return profile.name }
        return hasLogo ? String(localized: "Company Profile") : String(localized: "Add Your Business Name")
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

#if TESTER_TOOLS
    /// Reset Test Data, for testers only: erases every document so numbering starts again at
    /// 0001. It asks first, with the count and the device. Never in the App Store build.
    private struct ResetTestDataRow: View {
        @Environment(AppModel.self) private var app
        @State private var count: Int?

        var body: some View {
            Button("Reset Test Data", role: .destructive) {
                Task { count = await app.documentCount() }
            }
            .accessibilityIdentifier("settings-reset-test-data")
            .confirmationDialog(
                title, isPresented: Binding(get: { count != nil }, set: { if !$0 { count = nil } }),
                titleVisibility: .visible
            ) {
                Button("Erase Documents", role: .destructive) { Task { await app.resetTestData() } }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Numbering starts again at 0001. Your business details and settings stay.")
            }
        }

        private var title: String {
            count == 1
                ? String(localized: "Erase 1 document on this \(DeviceWords.name)?")
                : String(localized: "Erase all \(count ?? 0) documents on this \(DeviceWords.name)?")
        }
    }
#endif
