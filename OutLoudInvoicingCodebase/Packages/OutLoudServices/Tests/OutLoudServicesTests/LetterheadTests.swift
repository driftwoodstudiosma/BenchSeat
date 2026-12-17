import Foundation
import OutLoudPersistence
import Testing

@testable import OutLoudServices

@Suite("Letterhead on Company (PROF-07)")
struct LetterheadTests {
    private static let companyRoles: [BlockRole] = [.logo, .companyName, .companyLine, .headerRule]

    @Test("It is the page's own header, block for block", arguments: TemplateSpec.all, [true, false])
    func matchesThePage(template: TemplateSpec, wide: Bool) {
        // Two ID numbers and a long address, so every line has to wrap as the page wraps it (PDF-03).
        var company = Samples.company
        company.address = "65 Millrace Ln, Building 4, Second Floor, Brindle Falls, IA 51734"
        company.idNumber2 = "00-0000000"
        let input = Samples.invoice(company: company, logo: Samples.logo(wide: wide))
        let page = Samples.pages(input, template)
        let (model, region) = DocumentRenderer().letterheadModel(RenderSource(input: input, template: template))
        #expect(
            model.pages[0].blocks == page.pages[0].blocks.filter { Self.companyRoles.contains($0.role) })
        for block in model.pages[0].blocks where block.role != .headerRule {
            #expect(region.contains(block.frame), "\(block.role)")
        }
        #expect(region.maxX < page.blocks(.title)[0].frame.minX)
    }

    @Test("It says what is filled in, and never a label without its number")
    func lines() {
        let letterhead = DocumentRenderer().letterhead(
            RenderSource(input: Samples.invoice(), template: .classic))
        #expect(letterhead.hasLogo)
        #expect(letterhead.lines.first == "Brindle Falls Woodworks")
        #expect(letterhead.lines.contains("Lic. 104-2231"))
        #expect(!letterhead.lines.contains { $0.contains("Tax ID") || $0.contains("Invoice") })
    }

    @Test("With nothing filled in it is empty paper", arguments: TemplateSpec.all)
    func empty(template: TemplateSpec) {
        let letterhead = DocumentRenderer().letterhead(
            RenderSource(input: Samples.invoice(company: CompanySnapshot(), logo: nil), template: template))
        #expect(letterhead.lines.isEmpty)
        #expect(!letterhead.hasLogo)
        #expect(letterhead.size.height > 36)
    }
}
