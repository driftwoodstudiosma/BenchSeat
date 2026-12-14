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
