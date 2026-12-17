import PDFKit
import SwiftUI

/// The one way the app shows a PDF (SEND-12): a paper-shaped page on the app background that
/// fits the width, never opens larger than actual size, scrolls to further pages and zooms
/// with a pinch or a double-tap. Its text is never laid out again to suit the screen.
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
    private let doubleTapWins = DoubleTapWins()
    private static let largest: CGFloat = 4

    private var isZoomed: Bool { fittedScale > 0 && scaleFactor > fittedScale + 0.001 }

    override init(frame: CGRect) {
        super.init(frame: frame)
        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(doubleTapped))
        doubleTap.numberOfTapsRequired = 2
        doubleTap.delegate = doubleTapWins
        addGestureRecognizer(doubleTap)
        accessibilityCustomActions = [
            UIAccessibilityCustomAction(name: String(localized: "Zoom In")) { [weak self] _ in
                self?.step(by: 1.5) ?? false
            },
            UIAccessibilityCustomAction(name: String(localized: "Zoom Out")) { [weak self] _ in
                self?.step(by: 1 / 1.5) ?? false
            },
        ]
        NotificationCenter.default.addObserver(
            self, selector: #selector(scaleChanged), name: .PDFViewScaleChanged, object: self)
    }

    @available(*, unavailable) required init?(coder: NSCoder) { fatalError("Not used") }

    // MARK: Zoom (SEND-12)

    /// From fit to actual size, with the tapped line kept under the finger; from any zoom back to
    /// fit. A page that already fits at actual size (iPad) goes to twice that, or the tap would
    /// do nothing there.
    @objc private func doubleTapped(_ tap: UITapGestureRecognizer) {
        guard fittedScale > 0 else { return }
        let target = isZoomed ? fittedScale : fittedScale < 0.999 ? 1 : 2
        zoom(to: target, around: tap.location(in: self))
    }

    private func step(by factor: CGFloat) -> Bool {
        let target = min(Self.largest, max(fittedScale, scaleFactor * factor))
        guard fittedScale > 0, abs(target - scaleFactor) > 0.001 else { return false }
        let shown = window.map { convert($0.bounds, from: $0).intersection(bounds) } ?? bounds
        zoom(to: target, around: CGPoint(x: shown.midX, y: shown.midY))
        UIAccessibility.post(notification: .announcement, argument: accessibilityValue)
        return true
    }

    private func zoom(to scale: CGFloat, around point: CGPoint) {
        guard let page = page(for: point, nearest: true) else { return }
        let spot = convert(point, to: page)
        let change = { [self] in
            scaleFactor = scale
            layoutIfNeeded()
            guard let scroll = subviews.lazy.compactMap({ $0 as? UIScrollView }).first else { return }
            let moved = convert(spot, from: page)
            let inset = scroll.adjustedContentInset
            let limit = CGPoint(
                x: max(-inset.left, scroll.contentSize.width + inset.right - scroll.bounds.width),
                y: max(-inset.top, scroll.contentSize.height + inset.bottom - scroll.bounds.height))
            scroll.contentOffset = CGPoint(
                x: min(limit.x, max(-inset.left, scroll.contentOffset.x + moved.x - point.x)),
                y: min(limit.y, max(-inset.top, scroll.contentOffset.y + moved.y - point.y)))
        }
        if UIAccessibility.isReduceMotionEnabled {
            change()
        } else {
            UIView.animate(withDuration: 0.25, animations: change)
        }
    }

    @objc private func scaleChanged() {
        accessibilityValue = Double(scaleFactor).formatted(.percent.precision(.fractionLength(0)))
    }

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
        let userZoomed = isZoomed
        minScaleFactor = scale
        maxScaleFactor = Self.largest
        if resetZoom || !userZoomed { scaleFactor = scale }
        fittedScale = scale
        fittedWidth = bounds.width
        // A page that opens at actual size never changed scale, so nothing has announced its size.
        scaleChanged()
    }
}

/// PDFKit's own double-tap selects a word; the page is for looking at, so ours wins. Its own
/// object, because `PDFView` is already the delegate of its recognizers.
private final class DoubleTapWins: NSObject, UIGestureRecognizerDelegate {
    func gestureRecognizer(
        _ recognizer: UIGestureRecognizer, shouldBeRequiredToFailBy other: UIGestureRecognizer
    ) -> Bool {
        (other as? UITapGestureRecognizer)?.numberOfTapsRequired == 2
    }
}
