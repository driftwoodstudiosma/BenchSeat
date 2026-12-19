import OutLoudDomain
import OutLoudPersistence
import OutLoudServices
import SwiftUI

/// The rows of the page, top to bottom (EDIT-01). They are list rows so reordering, swiping
/// and keyboard avoidance are the system's, and a document with 200 lines scrolls lazily (PERF-08).
struct EditorPage: View {
    @Environment(AppModel.self) private var app
    @Environment(\.undoManager) private var undoManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Bindable var model: EditorModel
    let profile: CompanyProfile?
    let term: DocumentTerm
    let laborWord: LaborWord
    let margin: CGFloat
    /// The editor's height as it is now, keyboard taken off: how much room suggestions have.
    let visibleHeight: CGFloat
    @Binding var jobDetailsOpen: Bool
    @Binding var showsCalendar: Bool
    @Binding var showsContacts: Bool
    var focus: FocusState<PageField?>.Binding
    @Binding var phoneIsEditing: Bool
    @State private var documentBlockSize: CGSize = .zero
    /// An empty Address opens on the numbers keyboard, because an address starts with a street number.
    @State private var addressOpensOnNumbers = false
    /// The Address label with its box, and one two-line bubble, at the user's text size.
    @ScaledMetric(relativeTo: .body) private var addressFieldHeight: CGFloat = 76
    @ScaledMetric(relativeTo: .body) private var addressBubbleHeight: CGFloat = 52

    private static let padding: CGFloat = 18

    private enum Edge { case top, middle, bottom }

    var body: some View {
        let lines = model.lines
        let problems = model.problems
        let totals = model.totals
        Group {
            row(.top, endsEditing: true) { header.padding(.top, Self.padding) }
            row { customer }.id(PageField.customer)
            if jobDetailsOpen {
                // One box, so the optional fields read as one group (EDIT-04).
                row {
                    VStack(alignment: .leading, spacing: 0) {
                        jobDetailsToggle.padding(.bottom, 4)
                        field("Job Name", text: $model.content.jobName, .jobName).textInputAutocapitalization(
                            .sentences)
                        address
                        phone
                        email
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 4)
                    .background(Palette.background, in: .rect(cornerRadius: 12))
                    .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(Palette.paperRule, lineWidth: 0.5) }
                    .padding(.vertical, 6)
                }
                .id(PageField.address)
            } else {
                row { jobDetailsToggle }
            }
            row(endsEditing: true) { endDate }
            row(endsEditing: true) { tableHeader }
            if lines.isEmpty {
                row(endsEditing: true) { emptyLines }
            } else {
                ForEach(Array(lines.enumerated()), id: \.element.id) { index, line in
                    lineRow(line, number: index + 1, issues: problems[line.id])
                }
                .onMove { model.moveLines(from: $0, to: $1) }
            }
            row(closesLine: false) { addLine }
            row(endsEditing: true) { totalRows(totals) }
            if let note = model.currencyNote(settings: profile?.currency) {
                row(endsEditing: true) { quietNote(note, id: "currency-note") }
            }
            if let offer = model.currentTaxOffer {
                row(endsEditing: true) {
                    taxOffer(offer.note, offer.action, id: "use-current-tax") { await model.useCurrentTax() }
                }
            }
            if let offer = model.sourceTaxOffer {
                let words = model.sourceTaxWords(offer)
                row(endsEditing: true) {
                    taxOffer(words.note, words.action, id: "use-source-tax") { await model.useSourceTax() }
                }
            }
            row(.bottom) { notes.padding(.bottom, Self.padding) }
        }
        .listRowSeparator(.hidden)
        .listRowInsets(
            EdgeInsets(top: 0, leading: margin + Self.padding, bottom: 0, trailing: margin + Self.padding)
        )
        // Paper looks the same in light and dark mode (PLAT-05).
        .environment(\.colorScheme, .light)
    }

    // MARK: Paper

    /// `closesLine`: a tap on this part of the page closes the line sheet and keeps the line
    /// (LINE-08). Simultaneous, so the field or button tapped still gets the tap. Off for Add
    /// Line Item, which opens the sheet itself. `endsEditing`: a tap on this part of the page puts
    /// the keyboard away (EDIT-02); never on a row with a field, which the tap would leave at once.
    private func row(
        _ edge: Edge = .middle, closesLine: Bool = true, endsEditing: Bool = false,
        @ViewBuilder content: () -> some View
    ) -> some View {
        let closes = closesLine && model.openLineID != nil
        let ends = endsEditing && (focus.wrappedValue != nil || phoneIsEditing)
        return content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
            .simultaneousGesture(
                TapGesture().onEnded {
                    if closes { model.closeLine() }
                    if ends {
                        focus.wrappedValue = nil
                        Keyboard.dismiss()
                    }
                },
                isEnabled: closes || ends
            )
            .listRowBackground(paper(edge))
            .padding(.top, edge == .top ? 8 : 0)
            .padding(.bottom, edge == .bottom ? 12 : 0)
    }

    /// One strip of the page. The shadow shows at the sides, and above the first strip and below
    /// the last, so the strips read as one sheet of paper.
    private func paper(_ edge: Edge) -> some View {
        Palette.paper
            .shadow(color: Palette.paperInk.opacity(0.16), radius: 4, y: 1)
            .padding(.horizontal, margin)
            .padding(.top, edge == .top ? 8 : 0)
            .padding(.bottom, edge == .bottom ? 12 : 0)
            // Keeps the shadow off the strips above and below.
            .mask { Rectangle().padding(.horizontal, margin - 10) }
            .environment(\.colorScheme, .light)
    }

    private var hairline: some View {
        Rectangle().fill(Palette.paperRule).frame(height: 1)
    }

    // MARK: Header (EDIT-06, DATE-01)

    /// The logo, or the name when there is none, shares the first row with the document block;
    /// the name and contact lines then run the full width of the page, so they wrap far less.
    /// The whole block opens the company profile; the document block is read on its own.
    private var header: some View {
        companyBlock
            .overlay(alignment: .topTrailing) {
                documentBlock
                    .fixedSize()
                    .onGeometryChange(for: CGSize.self, of: \.size) { documentBlockSize = $0 }
                    // A tap here opens the profile with the rest of the header.
                    .allowsHitTesting(false)
            }
            .padding(.bottom, 14)
    }

    private var documentBlock: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(model.kind.title(term))
                .font(PaperFont.bold(15, relativeTo: .subheadline))
                .foregroundStyle(Palette.paperInk)
            Text(verbatim: "\(model.number?.display ?? String(localized: "Draft")) · \(model.longDate(app.today))")
                .font(PaperFont.regular(10.5, relativeTo: .caption))
                .foregroundStyle(Palette.paperSecondary)
            if let source = model.sourceEstimate {
                Text("Re: \(source)")
                    .font(PaperFont.regular(10.5, relativeTo: .caption))
                    .foregroundStyle(Palette.paperSecondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// The company as the profile has it. It is not edited here: a tap opens the profile (EDIT-06).
    private var companyBlock: some View {
        let name = profile?.name.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let logo = profile?.logoData.flatMap(UIImage.init(data:))
        return Button {
            app.router.sheet = .companyProfile
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .top, spacing: 12) {
                    Group {
                        if let logo {
                            Image(uiImage: logo)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 36)
                                .accessibilityHidden(true)
                        } else if !name.isEmpty {
                            companyName(name)
                        } else if !senderIdentified {
                            // Only when nothing on the page says who sent it, as Finalize asks (SEND-10).
                            Text("Add Your Business Name")
                                .font(PaperFont.bold(15, relativeTo: .subheadline))
                                .foregroundStyle(Palette.accent)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    // Room for the document block, which sits over this corner.
                    Color.clear.frame(width: documentBlockSize.width, height: documentBlockSize.height)
                }
                if logo != nil, !name.isEmpty {
                    companyName(name).padding(.top, 2)
                }
                if !companyLine.isEmpty {
                    Text(companyLine)
                        .font(PaperFont.regular(10.5, relativeTo: .caption))
                        .foregroundStyle(Palette.paperSecondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens your company profile")
        .accessibilityIdentifier("company-header")
    }

    private func companyName(_ name: String) -> some View {
        Text(name)
            .font(PaperFont.bold(15, relativeTo: .subheadline))
            .foregroundStyle(Palette.paperInk)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// The same items, in the same order, as the PDF's company block (TD-08, PDF-03).
    private var senderIdentified: Bool {
        guard let profile else { return false }
        return SenderIdentity.isIdentified(
            name: profile.name, hasLogo: profile.logoData != nil, address: profile.address, phone: profile.phone,
            email: profile.email)
    }

    private var companyLine: String {
        guard let profile else { return "" }
        return CompanyHeader.items(
            address: profile.address, phone: profile.phone, email: profile.email, website: profile.website,
            ids: [(profile.idLabel1, profile.idNumber1), (profile.idLabel2, profile.idNumber2)]
        )
        // The bar stays with the item before it, so a line never starts with one and a long email
        // or website moves down whole (EDIT-06).
        .map { $0.joined(separator: "\u{00A0}| ") }.joined(separator: "\n")
    }

    // MARK: Customer (EDIT-03)

    private var customer: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(model.kind == .invoice ? "Billed to" : "Prepared for")
                .font(PaperFont.bold(12, relativeTo: .caption))
                .foregroundStyle(Palette.paperInk)
            HStack(spacing: 4) {
                // 16 pt: a step above the lines (15 pt), as the PDF prints it at line size (EDIT-03).
                TextField(
                    "Customer name", text: $model.content.customerName,
                    prompt: Text("Customer name").foregroundStyle(Palette.paperSecondary.opacity(0.55))
                )
                .font(PaperFont.bold(16, relativeTo: .headline))
                .foregroundStyle(Palette.paperInk)
                .textContentType(.name)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .focused(focus, equals: .customer)
                .frame(minHeight: 44)
                .accessibilityIdentifier("customer-name")
                if focus.wrappedValue == .customer {
                    Button {
                        showsContacts = true
                    } label: {
                        Image(systemName: "person.crop.circle")
                            .font(.title3)
                            .foregroundStyle(Palette.accent)
                            .frame(width: 44, height: 44)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Choose from Contacts")
                    .accessibilityIdentifier("choose-contact")
                }
            }
            if focus.wrappedValue == .customer {
                Rectangle().fill(Palette.accent).frame(height: 2)
                if !model.customerSuggestions.isEmpty { customerSuggestions.padding(.top, 8) }
            }
        }
        .padding(.bottom, 6)
    }

    /// Past customers only, up to three, one line each, while the name is being typed (EDIT-03).
    /// Each on its own pale blue bubble, like the addresses from the user's documents (EDIT-05).
    private var customerSuggestions: some View {
        VStack(spacing: 6) {
            ForEach(model.customerSuggestions.prefix(3), id: \.self) { suggestion in
                Button {
                    model.fillCustomer(name: suggestion.name, phone: suggestion.phone, email: suggestion.email)
                    focus.wrappedValue = nil
                } label: {
                    let detail = [suggestion.jobName, suggestion.number ?? ""].filter { !$0.isEmpty }
                    let name = Text(suggestion.name).fontWeight(.semibold).foregroundStyle(Palette.paperInk)
                    let rest = Text(detail.isEmpty ? "" : "  " + detail.joined(separator: " · "))
                        .foregroundStyle(Palette.paperSecondary)
                    Text("\(name)\(rest)")
                        .font(.subheadline)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .padding(.horizontal, 14)
                        .modifier(SuggestionBubble(isOwn: true, surface: .paper))
                }
                .accessibilityIdentifier("customer-suggestion")
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: Job details (EDIT-04, EDIT-05)

    /// The whole row is one button (EDIT-04). Closed, it shows what is filled in, in page ink;
    /// empty, only Add Job Details; open, the box's header with Hide.
    private var jobDetailsToggle: some View {
        let summary = jobDetailsLines
        return Button {
            jobDetailsOpen.toggle()
            if !jobDetailsOpen { focus.wrappedValue = nil }
        } label: {
            HStack(alignment: .center, spacing: 10) {
                if jobDetailsOpen {
                    Text("Job details · optional")
                        .font(PaperFont.bold(13, relativeTo: .footnote))
                        .foregroundStyle(Palette.paperSecondary)
                    Spacer(minLength: 8)
                    capsule(String(localized: "Hide"), symbol: "chevron.up")
                } else if summary.isEmpty {
                    capsule(String(localized: "Add Job Details"), symbol: "chevron.down")
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(summary, id: \.self) { line in
                            Text(line)
                                .font(PaperFont.regular(14, relativeTo: .subheadline))
                                .foregroundStyle(Palette.paperInk)
                                .lineLimit(1)
                        }
                    }
                    Spacer(minLength: 8)
                    capsule(String(localized: "Job Details"), symbol: "chevron.down")
                }
            }
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Job Details"))
        .accessibilityValue(Text(jobDetailsOpen ? "Expanded" : "Collapsed"))
        .accessibilityHint(Text(summary.joined(separator: ", ")))
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("job-details")
    }

    private func capsule(_ title: String, symbol: String) -> some View {
        HStack(spacing: 4) {
            Text(title)
            Image(systemName: symbol).font(.caption.weight(.bold))
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(Palette.accent)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Palette.tint, in: .capsule)
        .fixedSize()
    }

    /// Job name on the first line, then the address, or the phone and email when there is none.
    private var jobDetailsLines: [String] {
        let trimmed = { (text: String) in text.trimmingCharacters(in: .whitespacesAndNewlines) }
        let contact = [model.content.customerPhone, model.content.customerEmail].map(trimmed).filter { !$0.isEmpty }
        let address = trimmed(model.content.address).replacingOccurrences(of: "\n", with: ", ")
        let second = address.isEmpty ? contact.joined(separator: " · ") : address
        return [trimmed(model.content.jobName), second].filter { !$0.isEmpty }
    }

    private var address: some View {
        VStack(alignment: .leading, spacing: 6) {
            field("Address", text: $model.content.address, .address)
                .textContentType(.fullStreetAddress)
                .keyboardType(addressOpensOnNumbers ? .numbersAndPunctuation : .default)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
            if focus.wrappedValue == .address, !model.addressSuggestions.isEmpty { addressSuggestions }
        }
        // Decided while the field is not being typed in: changing the keyboard under the cursor
        // would swap it mid-word (EDIT-05, as on Company, PROF-02).
        .onAppear { addressOpensOnNumbers = addressIsEmpty }
        .onChange(of: focus.wrappedValue == .address) { _, focused in
            if !focused { addressOpensOnNumbers = addressIsEmpty }
        }
    }

    private var addressIsEmpty: Bool {
        model.content.address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Four bubbles, or three where four would not all stay above the keyboard: worked out from
    /// the room the editor has left, never from the device (EDIT-05, ADAPT-05).
    private var shownAddressSuggestions: [AddressSuggestion] {
        let all = model.addressSuggestions
        let fourNeed = addressFieldHeight + 4 * (addressBubbleHeight + 6)
        return all.count > 3 && visibleHeight < fourNeed ? Array(all.prefix(3)) : all
    }

    private var phone: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Customer Phone").font(.footnote).foregroundStyle(Palette.paperSecondary).accessibilityHidden(true)
            PhoneField(
                text: $model.content.customerPhone, isEditing: $phoneIsEditing, prompt: "(515) 555-0100",
                label: String(localized: "Customer Phone"), format: model.formattedPhone
            )
            .modifier(FieldBox(isFocused: phoneIsEditing))
        }
        .padding(.bottom, 12)
    }

    private var email: some View {
        VStack(alignment: .leading, spacing: 6) {
            field("Customer Email", prompt: "name@example.com", text: $model.content.customerEmail, .email)
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                // On the field: a keyboard bar from the screen's own toolbar never shows for the page's
                // rows. The one bar over the page's keyboard, until an @ is typed (EDIT-02, EDIT-16).
                .toolbar {
                    ToolbarItem(placement: .keyboard) {
                        if focus.wrappedValue == .email, EmailDomains.showsChoices(for: model.content.customerEmail) {
                            EmailDomainBar(domains: model.emailDomains) { model.chooseEmailDomain($0) }
                        }
                    }
                }
            if !EmailCheck.looksValid(model.content.customerEmail) {
                Text("Check this email").font(.footnote.weight(.semibold)).foregroundStyle(Palette.due)
            }
        }
        .padding(.bottom, 12)
    }

    private func field(
        _ label: String, prompt: String = "", text: Binding<String>, _ field: PageField
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.footnote)
                .foregroundStyle(Palette.paperSecondary)
                .accessibilityHidden(true)
            TextField(label, text: text, prompt: Text(prompt))
                .foregroundStyle(Palette.paperInk)
                .focused(focus, equals: field)
                .submitLabel(.done)
                .modifier(FieldBox(isFocused: focus.wrappedValue == field, focusOnTap: { focus.wrappedValue = field }))
                .accessibilityIdentifier("field-\(field)")
        }
        .padding(.bottom, 12)
    }

    private var addressSuggestions: some View {
        AddressSuggestionList(
            isRecent: model.addressSuggestionsAreRecent, suggestions: shownAddressSuggestions, surface: .paper
        ) { suggestion in
            model.chooseAddress(suggestion.address)
            focus.wrappedValue = nil
        }
        // The same gap as under a field, so the next label doesn't read as one of the bubbles.
        .padding(.bottom, 12)
    }

    // MARK: End date (DATE-02, DATE-04)

    private var endDate: some View {
        VStack(spacing: 0) {
            hairline
            HStack {
                Text(model.endDateLabel).foregroundStyle(Palette.paperSecondary)
                Spacer()
                Button(model.endDateText) {
                    focus.wrappedValue = nil
                    showsCalendar = true
                }
                .buttonStyle(.plain)
                .foregroundStyle(Palette.accent)
                .accessibilityIdentifier("end-date")
                .accessibilityHint("Opens a calendar")
                .popover(isPresented: $showsCalendar) {
                    EndDatePicker(model: model, isPresented: $showsCalendar)
                        .presentationCompactAdaptation(.popover)
                }
            }
            .font(PaperFont.regular(14, relativeTo: .subheadline))
            .frame(minHeight: 44)
            hairline
        }
        .padding(.top, 4)
    }

    // MARK: Lines (EDIT-07 to EDIT-10, VAL-02)

    private var tableHeader: some View {
        VStack(spacing: 6) {
            HStack {
                Text("Description")
                Spacer()
                Text("Amount")
            }
            .font(PaperFont.bold(11, relativeTo: .caption))
            .foregroundStyle(Palette.paperInk)
            Rectangle().fill(Palette.paperInk).frame(height: 1)
        }
        .padding(.top, 18)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Lines")
        .accessibilityAddTraits(.isHeader)
        .accessibilityIdentifier("table-header")
    }

    private var emptyLines: some View {
        VStack(spacing: 4) {
            Text("No line items yet").font(PaperFont.bold(15, relativeTo: .subheadline)).foregroundStyle(
                Palette.paperInk)
            Text(emptyHint).font(PaperFont.regular(13, relativeTo: .footnote)).foregroundStyle(Palette.paperSecondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, 22)
        .padding(.bottom, 8)
    }

    private var emptyHint: String {
        #if VOICE
            String(localized: "Add them one at a time, or describe the job.")
        #else
            String(localized: "Add them one at a time.")
        #endif
    }

    private func lineRow(_ line: DraftLine, number: Int, issues: [ValidationIssue]?) -> some View {
        let values = line.values
        // No price, or no quantity where one is needed: a blank, counted as 0 (PDF-04).
        let amount = values.hasAmount ? model.money(values.amount(in: model.currency).amount) : ""
        let detail = model.detailLine(values, laborWord: laborWord)
        // Red only for what blocks Preview (VAL-02); anything unfinished gets the ochre note (VAL-04).
        let reason = issues?.first?.message(for: values.unit)
        // Not on a new row while it is still being filled in: it would open with a warning.
        let beingAdded = model.openLineIsNew && model.openLineID == line.id
        let unfinished = reason == nil && !beingAdded ? model.unfinishedNote(values) : nil
        let isOpen = model.openLineID == line.id
        // The open line's blue stays on a line just added until the sheet lets go of it (EDIT-10).
        let tinted = isOpen || (model.isNew(line.id) && !model.isFading(line.id))
        return Button {
            focus.wrappedValue = nil
            model.openLine(line.id)
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "line.3.horizontal")
                    .font(.footnote)
                    .foregroundStyle(Palette.paperRule)
                    .padding(.top, 3)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(values.description.isEmpty ? String(localized: "No description") : values.description)
                        .font(PaperFont.bold(15, relativeTo: .subheadline))
                        .foregroundStyle(values.description.isEmpty ? Palette.paperSecondary : Palette.paperInk)
                        .multilineTextAlignment(.leading)
                    Text(detail)
                        .font(PaperFont.regular(13, relativeTo: .footnote))
                        .foregroundStyle(Palette.paperSecondary)
                    if let reason {
                        Text(reason)
                            .font(PaperFont.bold(12.5, relativeTo: .footnote))
                            .foregroundStyle(Palette.danger)
                    } else if let unfinished {
                        Text(unfinished)
                            .font(PaperFont.bold(12.5, relativeTo: .footnote))
                            .foregroundStyle(Palette.due)
                    }
                }
                Spacer(minLength: 8)
                Text(amount)
                    .font(PaperFont.bold(15, relativeTo: .subheadline))
                    .monospacedDigit()
                    .foregroundStyle(Palette.paperInk)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            // A rounded row with a hairline, so the line reads as something to pick up (EDIT-07);
            // ochre outline and fill while it has an ochre note (VAL-04). Drawn inside the row, not
            // as the row's background, which List does not animate: the tint fades over the row's
            // own fill (EDIT-10). The open line uses the same blue, outlined. A line that closes
            // unfinished shows its ochre at once: no blue first, and nothing fades (VAL-04).
            .background {
                lineShape(
                    tinted: tinted && reason == nil, fades: reason == nil && unfinished == nil,
                    look: LineRowLook(problem: reason != nil, open: isOpen, noted: unfinished != nil))
            }
            .contentShape(.rect(cornerRadius: Self.lineCorner))
            .padding(.vertical, 3)
        }
        .buttonStyle(.plain)
        .listRowBackground(paper(.middle))
        // A note never changes how a row behaves: it always drags and swipes (EDIT-08).
        .swipeActions(edge: .trailing) {
            Button("Delete", role: .destructive) { model.deleteLine(line.id, undoManager: undoManager) }
        }
        .id(line.id)
        .onScrollVisibilityChange(threshold: 0.5) { model.lineVisibilityChanged(line.id, visible: $0) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            [values.description, detail, amount, reason ?? unfinished ?? ""].filter { !$0.isEmpty }.joined(
                separator: ", ")
        )
        .accessibilityValue(model.isNew(line.id) ? Text("Just added") : Text(""))
        .accessibilityHint("Opens the line to change it")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("line-\(number)")
    }

    private static let lineCorner: CGFloat = 12

    private func lineShape(tinted: Bool, fades: Bool, look: LineRowLook) -> some View {
        let shape = RoundedRectangle(cornerRadius: Self.lineCorner)
        let fill =
            switch look.fill {
            case .paper: Palette.paper
            case .noted: Palette.dueFill
            case .problem: Palette.overdueFill
            }
        return shape.fill(fill)
            .overlay {
                shape.fill(Palette.tint)
                    .opacity(tinted ? 1 : 0)
                    .animation(reduceMotion || !fades ? nil : .easeOut(duration: NewLineTint.fade), value: tinted)
            }
            .overlay {
                switch look.edge {
                case .problem: shape.strokeBorder(Palette.danger, lineWidth: 1.5)
                case .open: shape.strokeBorder(Palette.accent, lineWidth: 1.5)
                case .noted: shape.strokeBorder(Palette.due, lineWidth: 1.5)
                case .hairline: shape.strokeBorder(Palette.paperRule, lineWidth: 1)
                }
            }
    }

    private var addLine: some View {
        Button {
            focus.wrappedValue = nil
            model.startNewLine()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus").accessibilityHidden(true)
                Text("Add Line Item")
            }
            .font(.headline)
            .foregroundStyle(Palette.accent)
            .frame(maxWidth: .infinity, minHeight: 46)
            .background(Palette.tint, in: .rect(cornerRadius: 12))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .accessibilityIdentifier("add-line")
    }

    // MARK: Totals and notes (EDIT-11, EDIT-12)

    private func totalRows(_ totals: Totals) -> some View {
        VStack(spacing: 0) {
            if let tax = totals.tax {
                amountRow(String(localized: "Subtotal"), model.money(totals.subtotal.amount))
                amountRow(model.taxRowLabel(totals), model.money(tax.amount))
            }
            HStack(alignment: .firstTextBaseline) {
                Text(model.totalLabel(term)).font(PaperFont.bold(15, relativeTo: .subheadline))
                Spacer()
                Text(model.money(totals.total.amount))
                    .font(PaperFont.bold(24, relativeTo: .title2))
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .accessibilityIdentifier("document-total")
            }
            .foregroundStyle(Palette.paperInk)
            .padding(.horizontal, 12)
            .frame(minHeight: 48)
            .background(Palette.stone)
            .accessibilityElement(children: .combine)
            if model.totalIsTooLarge {
                Text("This amount is too large")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.danger)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.top, 4)
            }
        }
    }

    /// Never printed: it is about this draft, not part of the document.
    private func taxOffer(
        _ note: String, _ action: String, id: String, perform: @escaping () async -> Void
    ) -> some View {
        HStack(spacing: 12) {
            Text(note).font(.footnote).foregroundStyle(Palette.secondary).accessibilityIdentifier("\(id)-note")
            Spacer(minLength: 8)
            Button(action) { Task { await perform() } }
                .font(.subheadline.weight(.semibold))
                .buttonStyle(.borderless)
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
                .accessibilityIdentifier(id)
        }
        .padding(.horizontal, 12)
        .background(Palette.background, in: .rect(cornerRadius: 10))
        .padding(.top, 8)
    }

    /// About this draft, never printed.
    private func quietNote(_ text: String, id: String) -> some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(Palette.secondary)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.top, 6)
            .accessibilityIdentifier(id)
    }

    private func amountRow(_ label: String, _ amount: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(amount).monospacedDigit()
        }
        .font(PaperFont.regular(14, relativeTo: .subheadline))
        .foregroundStyle(Palette.paperInk)
        .padding(.horizontal, 12)
        .frame(minHeight: 30)
        .accessibilityElement(children: .combine)
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Notes").font(PaperFont.regular(12, relativeTo: .caption)).foregroundStyle(Palette.paperSecondary)
            TextField("Terms, deposits, instructions", text: $model.content.notes, axis: .vertical)
                .font(PaperFont.regular(14, relativeTo: .subheadline))
                .foregroundStyle(Palette.paperInk)
                .focused(focus, equals: .notes)
                .frame(minHeight: 44, alignment: .top)
                .accessibilityIdentifier("notes")
        }
        .padding(.top, 16)
        // The field only answers taps on its text line; the label and the blank space under it
        // read as part of the field, so a tap anywhere in the block starts typing.
        .contentShape(.rect)
        .onTapGesture { focus.wrappedValue = .notes }
    }
}
