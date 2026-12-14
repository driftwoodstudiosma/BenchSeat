import UIKit

/// Draws measured pages into PDF bytes (TD-08). Text stays text, with the face embedded.
public struct PDFRendererService: Sendable {
    public init() {}

    public func render(_ model: PageModel) -> Data {
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [kCGPDFContextCreator as String: "Out Loud Invoicing"]
        let renderer = UIGraphicsPDFRenderer(bounds: model.paperRect, format: format)
        return renderer.pdfData { context in
            for index in model.pages.indices {
                context.beginPage()
                model.draw(page: index, in: context.cgContext)
            }
        }
    }
}
