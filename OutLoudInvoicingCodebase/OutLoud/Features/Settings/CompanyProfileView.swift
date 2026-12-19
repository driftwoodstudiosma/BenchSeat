import OutLoudDomain
import OutLoudPersistence
import OutLoudServices
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// The company profile (PROF-02 to PROF-05, screen 36). Typing changes a local copy; the
/// store is written a moment after typing stops and when the screen is left (SET-01).
struct CompanyProfileView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.scenePhase) private var scenePhase
    let profile: CompanyProfile
    @State private var fields = ProfileFields()
    /// The profile as this screen last loaded or saved it; what differs from it is what was typed here.
    @State private var baseline = ProfileFields()
    @State private var loaded = false
    @State private var scheduler = SaveScheduler {}
    @State private var photo: PhotosPickerItem?
    @State private var choosingPhoto = false
    @State private var choosingFile = false
    @State private var cropping: CropSource?
    @State private var importFailed = false
    /// Apple's address suggestions under the Address field. Only Apple's: the addresses on the
    /// user's documents are their customers', not the business's own (PROF-02).
    @State private var addressCompleter = AddressCompleter()
    @State private var chosenAddress: String?
    @FocusState private var addressFocused: Bool
    /// An empty Address opens on the numbers keyboard, because an address starts with a street
    /// number. Decided before the field takes focus: changing the keyboard under the cursor would
    /// swap it mid-word (PROF-02).
    @State private var addressOpensOnNumbers = false
    @FocusState private var emailFocused: Bool
    /// The buttons over the keyboard while Email has no @ (EDIT-16).
    @State private var emailDomains = EmailDomains.defaults
    /// A multi-line field filled from outside keeps its scroll position and can show only the last
    /// line; a new identity draws the chosen address from its first line.
    @State private var addressFieldID = 0

    struct CropSource: Identifiable {
        let id = UUID()
        var image: CGImage
    }

    var body: some View {
        ScrollViewReader { proxy in
            form
                // To the top, so the suggestions under the field stay above the keyboard, as on
                // the page (EDIT-05).
                .onChange(of: addressFocused) { _, focused in
                    guard focused else { return }
                    withAnimation { proxy.scrollTo(Self.addressRow, anchor: .top) }
                }
        }
    }

    private static let addressRow = "address"

    private var form: some View {
        Form {
            Section {
                letterhead
                    .listRowBackground(Color.clear)
                    // Far enough in that the group's round corners don't cut the paper or its shadow.
                    .listRowInsets(EdgeInsets(top: 14, leading: 8, bottom: 0, trailing: 8))
                    .listRowSeparator(.hidden)
            }
            // The one Settings group with labels above the values, like Job Details: names,
            // addresses and emails are long, and a label at the left leaves them little room (PROF-02).
            Section {
                stacked("Business Name") {
                    TextField("Business Name", text: $fields.name, prompt: Text("Or your own name"))
                        .textContentType(.organizationName)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .accessibilityIdentifier("profile-name")
                }
                stacked("Address") {
                    TextField("Address", text: $fields.address, prompt: Text("Optional"), axis: .vertical)
                        .lineLimit(1...4)
                        .textContentType(.fullStreetAddress)
                        .keyboardType(addressOpensOnNumbers ? .numbersAndPunctuation : .default)
                        .textInputAutocapitalization(.words)
                        .focused($addressFocused)
                        .id(addressFieldID)
                        .accessibilityIdentifier("profile-address")
                }
                .id(Self.addressRow)
                if addressFocused, !addressCompleter.suggestions.isEmpty { addressSuggestions }
                stacked("Phone") {
                    PhoneField(
                        text: $fields.phone, isEditing: .constant(false), prompt: String(localized: "Optional"),
                        label: String(localized: "Phone"),
                        format: { PhoneFormatter.format($0, region: app.locale.region?.identifier) },
                        textColor: .label, alignment: .natural, identifier: "profile-phone")
                }
                stacked("Email") {
                    TextField("Email", text: $fields.email, prompt: Text("Optional"))
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($emailFocused)
                        .accessibilityIdentifier("profile-email")
                }
                stacked("Website") {
                    TextField("Website", text: $fields.website, prompt: Text("Optional"))
                        .textContentType(.URL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .accessibilityIdentifier("profile-website")
                }
            } footer: {
                VStack(alignment: .leading, spacing: 6) {
                    // The same quiet check as the customer email (EDIT-04); it never blocks.
                    if !EmailCheck.looksValid(fields.email) {
                        Text("Check this email")
                            .fontWeight(.semibold)
                            .foregroundStyle(Palette.due)
                            .accessibilityIdentifier("profile-email-check")
                    }
                    Text(
                        "Shown at the top of every \(profile.documentTerm.title.lowercased(with: app.locale)) and invoice. Leave any line blank to hide it. Changes apply to drafts and new documents; finished documents keep their original look."
                    )
                }
            }
            Section {
                idRow($fields.idLabel1, $fields.idNumber1, placeholder: String(localized: "Lic."), id: "profile-id-1")
                idRow($fields.idLabel2, $fields.idNumber2, placeholder: String(localized: "Tax ID"), id: "profile-id-2")
            } header: {
                Text("ID Numbers")
            } footer: {
                VStack(alignment: .leading, spacing: 6) {
                    if [fields.idNumber1, fields.idNumber2].contains(where: SocialSecurityNumber.hasItsShape) {
                        Text("This looks like a Social Security number. It prints on every document.")
                            .fontWeight(.semibold)
                            .foregroundStyle(Palette.due)
                            .accessibilityIdentifier("ssn-note")
                    }
                    Text("Printed under your contact details. Tap a label to change it.")
                }
            }
            Section {
                TextField(
                    "Payment Instructions", text: $fields.paymentInstructions,
                    prompt: Text("For example, checks payable to your business"), axis: .vertical
                )
                .lineLimit(3...8)
                .accessibilityIdentifier("profile-payment")
            } header: {
                Text("Payment Instructions")
            } footer: {
                Text(
                    "Printed on every invoice, not on \(profile.documentTerm.pluralTitle.lowercased(with: app.locale))."
                )
            }
        }
        .settingsScreen(String(localized: "Company"))
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItem(placement: .keyboard) {
                if emailFocused, EmailDomains.showsChoices(for: fields.email) {
                    EmailDomainBar(domains: emailDomains) {
                        fields.email = EmailDomains.completing(fields.email, with: $0)
                    }
                }
            }
        }
        .onChange(of: emailFocused) { _, focused in
            guard focused else { return }
            // The business's own domain first, from the email last saved, then its customers'.
            let own = EmailDomains.domain(of: profile.email).map { [$0] } ?? []
            Task { emailDomains = EmailDomains.choices(recent: own + (await app.recentEmailDomains(excluding: nil))) }
        }
        .onAppear {
            guard !loaded else { return }
            loaded = true
            fields = ProfileFields(profile)
            addressOpensOnNumbers = fields.address.isEmpty
            baseline = fields
            scheduler = SaveScheduler { await save() }
        }
        // Another screen (the sheet on iPad) or device changed the profile: show its values in the
        // fields not being edited here, so they are neither stale nor written back.
        .onChange(of: profile.editedAt) { _, _ in
            guard loaded else { return }
            let live = ProfileFields(profile)
            fields = fields.refreshed(from: live, since: baseline)
            baseline = live
        }
        .onChange(of: fields) { _, _ in
            if loaded { scheduler.schedule() }
        }
        .onChange(of: fields.address) { _, address in
            guard addressFocused, address != chosenAddress else { return addressCompleter.clear() }
            chosenAddress = nil
            addressCompleter.update(address)
        }
        .onChange(of: addressFocused) { _, focused in
            if !focused {
                addressCompleter.clear()
                addressOpensOnNumbers = fields.address.isEmpty
            }
        }
        .onChange(of: fields) { _, new in
            // A field stops taking text at its limit, with no message.
            let kept = new.limitedAsTyped
            if kept != new { fields = kept }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { BackgroundSave.run { await scheduler.flush() } }
        }
        .onDisappear { Task { await scheduler.flush() } }
        .photosPicker(isPresented: $choosingPhoto, selection: $photo, matching: .images)
        .onChange(of: photo) { _, item in
            guard let item else { return }
            photo = nil
            Task { await open(try? await item.loadTransferable(type: Data.self)) }
        }
        .fileImporter(isPresented: $choosingFile, allowedContentTypes: [.image, .pdf]) { result in
            guard case .success(let url) = result else { return }
            Task { await open(Self.read(url)) }
        }
        .fullScreenCover(item: $cropping) { source in
            LogoCropView(image: source.image, startsWide: source.image.width > source.image.height * 2)
        }
        .alert("That file can't be used as a logo", isPresented: $importFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            // With no logo yet there is nothing to keep, so the message doesn't claim one (ERR-04).
            Text(
                profile.logoData == nil
                    ? String(localized: "Save your logo as a PNG or JPEG and choose it again.")
                    : String(
                        localized: "Save your logo as a PNG or JPEG and choose it again. Your current logo was kept."))
        }
    }

    private func save() async {
        let live = ProfileFields(profile)
        let merged = live.merging(fields, since: baseline)
        baseline = fields
        // Only spaces or an empty label differ: saving would change nothing but the edit time.
        guard merged.normalized != live else { return }
        await app.update(.fields(merged))
    }

    /// A file from Files is outside the app's container until access is asked for.
    private nonisolated static func read(_ url: URL) -> Data? {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        return try? Data(contentsOf: url)
    }

    private func open(_ data: Data?) async {
        guard let data, let image = await app.loadLogo(data) else {
            importFailed = true
            return
        }
        cropping = CropSource(image: image)
    }

    // MARK: Letterhead and logo (PROF-05, PROF-07)

    private var letterhead: some View {
        VStack(spacing: 4) {
            CompanyLetterhead(profile: profile) {
                Task {
                    // What was just typed is on the page that opens.
                    await scheduler.flush()
                    app.router.openCompanyPreview()
                }
            }
            .equatable()
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    caption
                    Spacer(minLength: 0)
                    logoMenu
                }
                VStack(alignment: .leading, spacing: 0) {
                    caption.fixedSize(horizontal: false, vertical: true)
                    logoMenu
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var caption: some View {
        Text("As it prints. Tap for the full page.")
            .font(.footnote)
            .foregroundStyle(Palette.secondary)
    }

    private var logoMenu: some View {
        let hasLogo = profile.logoData != nil
        return Menu {
            Section(hasLogo ? String(localized: "Choose New Logo") : "") {
                Button("Photos", systemImage: "photo.on.rectangle") { choosingPhoto = true }
                Button("Files", systemImage: "folder") { choosingFile = true }
            }
            if hasLogo {
                Button("Remove Logo", systemImage: "trash", role: .destructive) {
                    Task { await app.removeLogo() }
                }
            }
        } label: {
            Text(hasLogo ? "Change Logo" : "Add Logo")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
        }
        .accessibilityIdentifier("profile-logo-menu")
    }

    // MARK: Rows

    /// Apple's suggestions in the card the page uses too (EDIT-05), on a row of its own with no
    /// group background, so it never reads as more fields. Choosing one fills the whole address.
    private var addressSuggestions: some View {
        AddressSuggestionCard(heading: .suggested, suggestions: addressCompleter.suggestions) { suggestion in
            chosenAddress = suggestion.address
            fields.address = suggestion.address
            addressCompleter.clear()
            addressFocused = false
            addressFieldID += 1
        }
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
        .listRowSeparator(.hidden)
    }

    /// The label above a full-width value, as in Job Details (PROF-02). The field reads the label.
    private func stacked(_ title: LocalizedStringKey, @ViewBuilder field: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.subheadline).foregroundStyle(Palette.secondary).accessibilityHidden(true)
            field().frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 4)
        .frame(minHeight: 52)
    }

    /// A label the user can change (Lic., RFC, VAT) and its number.
    private func idRow(_ label: Binding<String>, _ number: Binding<String>, placeholder: String, id: String)
        -> some View
    {
        HStack {
            TextField("Label", text: label, prompt: Text(placeholder))
                .foregroundStyle(Palette.ink)
                .autocorrectionDisabled()
                .frame(maxWidth: 110, alignment: .leading)
                .accessibilityIdentifier("\(id)-label")
            TextField("Number", text: number, prompt: Text("Optional"))
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                .autocorrectionDisabled()
                .textInputAutocapitalization(.characters)
                .accessibilityLabel(label.wrappedValue.isEmpty ? placeholder : label.wrappedValue)
                .accessibilityIdentifier("\(id)-number")
        }
    }
}
