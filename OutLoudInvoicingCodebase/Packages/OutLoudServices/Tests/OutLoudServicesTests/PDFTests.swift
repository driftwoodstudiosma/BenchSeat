import Foundation
import OutLoudDomain
import OutLoudPersistence
import PDFKit
import Testing
import UIKit

@testable import OutLoudServices

@Suite("PDF, thumbnails and stamps")
struct PDFTests {
    let renderer = PDFRendererService()

    @Test("The PDF has the document's pages at the paper's size, with real text")
    func pdf() throws {
        let data = renderer.render(Samples.pages(Samples.kitchen(60)))
        let document = try #require(PDFDocument(data: data))
        #expect(document.pageCount == Samples.pages(Samples.kitchen(60)).pages.count)
        #expect(document.page(at: 0)?.bounds(for: .mediaBox).size == CGSize(width: 612, height: 792))
        let text = try #require(document.string)
        #expect(text.contains("Amount due"))
        #expect(text.contains("$12,690.00"))
        #expect(text.contains("Page 4 of 4"))
        #expect(document.documentAttributes?[PDFDocumentAttribute.creatorAttribute] as? String == "Out Loud Invoicing")

        let a4 = try #require(PDFDocument(data: renderer.render(Samples.pages(Samples.invoice(paper: .a4)))))
        #expect(a4.page(at: 0)?.bounds(for: .mediaBox).size == CGSize(width: 595, height: 842))
    }

    @Test("The document face is bundled and embedded")
    func embeddedFace() {
        #expect(DocumentFonts.isDocumentFaceAvailable)
        let data = renderer.render(Samples.pages(Samples.invoice()))
        let raw = String(decoding: data, as: UTF8.self)
        #expect(raw.contains("Arimo"))
        #expect(!raw.contains("Arial"))
        #expect(!raw.contains("Helvetica"))
    }

    @Test("A page drawn in dark mode is identical to one drawn in light mode")
    func darkMode() {
        var light: Data?
        var dark: Data?
        UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
            light = Samples.pages(Samples.estimate()).bitmap(page: 0).pngData()
        }
        UITraitCollection(userInterfaceStyle: .dark).performAsCurrent {
            dark = Samples.pages(Samples.estimate()).bitmap(page: 0).pngData()
        }
        #expect(light != nil && light == dark)
    }

    @Test("The thumbnail is a small picture of page one, in the paper's shape")
    func thumbnail() throws {
        let model = Samples.pages(Samples.invoice())
        let image = ThumbnailService().image(for: model, isDraft: false)
        #expect(image.size.width == 116)
        #expect(abs(image.size.height / image.size.width - 792.0 / 612.0) < 0.01)
        let data = try #require(ThumbnailService().data(for: model, isDraft: false))
        #expect(data.count < 40_000)
        #expect(UIImage(data: data) != nil)

        let a4 = ThumbnailService().image(for: Samples.pages(Samples.invoice(paper: .a4)), isDraft: false)
        #expect(abs(a4.size.height / a4.size.width - 842.0 / 595.0) < 0.01)
    }

    @Test("A draft's thumbnail has a paler band")
    func draftThumbnail() throws {
        let model = Samples.pages(Samples.invoice())
        let paler = model.withPalerBand()
        guard case .fill(let band) = try #require(paler.blocks(.bandFill).first) else { return }
        #expect(band.color != model.fonts.stone)
        #expect(band.color.red > model.fonts.stone.red)
        var restored = paler
        restored.pages = model.pages
        #expect(restored == model)
    }

    @Test("PAID and VOID are added over every page and the stored bytes are untouched")
    func stamps() throws {
        let stored = renderer.render(Samples.pages(Samples.kitchen(60)))
        let copy = stored
        for (stamp, word) in [(StatusStamp.paid, "PAID"), (.void, "VOID")] {
            let stamped = StatusStamper().stamped(stored, with: stamp)
            let document = try #require(PDFDocument(data: stamped))
            #expect(document.pageCount == 4)
            for index in 0..<document.pageCount {
                let page = try #require(document.page(at: index))
                #expect(page.string?.contains(word) == true)
                #expect(page.bounds(for: .mediaBox).size == CGSize(width: 612, height: 792))
            }
            #expect(document.string?.contains("Cabinet run 60") == true)
        }
        #expect(stored == copy)
        #expect(PDFDocument(data: stored)?.string?.contains("PAID") == false)
        // Bytes that are not a PDF come back unchanged rather than lost.
        #expect(StatusStamper().stamped(Data("not a pdf".utf8), with: .paid) == Data("not a pdf".utf8))
    }

    @Test("SEND-14: DRAFT is added over every page")
    func draftStamp() throws {
        let stamped = StatusStamper().stamped(renderer.render(Samples.pages(Samples.kitchen(60))), with: .draft)
        let document = try #require(PDFDocument(data: stamped))
        #expect(document.pageCount == 4)
        for index in 0..<document.pageCount {
            #expect(document.page(at: index)?.string?.contains("DRAFT") == true)
        }
    }

    private func finished(_ state: DocumentState, pdf: Data) -> Document {
        let document = Document()
        document.kind = .invoice
        document.state = state
        document.number = DocumentNumber(prefix: "INV", value: 42)
        document.pdfData = pdf
        document.lastActivityAt = Samples.day(2026, 12, 3)
        return document
    }

    @Test("SEND-07: Print and Share hand over the same PDF: stored, or stamped when paid or void")
    func shownPDF() throws {
        let stored = renderer.render(Samples.pages(Samples.invoice()))
        #expect(ShownPDF.finished(finished(.unpaid, pdf: stored)) == stored)
        #expect(ShownPDF.finished(finished(.replaced, pdf: stored)) == stored)
        for (state, word) in [(DocumentState.paid, "PAID"), (.void, "VOID")] {
            let document = finished(state, pdf: stored)
            let shown = try #require(ShownPDF.finished(document))
            // Each stamped file has its own creation date, so the pages are compared, not the bytes.
            let pdf = try #require(PDFDocument(data: shown))
            #expect(pdf.string?.contains(word) == true && pdf.string?.contains("INV-0042") == true)
            #expect(pdf.pageCount == PDFDocument(data: stored)?.pageCount)
            // Printing records nothing (SEND-06, LIST-09).
            #expect(document.state == state && document.lastActivityAt == Samples.day(2026, 12, 3))
            #expect(document.pdfData == stored)
        }
        let draft = finished(.draft, pdf: stored)
        #expect(ShownPDF.finished(draft) == nil)
    }

    @Test("SEND-14: a printed draft reads Draft, has DRAFT over it, and uses no number")
    func printedDraft() throws {
        let profile = CompanyProfile()
        profile.name = "Brindle Falls Woodworks"
        let draft = Document.draft(kind: .invoice, profile: profile, now: Samples.day(2026, 12, 8))
        draft.customerName = "Rosa Kettering"
        // A version draft carries its number; the printed page still reads Draft.
        draft.number = DocumentNumber(prefix: "INV", value: 42, version: 2)
        let before = (draft.number, draft.modifiedAt, draft.lastActivityAt)
        let data = try #require(
            ShownPDF.draft(
                draft, profile: profile, now: Samples.day(2026, 12, 12), calendar: Samples.calendar,
                locale: Samples.locale))
        let text = try #require(PDFDocument(data: data)?.string)
        #expect(text.contains("DRAFT") && text.contains("Draft"))
        #expect(!text.contains("INV-0042"))
        #expect(draft.number == before.0 && draft.modifiedAt == before.1 && draft.lastActivityAt == before.2)
        #expect(
            ShownPDF.draft(
                finished(.unpaid, pdf: data), profile: profile, now: .now, calendar: .current, locale: .current) == nil)
    }

    @Test("A stored document is read from what it captured, a draft from current settings")
    func renderSource() throws {
        let profile = CompanyProfile()
        profile.name = "Brindle Falls Woodworks"
        profile.templateID = "compact"
        profile.paperSize = .a4
        profile.documentTerm = .quote
        profile.currency = .usd

        let draft = Document.draft(kind: .estimate, profile: profile, now: Samples.day(2026, 12, 8))
        draft.customerName = "José Ortega"
        let preview = RenderSource(
            document: draft, profile: profile, provisional: true, now: Samples.day(2026, 12, 12),
            calendar: Samples.calendar, locale: Samples.locale)
        #expect(preview.template == .compact)
        #expect(preview.input.paper == .a4)
        #expect(preview.input.term == .quote)
        #expect(preview.input.number == nil)
        #expect(preview.input.issueDate == Samples.day(2026, 12, 12))
        #expect(preview.input.dueOrValid == .validUntil(Samples.calendar.startOfDay(for: Samples.day(2027, 1, 11))))
        #expect(preview.input.company.name == "Brindle Falls Woodworks")

        let finished = Document()
        finished.kind = .invoice
        finished.state = .unpaid
        finished.number = DocumentNumber(prefix: "INV", value: 42)
        finished.issueDate = Samples.day(2026, 12, 3)
        finished.dueDate = nil
        finished.templateID = "statement"
        finished.paperSize = .letter
        finished.companySnapshot = CompanySnapshot(name: "Kettering Carpentry")
        finished.sourceEstimateNumberDisplay = "EST-0017"
        finished.currencyCode = "MXN"
        let stored = RenderSource(
            document: finished, profile: profile, provisional: false, now: Samples.day(2026, 12, 12),
            calendar: Samples.calendar, locale: Samples.locale)
        #expect(stored.template == .statement)
        #expect(stored.input.paper == .letter)
        #expect(stored.input.company.name == "Kettering Carpentry")
        #expect(stored.input.issueDate == Samples.day(2026, 12, 3))
        #expect(stored.input.dueOrValid == .onReceipt)
        #expect(stored.input.sourceEstimate == "EST-0017")
        #expect(stored.input.showsCurrencyCode)
    }
}
