import OutLoudDomain
import OutLoudPersistence
import UIKit

/// Turns a document's content into measured pages (TD-08). Pure: the same input always gives
/// the same pages, on any thread.
public struct DocumentLayoutEngine: Sendable {
    public init() {}

    public func layout(_ input: LayoutInput, template: TemplateSpec) -> PageModel {
        var builder = PageBuilder(input: input, template: template)
        builder.build()
        return PageModel(paper: input.paper, pages: builder.pages, fonts: template.style)
    }
}

private struct PageBuilder {
    let input: LayoutInput
    let template: TemplateSpec
    let style: DocumentStyle
    let left: CGFloat
    let right: CGFloat
    let width: CGFloat
    let bodyBottom: CGFloat
    let pageHeight: CGFloat

    var pages: [Page] = [Page()]
    var y: CGFloat
    var inTable = false
    /// True until something is placed on the current page below its headings, so a block too
    /// tall for any page is forced onto one instead of looping.
    var pageIsFresh = true
    var columns = Columns()

    struct Columns {
        var description: CGFloat = 0
        var quantity: CGFloat = 0
        var rate: CGFloat = 0
        var amount: CGFloat = 0
    }

    init(input: LayoutInput, template: TemplateSpec) {
        self.input = input
        self.template = template
        style = template.style
        let size = input.paper.pointSize
        pageHeight = size.height
        left = style.sideMargin
        right = size.width - style.sideMargin
        width = right - left
        // The foot of every page is kept for Page X of Y and nothing else (PDF-03).
        bodyBottom = size.height - style.bottomMargin - 22
        y = style.topMargin
    }

    // MARK: Styles

    var small: TextStyle { TextStyle(size: style.smallSize, color: style.ink, lineHeight: style.smallLineHeight) }
    var smallGray: TextStyle {
        TextStyle(size: style.smallSize, color: style.secondary, lineHeight: style.smallLineHeight)
    }
    var label: TextStyle { TextStyle(isBold: true, size: style.labelSize, color: style.ink) }
    var line: TextStyle { TextStyle(size: style.lineSize, color: style.ink) }
    var band: TextStyle { TextStyle(isBold: true, size: style.bandSize, color: style.ink) }

    // MARK: Primitives

    func height(_ text: String, _ textStyle: TextStyle, _ width: CGFloat) -> CGFloat {
        TextSetter.height(text, textStyle, width: width, fonts: style)
    }

    func textWidth(_ text: String, _ textStyle: TextStyle) -> CGFloat {
        TextSetter.width(text, textStyle, fonts: style)
    }

    /// Places text and returns its height. Empty text places nothing.
    @discardableResult
    mutating func place(
        _ text: String, _ textStyle: TextStyle, x: CGFloat, y: CGFloat, width: CGFloat, role: BlockRole
    ) -> CGFloat {
        guard !text.isEmpty else { return 0 }
        let measured = height(text, textStyle, width)
        let frame = CGRect(x: x, y: y, width: width, height: measured)
        pages[pages.count - 1].blocks.append(.text(TextBlock(frame: frame, text: text, style: textStyle, role: role)))
        return measured
    }

    mutating func fill(_ frame: CGRect, _ color: InkColor, role: BlockRole) {
        pages[pages.count - 1].blocks.append(.fill(FillBlock(frame: frame, color: color, role: role)))
    }

    // MARK: Words

    var title: String { Labels.title(input.kind, input.term) }
    var numberText: String { input.number?.display ?? Labels.draft }

    func clean(_ text: String) -> String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// The company block's items, in the fixed order: the address; phone, email and website;
    /// the ID numbers. Empty items are dropped (PROF-02, PDF-03).
    var companyItems: [[String]] {
        let company = input.company
        let address = clean(company.address).split(whereSeparator: \.isNewline).map { clean(String($0)) }
            .filter { !$0.isEmpty }.joined(separator: ", ")
        var website = clean(company.website)
        for scheme in ["https://", "http://"] where website.lowercased().hasPrefix(scheme) {
            website = String(website.dropFirst(scheme.count))
        }
        while website.hasSuffix("/") { website.removeLast() }
        let ids = [(company.idLabel1, company.idNumber1), (company.idLabel2, company.idNumber2)]
            .filter { !clean($0.1).isEmpty }
            .map { [clean($0.0), clean($0.1)].filter { !$0.isEmpty }.joined(separator: " ") }
        return [[address], [clean(company.phone), clean(company.email), website], ids]
            .map { $0.filter { !$0.isEmpty } }.filter { !$0.isEmpty }
    }

    /// Joins items with vertical bars, starting a new line between items when one will not
    /// fit, so a line never ends on a bar or breaks inside a phone number.
    func packed(_ items: [String], _ textStyle: TextStyle, _ available: CGFloat) -> [String] {
        var lines: [String] = []
        for item in items {
            if let last = lines.last, textWidth("\(last) | \(item)", textStyle) <= available {
                lines[lines.count - 1] = "\(last) | \(item)"
            } else {
                lines.append(item)
            }
        }
        return lines
    }

    var endText: String? {
        switch input.dueOrValid {
        case .due(let date): Labels.dueOn(input.date(date))
        case .validUntil(let date): Labels.validUntil(input.date(date))
        case .onReceipt: Labels.dueOnReceipt
        case nil: nil
        }
    }

    var totalText: String {
        let figure = input.money(input.totals.total)
        return input.showsCurrencyCode ? "\(figure) \(input.totals.total.currency.identifier)" : figure
    }

    // An unfinished line leaves its missing figures blank and counts as 0 (PDF-04).
    func quantityText(_ line: LineValues) -> String {
        guard line.unit.usesQuantity, let quantity = line.quantity, quantity > 0 else { return "" }
        return "\(QuantityFormatter.string(quantity, locale: input.locale)) \(Labels.unit(line.unit))"
    }

    func rateText(_ line: LineValues) -> String {
        guard line.unit.usesQuantity else { return Labels.flatRate }
        guard let price = line.price else { return "" }
        return input.money(Money(amount: price, currency: input.totals.total.currency))
    }

    func amountText(_ line: LineValues) -> String {
        line.hasAmount ? input.money(line.amount(in: input.totals.total.currency)) : ""
    }

    /// A line with no description prints its category word in its place (PDF-04).
    func descriptionText(_ line: LineValues) -> String {
        let text = clean(line.description)
        return text.isEmpty ? Labels.category(line.category, laborWord: input.company.laborWord) : text
    }

    /// Compact's line under the description: Materials, 4 ea × $62.50 (EDIT-07, with a comma),
    /// or what is left of it on an unfinished line: Labor, 2 hr · Labor, $85.00 per hr · Labor.
    func detailText(_ line: LineValues) -> String {
        let category = Labels.category(line.category, laborWord: input.company.laborWord)
        switch line.detailParts {
        case .flat: return "\(category), \(Labels.flatRate)"
        case .quantityAndRate: return "\(category), \(quantityText(line)) × \(rateText(line))"
        case .quantityOnly: return "\(category), \(quantityText(line))"
        case .rateOnly: return "\(category), \(Labels.perUnit(rateText(line), line.unit))"
        case .categoryOnly: return category
        }
    }

    // MARK: Build

    mutating func build() {
        switch template.header {
        case .blocks: blocksHeader()
        case .singleRow: singleRowHeader()
        }
        if template.showsSummaryBlock { summaryBlock() } else { customerBlock() }
        table()
        totals()
        if input.kind == .invoice { section(Labels.payment, input.company.paymentInstructions) }
        section(Labels.notes, input.notes)
        footers()
    }

    // MARK: Header

    /// Draws the logo and returns where the company text starts and the logo's bottom edge.
    mutating func logo() -> (x: CGFloat, bottom: CGFloat) {
        guard let logo = input.logo else { return (left, y) }
        // A small fixed area, so the logo can never push the job off page one (PDF-10).
        let logoWidth = logo.isWide ? style.logoHeight * 3 : style.logoHeight
        let frame = CGRect(x: left, y: y, width: logoWidth, height: style.logoHeight)
        pages[0].blocks.append(.image(ImageBlock(frame: frame, data: logo.data, role: .logo)))
        return (left + logoWidth + 8, frame.maxY)
    }

    mutating func provisionalNote(at noteY: CGFloat, width noteWidth: CGFloat) {
        // Sits in the space above the header rule, so marking the number moves nothing else
        // and the finalized page differs only here (SEND-01).
        guard input.provisional, input.number != nil else { return }
        var note = small.aligned(.trailing)
        note.color = style.provisional
        place(Labels.provisional, note, x: right - noteWidth, y: noteY, width: noteWidth, role: .provisional)
    }

    mutating func headerRule(below bottom: CGFloat) {
        let ruleY = bottom + 20
        fill(CGRect(x: left, y: ruleY, width: width, height: style.ruleWeight), style.ink, role: .headerRule)
        y = ruleY + style.ruleWeight + 18
    }

    mutating func blocksHeader() {
        let documentWidth: CGFloat = 170
        let (textX, logoBottom) = logo()
        let companyWidth = right - documentWidth - 16 - textX

        var companyY = y
        let name = clean(input.company.name)
        if !name.isEmpty {
            let nameStyle = TextStyle(isBold: true, size: style.companyNameSize, color: style.ink)
            companyY += place(name, nameStyle, x: textX, y: companyY, width: companyWidth, role: .companyName) + 2
        }
        for text in companyItems.flatMap({ packed($0, small, companyWidth) }) {
            companyY += place(text, small, x: textX, y: companyY, width: companyWidth, role: .companyLine)
        }

        let documentX = right - documentWidth
        var documentY = y
        let titleStyle = TextStyle(isBold: true, size: style.titleSize, color: style.ink, alignment: .trailing)
        documentY += place(title, titleStyle, x: documentX, y: documentY, width: documentWidth, role: .title) + 3

        var rows: [(label: String, value: String)] = [
            (Labels.numberLabel(input.kind, input.term), numberText),
            (Labels.date, input.date(input.issueDate)),
        ]
        switch input.dueOrValid {
        case .due(let date): rows.append((Labels.due, input.date(date)))
        case .validUntil(let date): rows.append((Labels.validUntil, input.date(date)))
        // The words take the due date's place (PDF-03).
        case .onReceipt: rows.append(("", Labels.dueOnReceipt))
        case nil: break
        }
        let valueStyle = small.aligned(.trailing)
        let labelStyle = smallGray.aligned(.trailing)
        let labelled = rows.filter { !$0.label.isEmpty }
        let valueWidth = min(documentWidth - 60, labelled.map { textWidth($0.value, valueStyle) }.max() ?? 0)
        for row in rows {
            if row.label.isEmpty {
                documentY += place(
                    row.value, valueStyle, x: documentX, y: documentY, width: documentWidth, role: .metaValue)
                continue
            }
            let labelWidth = documentWidth - valueWidth - 12
            let labelHeight = place(
                row.label, labelStyle, x: documentX, y: documentY, width: labelWidth, role: .metaLabel)
            let valueHeight = place(
                row.value, valueStyle, x: right - valueWidth, y: documentY, width: valueWidth, role: .metaValue)
            documentY += max(labelHeight, valueHeight)
        }
        provisionalNote(at: documentY, width: documentWidth)
        headerRule(below: max(logoBottom, companyY, documentY))
    }

    mutating func singleRowHeader() {
        let documentWidth: CGFloat = 210
        let (textX, logoBottom) = logo()
        let companyWidth = right - documentWidth - 16 - textX
        let nameStyle = TextStyle(isBold: true, size: style.companyNameSize, color: style.ink)

        var companyY = y
        let name = clean(input.company.name)
        if !name.isEmpty {
            companyY += place(name, nameStyle, x: textX, y: companyY, width: companyWidth, role: .companyName) + 2
        }
        for text in packed(companyItems.flatMap { $0 }, small, companyWidth) {
            companyY += place(text, small, x: textX, y: companyY, width: companyWidth, role: .companyLine)
        }

        let documentX = right - documentWidth
        var documentY = y
        documentY +=
            place(
                "\(title) \(numberText)", nameStyle.aligned(.trailing), x: documentX, y: documentY,
                width: documentWidth, role: .title) + 2
        let dates = [input.date(input.issueDate), endText].compactMap { $0 }.joined(separator: " | ")
        documentY += place(
            dates, small.aligned(.trailing), x: documentX, y: documentY, width: documentWidth, role: .metaValue)
        provisionalNote(at: documentY, width: documentWidth)
        headerRule(below: max(logoBottom, companyY, documentY))
    }

    // MARK: Customer and job

    /// Billed to and Job side by side. Returns the height used; nothing is printed for an
    /// empty column, so a document never shows an empty label (PDF-03).
    mutating func customerColumns(x: CGFloat, y top: CGFloat, width available: CGFloat) -> CGFloat {
        let customer = input.customer
        let customerLines = [customer.address, customer.phone, customer.email].map(clean).filter { !$0.isEmpty }
        let name = clean(customer.name)
        let hasCustomer = !name.isEmpty || !customerLines.isEmpty
        let jobLines = [clean(input.jobName), input.sourceEstimate.map(Labels.regarding) ?? ""].filter { !$0.isEmpty }

        let columnWidth = hasCustomer && !jobLines.isEmpty ? min(165, (available - 12) / 2) : available
        var customerY = top
        if hasCustomer {
            customerY +=
                place(
                    Labels.customer(input.kind), label, x: x, y: customerY, width: columnWidth, role: .customerLabel)
                + 3
            let nameStyle = TextStyle(isBold: true, size: style.lineSize, color: style.ink)
            customerY += place(name, nameStyle, x: x, y: customerY, width: columnWidth, role: .customerName) + 1
            for text in customerLines {
                customerY += place(text, small, x: x, y: customerY, width: columnWidth, role: .customerDetail)
            }
        }
        var jobY = top
        if !jobLines.isEmpty {
            let jobX = hasCustomer ? x + columnWidth + 12 : x
            let jobWidth = hasCustomer ? available - columnWidth - 12 : available
            jobY += place(Labels.job, label, x: jobX, y: jobY, width: jobWidth, role: .jobLabel) + 3
            for text in jobLines {
                jobY += place(text, small, x: jobX, y: jobY, width: jobWidth, role: .jobDetail)
            }
        }
        return max(customerY, jobY) - top
    }

    mutating func customerBlock() {
        let used = customerColumns(x: left, y: y, width: width)
        if used > 0 { y += used + 18 }
    }

    /// Statement's block: the customer at the left, the total in large type at the right.
    mutating func summaryBlock() {
        let padding: CGFloat = 16
        let totalWidth = min(width / 2, max(170, textWidth(totalText, summaryTotalStyle) + 4))
        let fillIndex = pages[0].blocks.count
        fill(CGRect(x: left, y: y, width: width, height: 0), style.stone, role: .summaryFill)

        let top = y + 14
        let leftHeight = customerColumns(
            x: left + padding, y: top, width: width - padding * 2 - totalWidth - 12)

        let totalX = right - padding - totalWidth
        var totalY = top
        totalY +=
            place(
                Labels.total(input.kind, input.term), label.aligned(.trailing), x: totalX, y: totalY, width: totalWidth,
                role: .summaryLabel) + 2
        totalY += place(totalText, summaryTotalStyle, x: totalX, y: totalY, width: totalWidth, role: .summaryTotal)
        let dueText: String? =
            switch input.dueOrValid {
            case .due(let date): Labels.by(input.date(date))
            case .validUntil(let date): Labels.validUntil(input.date(date))
            case .onReceipt: Labels.dueOnReceipt
            case nil: nil
            }
        totalY += place(
            dueText ?? "", small.aligned(.trailing), x: totalX, y: totalY, width: totalWidth, role: .summaryDue)

        let blockHeight = max(leftHeight, totalY - top) + 28
        if case .fill(var block) = pages[0].blocks[fillIndex] {
            block.frame.size.height = blockHeight
            pages[0].blocks[fillIndex] = .fill(block)
        }
        y += blockHeight + 20
    }

    var summaryTotalStyle: TextStyle {
        TextStyle(isBold: true, size: style.statementTotalSize, color: style.ink, alignment: .trailing)
    }

    // MARK: Pages

    mutating func newPage() {
        pages.append(Page())
        y = style.topMargin
        let textStyle = TextStyle(size: style.continuationSize, color: style.ink)
        let reference = [
            input.number == nil ? title : "\(title) \(numberText)", clean(input.jobName), clean(input.customer.name),
        ]
        .filter { !$0.isEmpty }.joined(separator: " | ")
        let nameWidth = width * 0.4 - 8
        let nameHeight = place(
            clean(input.company.name), textStyle, x: left, y: y, width: nameWidth, role: .continuation)
        let referenceHeight = place(
            reference, textStyle.aligned(.trailing), x: left + width * 0.4, y: y, width: width * 0.6,
            role: .continuation)
        y += max(nameHeight, referenceHeight) + 5
        fill(CGRect(x: left, y: y, width: width, height: style.hairlineWeight), style.hairline, role: .rowRule)
        y += style.hairlineWeight + 14
        if inTable { tableHeadings() }
        pageIsFresh = true
    }

    mutating func footers() {
        let textStyle = TextStyle(size: style.pageNumberSize, color: style.secondary, alignment: .trailing)
        for index in pages.indices {
            let text = Labels.page(index + 1, of: pages.count)
            let frame = CGRect(
                x: left, y: pageHeight - style.bottomMargin - 10, width: width,
                height: height(text, textStyle, width))
            pages[index].blocks.append(.text(TextBlock(frame: frame, text: text, style: textStyle, role: .pageNumber)))
        }
    }

    // MARK: Line table

    mutating func measureColumns() {
        let trailing = line.aligned(.trailing)
        func widest(_ texts: [String]) -> CGFloat { texts.map { textWidth($0, trailing) }.max() ?? 0 }
        // Columns widen for long figures, so a large amount never runs into its neighbor (PDF-04).
        columns.amount = max(76, widest(input.lines.map(amountText)) + 12)
        switch template.lineTable {
        case .columns:
            columns.rate = max(72, widest(input.lines.map(rateText)) + 14)
            columns.quantity = max(64, widest(input.lines.map(quantityText)) + 14)
        case .detailLine:
            columns.rate = 0
            columns.quantity = 0
        }
        columns.description = width - columns.amount - columns.rate - columns.quantity - 12
    }

    var amountX: CGFloat { right - columns.amount }
    var rateX: CGFloat { amountX - columns.rate }
    var quantityX: CGFloat { rateX - columns.quantity }

    mutating func tableHeadings() {
        let trailing = label.aligned(.trailing)
        var tallest = place(
            Labels.description, label, x: left, y: y, width: columns.description, role: .tableHeading)
        if template.lineTable == .columns {
            place(Labels.quantity, trailing, x: quantityX, y: y, width: columns.quantity, role: .tableHeading)
            place(Labels.rate, trailing, x: rateX, y: y, width: columns.rate, role: .tableHeading)
        }
        tallest = max(
            tallest, place(Labels.amount, trailing, x: amountX, y: y, width: columns.amount, role: .tableHeading))
        y += tallest + 6
        fill(CGRect(x: left, y: y, width: width, height: style.ruleWeight), style.ink, role: .tableRule)
        y += style.ruleWeight
    }

    mutating func table() {
        measureColumns()
        inTable = true
        tableHeadings()
        for (index, values) in input.lines.enumerated() { row(index, values) }
        inTable = false
    }

    mutating func row(_ index: Int, _ values: LineValues) {
        let padding: CGFloat = template.lineTable == .columns ? 9 : 7
        let description = descriptionText(values)
        let detail = template.lineTable == .detailLine ? detailText(values) : ""
        let detailStyle = TextStyle(size: style.detailSize, color: style.secondary)
        let detailHeight = detail.isEmpty ? 0 : height(detail, detailStyle, columns.description) + 2
        let rowHeight =
            padding + height(description, line, columns.description) + detailHeight + padding + style.hairlineWeight

        if y + rowHeight > bodyBottom && !pageIsFresh { newPage() }
        // Short rows are never split (PDF-05). Only a row taller than a whole page is carried over.
        let chunks =
            y + rowHeight > bodyBottom
            ? split(description, line, columns.description, padding * 2 + detailHeight + 1) : [description]

        for (position, chunk) in chunks.enumerated() {
            if position > 0 { newPage() }
            let top = y + padding
            let used = place(
                chunk, line, x: left, y: top, width: columns.description, role: .lineDescription(index))
            if position == 0 {
                let trailing = line.aligned(.trailing)
                if template.lineTable == .columns {
                    place(
                        quantityText(values), trailing, x: quantityX, y: top, width: columns.quantity,
                        role: .lineQuantity(index))
                    place(rateText(values), trailing, x: rateX, y: top, width: columns.rate, role: .lineRate(index))
                }
                place(
                    amountText(values), trailing, x: amountX, y: top, width: columns.amount, role: .lineAmount(index))
            }
            y = top + used
            pageIsFresh = false
        }
        if !detail.isEmpty {
            y += 2
            y += place(detail, detailStyle, x: left, y: y, width: columns.description, role: .lineDetail(index))
        }
        y += padding
        fill(CGRect(x: left, y: y, width: width, height: style.hairlineWeight), style.hairline, role: .rowRule)
        y += style.hairlineWeight
    }

    /// Cuts text that cannot fit on one page into a piece per page, at line ends.
    func split(_ text: String, _ textStyle: TextStyle, _ textWidth: CGFloat, _ reserved: CGFloat) -> [String] {
        let attributed = TextSetter.attributed(text, textStyle, fonts: style)
        let whole = text as NSString
        var pieces: [String] = []
        var location = 0
        var available = bodyBottom - y - reserved
        while location < whole.length {
            var length = TextSetter.fittingLength(attributed, from: location, width: textWidth, height: available)
            // Nothing fits only when the box is shorter than a line; take the rest rather than loop.
            if length <= 0 { length = whole.length - location }
            pieces.append(clean(whole.substring(with: NSRange(location: location, length: length))))
            location += length
            available = bodyBottom - continuationTop - reserved
        }
        return pieces.filter { !$0.isEmpty }
    }

    /// Where content starts on a page after the first, under its one-line header and, inside
    /// the table, the repeated headings.
    var continuationTop: CGFloat {
        let headerHeight = height("X", TextStyle(size: style.continuationSize, color: style.ink), width) + 20
        let headingHeight = inTable ? height("X", label, width) + 7 : 0
        return style.topMargin + headerHeight + headingHeight
    }

    // MARK: Totals

    mutating func totals() {
        let bandHeight: CGFloat = 32
        let inset: CGFloat = 12
        let totalLabel = Labels.total(input.kind, input.term)
        let needed = textWidth(totalLabel, band) + textWidth(totalText, band) + inset * 2 + 20
        let blockWidth = min(width, max(254, needed))
        let x = right - blockWidth

        // Subtotal and tax only when tax applies, so the same figure never prints twice (EDIT-11).
        var rows: [(String, String)] = []
        if let tax = input.totals.tax {
            rows.append((Labels.subtotal, input.money(input.totals.subtotal)))
            let rate = input.percent(input.taxRate ?? 0)
            let taxLabel = clean(input.taxLabel ?? "")
            let text =
                input.totals.taxableBase == input.totals.subtotal
                ? Labels.tax(taxLabel, rate) : Labels.tax(taxLabel, rate, on: input.money(input.totals.taxableBase))
            rows.append((text, input.money(tax)))
        }
        let rowHeight = height("X", small, blockWidth) + 3
        let blockHeight = CGFloat(rows.count) * rowHeight + (rows.isEmpty ? 0 : 5) + bandHeight

        // The totals stay together: if they do not fit, all of them move (PDF-05).
        if y + 14 + blockHeight > bodyBottom && !pageIsFresh { newPage() }
        y += 14
        for (name, value) in rows {
            let valueWidth = textWidth(value, small) + 2
            place(name, small, x: x, y: y, width: blockWidth - valueWidth - 8, role: .totalsLabel)
            place(
                value, small.aligned(.trailing), x: right - valueWidth, y: y, width: valueWidth, role: .totalsValue)
            y += rowHeight
        }
        if !rows.isEmpty { y += 5 }

        // No rule above the band (PDF-09).
        fill(CGRect(x: x, y: y, width: blockWidth, height: bandHeight), style.stone, role: .bandFill)
        let textHeight = height(totalLabel, band, blockWidth)
        let textY = y + ((bandHeight - textHeight) / 2).rounded()
        let figureWidth = textWidth(totalText, band) + 2
        place(
            totalLabel, band, x: x + inset, y: textY, width: blockWidth - inset * 2 - figureWidth - 8,
            role: .bandLabel)
        place(
            totalText, band.aligned(.trailing), x: right - inset - figureWidth, y: textY, width: figureWidth,
            role: .bandTotal)
        y += bandHeight + 22
        pageIsFresh = false
    }

    // MARK: Payment and notes

    mutating func section(_ name: String, _ body: String) {
        let body = clean(body)
        guard !body.isEmpty else { return }
        let labelHeight = height(name, label, width)
        let oneLine = height("X", small, width)
        // A label is never left alone at the foot of a page.
        if y + labelHeight + 2 + oneLine > bodyBottom && !pageIsFresh { newPage() }
        y += place(name, label, x: left, y: y, width: width, role: .sectionLabel) + 2

        let fits = y + height(body, small, width) <= bodyBottom
        let chunks = fits ? [body] : split(body, small, width, 0)
        for (position, chunk) in chunks.enumerated() {
            if position > 0 { newPage() }
            y += place(chunk, small, x: left, y: y, width: width, role: .sectionBody)
            pageIsFresh = false
        }
        y += 14
    }
}
