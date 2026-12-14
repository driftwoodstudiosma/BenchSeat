import OutLoudDomain
import UIKit

/// What a block is for. Drawing ignores it; tests and the thumbnail use it to find things.
public enum BlockRole: Hashable, Sendable {
    case companyName, companyLine
    case title, metaLabel, metaValue, provisional
    case customerLabel, customerName, customerDetail, jobLabel, jobDetail
    case summaryFill, summaryLabel, summaryTotal, summaryDue
    case tableHeading
    case lineDescription(Int), lineDetail(Int), lineQuantity(Int), lineRate(Int), lineAmount(Int)
    case totalsLabel, totalsValue, bandFill, bandLabel, bandTotal
    case sectionLabel, sectionBody
    case continuation, pageNumber
    case headerRule, tableRule, rowRule
    case logo
}

public struct TextBlock: Hashable, Sendable {
    public var frame: CGRect
    public var text: String
    public var style: TextStyle
    public var role: BlockRole
}

public struct FillBlock: Hashable, Sendable {
    public var frame: CGRect
    public var color: InkColor
    public var role: BlockRole
}

public struct ImageBlock: Hashable, Sendable {
    public var frame: CGRect
    public var data: Data
    public var role: BlockRole
}

/// Rules are thin fills, so a page is only text, fills and images.
public enum Block: Hashable, Sendable {
    case text(TextBlock)
    case fill(FillBlock)
    case image(ImageBlock)

    public var frame: CGRect {
        switch self {
        case .text(let block): block.frame
        case .fill(let block): block.frame
        case .image(let block): block.frame
        }
    }

    public var role: BlockRole {
        switch self {
        case .text(let block): block.role
        case .fill(let block): block.role
        case .image(let block): block.role
        }
    }
}

public struct Page: Hashable, Sendable {
    public var blocks: [Block] = []

    public var texts: [TextBlock] {
        blocks.compactMap { if case .text(let block) = $0 { block } else { nil } }
    }

    public func texts(_ role: BlockRole) -> [TextBlock] { texts.filter { $0.role == role } }
}

/// The measured document: every page a list of positioned blocks, in points from the top left.
/// The PDF, Preview and thumbnails are all drawn from this and nothing else (TD-08).
public struct PageModel: Hashable, Sendable {
    public var paper: PaperSize
    public var pages: [Page]
    public var fonts: DocumentStyle

    public var pageSize: CGSize { paper.pointSize }
    public var paperRect: CGRect { CGRect(origin: .zero, size: pageSize) }

    /// The only drawing code for document pages.
    public func draw(page index: Int, in context: CGContext) {
        guard pages.indices.contains(index) else { return }
        UIGraphicsPushContext(context)
        defer { UIGraphicsPopContext() }
        for block in pages[index].blocks {
            switch block {
            case .fill(let fill):
                context.setFillColor(fill.color.uiColor.cgColor)
                context.fill(fill.frame)
            case .image(let image):
                UIImage(data: image.data)?.draw(in: image.frame)
            case .text(let text):
                TextSetter.attributed(text.text, text.style, fonts: fonts)
                    .draw(with: text.frame, options: TextSetter.options, context: nil)
            }
        }
    }
}
