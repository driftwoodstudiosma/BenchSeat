import SwiftUI

/// The page in a list row (LIST-03): a small sheet of paper with the only shadow in the list.
/// The image is the real first page in miniature (TD-09); until it has loaded, or when a
/// document has none, the page shows a plain stand-in.
struct DocumentThumbnailView: View {
    var image: Image?
    var isDraft: Bool
    /// Larger than a row's only where the page is the subject, as in Recently Deleted's sheet.
    var scale: CGFloat = 1

    static let size = CGSize(width: 58, height: 75)

    var body: some View {
        page
            .frame(width: Self.size.width, height: Self.size.height)
            .scaleEffect(scale, anchor: .topLeading)
            .frame(width: Self.size.width * scale, height: Self.size.height * scale, alignment: .topLeading)
            .background(Palette.paper)
            .clipShape(.rect(cornerRadius: 2))
            .compositingGroup()
            .overlay(RoundedRectangle(cornerRadius: 2).strokeBorder(Palette.paperInk.opacity(0.1), lineWidth: 0.5))
            .shadow(color: Palette.paperInk.opacity(0.16), radius: 0.75, y: 1)
            .shadow(color: Palette.paperInk.opacity(0.08), radius: 4, y: 3)
            .padding(isDraft ? 3 : 0)
            .overlay {
                if isDraft {
                    RoundedRectangle(cornerRadius: 4)
                        .strokeBorder(Palette.secondary.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
                }
            }
            .padding(isDraft ? 0 : 3)
            .accessibilityHidden(true)
    }

    @ViewBuilder private var page: some View {
        if let image {
            // Top aligned, so a taller A4 page loses only the empty foot.
            image.resizable().scaledToFill()
                .frame(width: Self.size.width, height: Self.size.height, alignment: .top)
        } else {
            Canvas { context, size in
                func bar(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, _ color: Color) {
                    context.fill(Path(CGRect(x: x, y: y, width: width, height: height)), with: .color(color))
                }
                let ink = Palette.paperInk
                let gray = Palette.paperRule
                let right = size.width - 6
                bar(6, 7, 20, 2, ink)
                bar(right - 12, 7, 12, 2, ink)
                bar(6, 11, 14, 1.2, gray)
                bar(6, 14, 10, 1.2, gray)
                bar(6, 20, 18, 1.6, ink)
                bar(6, 25, size.width - 12, 0.8, ink)
                for row in 0..<3 {
                    let y = 29 + CGFloat(row) * 4
                    bar(6, y, [26, 20, 23][row], 1.2, gray)
                    bar(right - 7, y, 7, 1.2, gray)
                }
                bar(size.width - 35, size.height - 13, 29, 5, Palette.stone.opacity(isDraft ? 0.45 : 1))
                bar(right - 9, size.height - 11, 7, 1.2, ink)
            }
        }
    }
}
