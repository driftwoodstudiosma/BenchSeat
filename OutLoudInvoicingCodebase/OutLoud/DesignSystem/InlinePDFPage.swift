import PDFKit
import SwiftUI

/// A PDF laid into a scrolling screen at its full height, so what sits above it (a summary, a
/// note) scrolls away with the page as one sheet of content. The pages themselves are drawn by
/// `PDFPageView`, so fitting, actual size and pinch to zoom are the same everywhere (SEND-12).
struct InlinePDFPage: View {
    let data: Data
    @State private var pageSizes: [CGSize] = []
    @State private var width: CGFloat = 0

    var body: some View {
        PDFPageView(data: data, scrollsWithScreen: true)
            .frame(height: height)
            .onGeometryChange(for: CGFloat.self) {
                $0.size.width
            } action: {
                width = $0
            }
            .task(id: data) {
                guard let document = PDFDocument(data: data) else { return }
                pageSizes = (0..<document.pageCount).compactMap { document.page(at: $0)?.bounds(for: .mediaBox).size }
            }
    }

    /// Every page at the fitted scale, with the margins `PDFPageView` puts around each.
    private var height: CGFloat {
        guard let first = pageSizes.first, width > 40 else { return 400 }
        let scale = min(1, (width - 40) / first.width)
        return pageSizes.reduce(0) { $0 + $1.height * scale + 32 }
    }
}
