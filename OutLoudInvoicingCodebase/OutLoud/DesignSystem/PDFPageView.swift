import PDFKit
import SwiftUI

/// The one way the app shows a PDF (SEND-12): a paper-shaped page on the app background that
/// fits the width, never opens larger than actual size, scrolls to further pages and zooms
/// with a pinch. Its text is never laid out again to suit the screen.
struct PDFPageView: UIViewRepresentable {
    let data: Data
    /// The page is laid out at full height inside a scrolling screen: until the user zooms in,
    /// a drag moves the screen, not the page.
    var scrollsWithScreen = false

    func makeUIView(context: Context) -> FittingPDFView {
        let view = FittingPDFView()
        view.scrollsWithScreen = scrollsWithScreen
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.autoScales = false
        view.pageShadowsEnabled = true
        view.displaysPageBreaks = true
        view.pageBreakMargins = UIEdgeInsets(top: 16, left: 20, bottom: 16, right: 20)
        view.backgroundColor = UIColor(Palette.background)
        return view
    }

    func updateUIView(_ view: FittingPDFView, context: Context) {
        guard view.shownData != data else { return }
        view.shownData = data
        view.document = PDFDocument(data: data)
        view.fit(resetZoom: true)
    }
}

final class FittingPDFView: PDFView {
    var shownData: Data?
    var scrollsWithScreen = false
    private var fittedScale: CGFloat = 0
    private var fittedWidth: CGFloat = 0

    override func layoutSubviews() {
        super.layoutSubviews()
        // Rotation, the fold and Split View change the width; the page follows unless the
        // user has zoomed it themselves.
        if bounds.width != fittedWidth { fit(resetZoom: false) }
        if scrollsWithScreen { letScreenScroll() }
    }

    /// With nothing of its own to scroll, the inner scroll view must not bounce, or it would
    /// take the drag that belongs to the screen around it.
    private func letScreenScroll() {
        for case let scroll as UIScrollView in subviews {
            scroll.alwaysBounceVertical = false
            scroll.alwaysBounceHorizontal = false
            scroll.bounces = false
            scroll.showsVerticalScrollIndicator = false
            scroll.contentInsetAdjustmentBehavior = .never
        }
    }

    func fit(resetZoom: Bool) {
        guard let page = document?.page(at: 0), bounds.width > 0 else { return }
        let pageWidth = page.bounds(for: .mediaBox).width
        let scale = min(1, (bounds.width - 40) / pageWidth)
        guard scale > 0 else { return }
        let userZoomed = fittedScale > 0 && abs(scaleFactor - fittedScale) > 0.001
        minScaleFactor = scale
        maxScaleFactor = 4
        if resetZoom || !userZoomed { scaleFactor = scale }
        fittedScale = scale
        fittedWidth = bounds.width
    }
}
