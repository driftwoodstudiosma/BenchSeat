import UIKit

/// The company's part of a page's header, for the top of Company (PROF-07): the same measured
/// blocks the PDF is drawn from, from the top margin down to the header rule, without the title,
/// number and dates beside them. A crop of the page, so it can never differ from what prints.
public struct Letterhead: Sendable {
    public var image: UIImage
    /// In points on the page. The screen never shows it larger (SEND-12).
    public var size: CGSize
    /// What it says, line by line, for VoiceOver.
    public var lines: [String]
    public var hasLogo: Bool
}

extension DocumentRenderer {
    public func letterhead(_ source: RenderSource) -> Letterhead {
        let (model, region) = letterheadModel(source)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = true
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: region.size, format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: region.size))
            context.cgContext.interpolationQuality = .high
            context.cgContext.translateBy(x: -region.minX, y: -region.minY)
            model.draw(page: 0, in: context.cgContext)
        }
        let blocks = model.pages[0].blocks
        return Letterhead(
            image: image, size: region.size, lines: model.pages[0].texts.map(\.text),
            hasLogo: blocks.contains { $0.role == .logo })
    }

    /// Page one with only the company's blocks and the rule, and the part of it to show.
    func letterheadModel(_ source: RenderSource) -> (model: PageModel, region: CGRect) {
        var model = pages(source)
        let style = source.template.style
        let blocks = model.pages[0].blocks.filter {
            [.companyName, .companyLine, .logo, .headerRule].contains($0.role)
        }
        model.pages = [Page(blocks: blocks)]
        let bottom = blocks.first { $0.role == .headerRule }?.frame.maxY ?? style.topMargin + style.logoHeight
        let width =
            model.pageSize.width - style.sideMargin * 2 - source.template.header.documentWidth
            - TemplateSpec.headerGap
        return (
            model, CGRect(x: style.sideMargin, y: style.topMargin, width: width, height: bottom - style.topMargin)
        )
    }
}
