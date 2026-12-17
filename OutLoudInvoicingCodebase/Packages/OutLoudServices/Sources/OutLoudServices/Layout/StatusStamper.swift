import UIKit

public enum StatusStamp: Sendable {
    case paid, void
    /// Over a printed draft (SEND-14), which is never stored.
    case draft
}

/// Adds PAID, VOID or DRAFT over every page of a PDF and returns new bytes (PDF-06, PDF-11,
/// SEND-14). The stored bytes are never changed; the stamp follows the current state.
public struct StatusStamper: Sendable {
    public init() {}

    public func stamped(_ pdf: Data, with stamp: StatusStamp, style: DocumentStyle = .standard) -> Data {
        guard let provider = CGDataProvider(data: pdf as CFData), let document = CGPDFDocument(provider),
            document.numberOfPages > 0, let first = document.page(at: 1)
        else { return pdf }

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [kCGPDFContextCreator as String: "Out Loud Invoicing"]
        let renderer = UIGraphicsPDFRenderer(bounds: first.getBoxRect(.mediaBox), format: format)
        return renderer.pdfData { context in
            for number in 1...document.numberOfPages {
                guard let page = document.page(at: number) else { continue }
                let box = page.getBoxRect(.mediaBox)
                context.beginPage(withBounds: box, pageInfo: [:])
                let graphics = context.cgContext
                // PDF pages are drawn from the bottom left.
                graphics.saveGState()
                graphics.translateBy(x: 0, y: box.height)
                graphics.scaleBy(x: 1, y: -1)
                graphics.drawPDFPage(page)
                graphics.restoreGState()
                draw(stamp, on: box, in: graphics, style: style)
            }
        }
    }

    private func draw(_ stamp: StatusStamp, on box: CGRect, in graphics: CGContext, style: DocumentStyle) {
        let (word, ink) =
            switch stamp {
            case .paid: (Labels.paid, style.paidStamp)
            case .void: (Labels.void, style.voidStamp)
            case .draft: (Labels.draftMark, style.draftStamp)
            }
        let color = ink.uiColor.withAlphaComponent(0.22)
        let text = NSAttributedString(
            string: word,
            attributes: [
                .font: DocumentFonts.font(bold: true, size: box.width * 0.3, style: style),
                .foregroundColor: color,
                .kern: box.width * 0.012,
            ])
        let size = text.size()
        graphics.saveGState()
        graphics.translateBy(x: box.midX, y: box.midY)
        graphics.rotate(by: -.pi / 6)
        text.draw(at: CGPoint(x: -size.width / 2, y: -size.height / 2))
        graphics.restoreGState()
    }
}
