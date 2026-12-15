import SwiftUI
import UIKit

/// Holds the scroll view behind the document list, so Top can stop a list that is still
/// coasting and take it to its true top with the large title open (LIST-13). SwiftUI's own
/// scrollTo loses to a scroll in motion, and ScrollPosition has no effect on a List.
@Observable
final class ListScroller {
    @ObservationIgnored weak var scrollView: UIScrollView?

    /// False when the scroll view was never found; the caller then falls back to scrollTo.
    func scrollToTop(animated: Bool) -> Bool {
        guard let scrollView else { return false }
        let top = CGPoint(x: scrollView.contentOffset.x, y: -scrollView.adjustedContentInset.top)
        // Setting the offset where it already is ends any deceleration before the move.
        scrollView.setContentOffset(scrollView.contentOffset, animated: false)
        scrollView.setContentOffset(top, animated: animated)
        return true
    }

    /// The bar changes as the Top button leaves, which can end the animated scroll a little
    /// short. Called once the animation has had time to run, this covers what is left, unless
    /// the user has taken hold of the list in the meantime.
    func settleAtTop() {
        guard let scrollView, !scrollView.isTracking, !scrollView.isDragging else { return }
        let top = -scrollView.adjustedContentInset.top
        guard scrollView.contentOffset.y > top + 0.5 else { return }
        scrollView.setContentOffset(CGPoint(x: scrollView.contentOffset.x, y: top), animated: true)
    }
}

/// An empty view that reports the scroll view it sits in. Put it behind a row of the list.
struct ScrollViewFinder: UIViewRepresentable {
    let scroller: ListScroller

    func makeUIView(context: Context) -> FinderView {
        let view = FinderView()
        view.scroller = scroller
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ view: FinderView, context: Context) {}

    final class FinderView: UIView {
        var scroller: ListScroller?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            var ancestor = superview
            while let view = ancestor {
                if let scrollView = view as? UIScrollView {
                    scroller?.scrollView = scrollView
                    return
                }
                ancestor = view.superview
            }
        }
    }
}
