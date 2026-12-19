import Foundation
import OutLoudDomain
import OutLoudPersistence

/// What a page is drawn from, plus the template to draw it with.
public struct RenderSource: Equatable, Sendable {
    public var input: LayoutInput
    public var template: TemplateSpec

    public init(input: LayoutInput, template: TemplateSpec) {
        self.input = input
        self.template = template
    }
}

extension RenderSource {
    /// Reads a stored document into plain values. A draft is read as it would be finalized
    /// now: with the plan's number when one is given (Preview, and finalize itself), or with
    /// no number. A finished document is read from what it captured at finalize, never from
    /// current settings (LIFE-01).
    public init(
        document: Document, profile: CompanyProfile, plan: FinalizePlan? = nil, provisional: Bool, now: Date,
        calendar: Calendar, locale: Locale
    ) {
        let isDraft = document.state == .draft
        // A draft shows today, the device's day; a finished document shows the day it stored.
        let today = CalendarDay(now, calendar: calendar)
        let issueDay = plan?.issueDay ?? (isDraft ? today : document.issueDay ?? today)
        let endDate: CalendarDay? =
            if let plan { plan.endDay } else if isDraft {
                document.resolvedEndDay(issueDay: issueDay)
            } else { document.endDay }
        let dueLine: DueLine? =
            switch (document.kind, endDate) {
            case (.invoice, let date?): .due(date)
            case (.invoice, nil): .onReceipt
            case (.estimate, let date?): .validUntil(date)
            case (.estimate, nil): nil
            }
        let settings = profile.taxSettings
        let tax = plan.map { (rate: $0.taxRate, label: $0.taxLabel) } ?? document.effectiveTax(settings: settings)
        let company = plan?.company ?? (isDraft ? profile.snapshot : document.companySnapshot ?? profile.snapshot)

        input = LayoutInput(
            kind: document.kind,
            term: plan?.issuedTerm ?? document.fixedTerm ?? profile.documentTerm,
            number: plan?.number ?? document.number,
            provisional: provisional,
            issueDay: issueDay,
            dueOrValid: dueLine,
            company: company,
            // A finished document's logo is already in its stored PDF; a draft uses today's.
            logo: profile.logoData.map { LogoImage(data: $0, isWide: profile.logoShapeRaw == "wide") },
            customer: CustomerBlock(
                name: document.customerName, address: document.address, phone: document.customerPhone,
                email: document.customerEmail),
            jobName: document.jobName,
            sourceEstimate: document.kind == .invoice ? document.sourceEstimateNumberDisplay : nil,
            lines: document.lineValues,
            totals: plan?.totals ?? document.totals(settings: settings),
            taxLabel: tax.label,
            taxRate: tax.rate,
            notes: document.notes,
            paper: plan?.paperSize ?? (isDraft ? profile.paperSize : document.paperSize),
            locale: locale,
            showsCurrencyCode: document.currency != profile.currency)
        template = .named(plan?.templateID ?? (isDraft ? profile.templateID : document.templateID))
    }
}

/// Layout, PDF and thumbnail in one call, for finalize and for anything that shows a draft's page.
public struct DocumentRenderer: Sendable {
    public init() {}

    public func pages(_ source: RenderSource) -> PageModel {
        DocumentLayoutEngine().layout(source.input, template: source.template)
    }

    public func pdf(_ source: RenderSource) -> Data {
        PDFRendererService().render(pages(source))
    }

    public func thumbnail(_ source: RenderSource, isDraft: Bool) -> Data? {
        ThumbnailService().data(for: pages(source), isDraft: isDraft)
    }

    public func rendered(_ source: RenderSource) -> RenderedDocument {
        let model = pages(source)
        return RenderedDocument(
            pdf: PDFRendererService().render(model), thumbnail: ThumbnailService().data(for: model, isDraft: false))
    }
}
