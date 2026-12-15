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
    @Binding var jobDetailsOpen: Bool
    @Binding var showsCalendar: Bool
    @Binding var showsContacts: Bool
    var focus: FocusState<PageField?>.Binding
    @State private var phoneIsEditing = false

    private static let padding: CGFloat = 18

    private enum Edge { case top, middle, bottom }

    var body: some View {
        let lines = model.lines
        let problems = model.problems
        let totals = model.totals
        Group {
            row(.top) { header.padding(.top, Self.padding) }
            row { customer }.id(PageField.customer)
            row { jobDetailsToggle }
            if jobDetailsOpen {
                row {
                    field("Job Name", text: $model.content.jobName, .jobName).textInputAutocapitalization(.sentences)
                }
                row { address }.id(PageField.address)
                row { phone }
                row { email }
            }
            row { endDate }
            row { tableHeader }
            if lines.isEmpty {
                row { emptyLines }
            } else {
                ForEach(Array(lines.enumerated()), id: \.element.id) { index, line in
                    lineRow(line, number: index + 1, issues: problems[line.id])
                }
                .onMove { model.moveLines(from: $0, to: $1) }
            }
            row { addLine }
            row { totalRows(totals) }
            if let offer = model.currentTaxOffer { row { taxOffer(offer.note, offer.action) } }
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

    private func row(_ edge: Edge = .middle, @ViewBuilder content: () -> some View) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .listRowBackground(paper(edge))
            .padding(.top, edge == .top ? 8 : 0)
            .padding(.bottom, edge == .bottom ? 12 : 0)
    }

    /// One strip of the page. The shadow shows at the sides, and above the first strip and below
    /// the last, so the strips read as one sheet of paper.
    private func paper(_ edge: Edge, fill: Color? = nil, outline: Color? = nil) -> some View {
        ZStack {
            Palette.paper
                .shadow(color: Palette.paperInk.opacity(0.16), radius: 4, y: 1)
                .padding(.horizontal, margin)
                .padding(.top, edge == .top ? 8 : 0)
                .padding(.bottom, edge == .bottom ? 12 : 0)
                // Keeps the shadow off the strips above and below.
                .mask { Rectangle().padding(.horizontal, margin - 10) }
            if let fill {
                RoundedRectangle(cornerRadius: 8)
                    .fill(fill)
                    .overlay {
                        if let outline { RoundedRectangle(cornerRadius: 8).strokeBorder(outline, lineWidth: 1) }
                    }
                    .padding(.horizontal, margin + 8)
                    .padding(.vertical, 1)
            }
        }
        .environment(\.colorScheme, .light)
    }

    private var hairline: some View {
        Rectangle().fill(Palette.paperRule).frame(height: 1)
    }

    // MARK: Header (EDIT-06, DATE-01)

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            companyBlock
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Text(model.kind.title(term))
                    .font(PaperFont.bold(15, relativeTo: .subheadline))
                    .foregroundStyle(Palette.paperInk)
                Text(verbatim: "\(model.number?.display ?? String(localized: "Draft")) · \(model.longDate(app.now))")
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
        .padding(.bottom, 14)
    }

    /// The company as the profile has it. It is not edited here: a tap opens the profile (EDIT-06).
    private var companyBlock: some View {
        Button {
            app.router.sheet = .companyProfile
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                let name = profile?.name.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                if let logo = profile?.logoData.flatMap(UIImage.init(data:)) {
                    Image(uiImage: logo)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 36)
                        .padding(.bottom, 4)
                        .accessibilityHidden(true)
                }
                if !name.isEmpty {
                    Text(name).font(PaperFont.bold(15, relativeTo: .subheadline)).foregroundStyle(Palette.paperInk)
                } else if profile?.logoData == nil {
                    Text("Add Your Business Name")
                        .font(PaperFont.bold(15, relativeTo: .subheadline))
                        .foregroundStyle(Palette.accent)
                }
                if !companyLine.isEmpty {
                    Text(companyLine)
                        .font(PaperFont.regular(10.5, relativeTo: .caption))
                        .foregroundStyle(Palette.paperSecondary)
                        .multilineTextAlignment(.leading)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens your company profile")
        .accessibilityIdentifier("company-header")
    }

    private var companyLine: String {
        guard let profile else { return "" }
        let license = profile.idNumber1.isEmpty ? "" : "\(profile.idLabel1) \(profile.idNumber1)"
        return [profile.address, license].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    // MARK: Customer (EDIT-03)

    private var customer: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(model.kind == .invoice ? "Billed to" : "Prepared for")
                .font(PaperFont.bold(12, relativeTo: .caption))
                .foregroundStyle(Palette.paperInk)
            TextField(
                "Customer name", text: $model.content.customerName,
                prompt: Text("Customer name").foregroundStyle(Palette.paperSecondary.opacity(0.55))
            )
            .font(PaperFont.bold(20, relativeTo: .title3))
            .foregroundStyle(Palette.paperInk)
            .textContentType(.name)
            .textInputAutocapitalization(.words)
            .autocorrectionDisabled()
            .submitLabel(.done)
            .focused(focus, equals: .customer)
            .frame(minHeight: 44)
            .accessibilityIdentifier("customer-name")
            if focus.wrappedValue == .customer {
                Rectangle().fill(Palette.accent).frame(height: 2)
                customerSuggestions.padding(.top, 8)
            }
        }
        .padding(.bottom, 6)
    }

    /// Only while the name is being typed, so it takes no space on the page otherwise.
    private var customerSuggestions: some View {
        VStack(spacing: 0) {
            Button {
                showsContacts = true
            } label: {
                Label("Choose from Contacts", systemImage: "person.crop.circle")
                    .font(.headline)
                    .foregroundStyle(Palette.accent)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .padding(.horizontal, 14)
                    .contentShape(.rect)
            }
            ForEach(model.customerSuggestions, id: \.self) { suggestion in
                hairline
                Button {
                    model.fillCustomer(name: suggestion.name, phone: suggestion.phone, email: suggestion.email)
                    focus.wrappedValue = nil
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(suggestion.name).font(.headline).foregroundStyle(Palette.paperInk)
                        let detail = [suggestion.jobName, suggestion.number ?? ""].filter { !$0.isEmpty }
                        if !detail.isEmpty {
                            Text(detail.joined(separator: " · "))
                                .font(.subheadline)
                                .foregroundStyle(Palette.paperSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                    .padding(.horizontal, 14)
                    .contentShape(.rect)
                }
            }
        }
        .buttonStyle(.plain)
        .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(Palette.paperRule, lineWidth: 1) }
    }

    // MARK: Job details (EDIT-04, EDIT-05)

    private var jobDetailsToggle: some View {
        Button {
            jobDetailsOpen.toggle()
            if !jobDetailsOpen { focus.wrappedValue = nil }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: jobDetailsOpen ? "chevron.down" : "chevron.forward")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Palette.accent)
                    .frame(width: 14)
                    .accessibilityHidden(true)
                Text("Job Details").font(PaperFont.bold(14, relativeTo: .subheadline)).foregroundStyle(Palette.accent)
                Text(jobDetailsOpen ? String(localized: "Optional") : collapsedSummary)
                    .font(PaperFont.regular(14, relativeTo: .subheadline))
                    .foregroundStyle(Palette.paperSecondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("job-details")
        .accessibilityValue(jobDetailsOpen ? "Expanded" : "Collapsed")
    }

    private var address: some View {
        VStack(alignment: .leading, spacing: 6) {
            field("Address", text: $model.content.address, .address)
                .textContentType(.fullStreetAddress)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
            if focus.wrappedValue == .address, !model.addressSuggestions.isEmpty { addressSuggestions }
        }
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
            if !EmailCheck.looksValid(model.content.customerEmail) {
                Text("Check this email").font(.footnote.weight(.semibold)).foregroundStyle(Palette.due)
            }
        }
        .padding(.bottom, 12)
    }

    /// The filled-in fields on one line, or what the row holds while it is empty (screen 12).
    private var collapsedSummary: String {
        model.jobSummary.isEmpty ? String(localized: "Job name, address, phone, email") : model.jobSummary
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
                .modifier(FieldBox(isFocused: focus.wrappedValue == field))
                .accessibilityIdentifier("field-\(field)")
        }
        .padding(.bottom, 12)
    }

    private var addressSuggestions: some View {
        VStack(spacing: 0) {
            ForEach(Array(model.addressSuggestions.enumerated()), id: \.element.id) { index, suggestion in
                if index > 0 { hairline }
                Button {
                    model.chooseAddress(suggestion.address)
                    focus.wrappedValue = nil
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(suggestion.title).font(.headline).foregroundStyle(Palette.paperInk)
                        if !suggestion.subtitle.isEmpty {
                            Text(suggestion.subtitle).font(.subheadline).foregroundStyle(Palette.paperSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .padding(.horizontal, 14)
                    .contentShape(.rect)
                }
            }
        }
        .buttonStyle(.plain)
        .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(Palette.paperRule, lineWidth: 1) }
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
        let amount = model.money(values.amount(in: model.currency).amount)
        let detail = model.detailLine(values, laborWord: laborWord)
        let reason = issues?.first?.message(for: values.unit)
        // Before Preview an unfinished line is only noted; once Preview has been tried, red wins.
        let unfinished = reason == nil ? model.unfinishedNote(values) : nil
        let isOpen = model.openLineID == line.id
        return Button {
            focus.wrappedValue = nil
            model.openLine(line.id)
        } label: {
            VStack(spacing: 0) {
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
                .padding(.vertical, 11)
                hairline
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .listRowBackground(
            paper(
                .middle,
                fill: reason != nil
                    ? Palette.overdueFill : isOpen || model.isNew(line.id) ? Palette.tint : nil,
                outline: reason != nil ? Palette.danger : nil
            )
            .animation(reduceMotion ? nil : .easeOut(duration: 0.8), value: model.isNew(line.id))
        )
        .swipeActions(edge: .trailing) {
            Button("Delete", role: .destructive) { model.deleteLine(line.id, undoManager: undoManager) }
        }
        .id(line.id)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            [values.description, detail, amount, reason ?? unfinished ?? ""].filter { !$0.isEmpty }.joined(
                separator: ", ")
        )
        .accessibilityHint("Opens the line to change it")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("line-\(number)")
    }

    private var addLine: some View {
        Button {
            focus.wrappedValue = nil
            model.beginNewLine()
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
    private func taxOffer(_ note: String, _ action: String) -> some View {
        HStack(spacing: 12) {
            Text(note).font(.footnote).foregroundStyle(Palette.secondary)
            Spacer(minLength: 8)
            Button(action) { Task { await model.useCurrentTax() } }
                .font(.subheadline.weight(.semibold))
                .buttonStyle(.borderless)
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
                .accessibilityIdentifier("use-current-tax")
        }
        .padding(.horizontal, 12)
        .background(Palette.background, in: .rect(cornerRadius: 10))
        .padding(.top, 8)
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
