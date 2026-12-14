import UIKit

/// The miniature of page one for a list row (TD-09, LIST-03). The paper shadow and the draft
/// outline are drawn by the row, not baked in. Never stamped (PDF-11).
public struct ThumbnailService: Sendable {
    /// Twice the row's thumbnail, in points.
    public static let width: CGFloat = 116

    public init() {}

    public func image(for model: PageModel, isDraft: Bool) -> UIImage {
        let scale = Self.width / model.pageSize.width
        let size = CGSize(width: Self.width, height: (model.pageSize.height * scale).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = true
        // Fixed, so a thumbnail made in dark mode is the same white page (PDF-07).
        format.preferredRange = .standard
        let source = isDraft ? model.withPalerBand() : model
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            context.cgContext.interpolationQuality = .high
            context.cgContext.scaleBy(x: scale, y: scale)
            source.draw(page: 0, in: context.cgContext)
        }
    }

    /// About 15 KB, small enough to sync with the document.
    public func data(for model: PageModel, isDraft: Bool) -> Data? {
        let image = image(for: model, isDraft: isDraft)
        return image.heicData() ?? image.jpegData(compressionQuality: 0.8)
    }
}

extension PageModel {
    /// A draft's band is paler, so a row shows at a glance that its total is not final (PDF-09).
    func withPalerBand() -> PageModel {
        var copy = self
        let stone = fonts.stone
        let paler = InkColor(
            hex: UInt32(mix(stone.red)) << 16 | UInt32(mix(stone.green)) << 8 | UInt32(mix(stone.blue)))
        for index in copy.pages.indices {
            copy.pages[index].blocks = copy.pages[index].blocks.map { block in
                guard case .fill(var fill) = block, fill.role == .bandFill || fill.role == .summaryFill else {
                    return block
                }
                fill.color = paler
                return .fill(fill)
            }
        }
        return copy
    }

    private func mix(_ channel: Double) -> Int { Int(((channel * 0.45 + 0.55) * 255).rounded()) }
}
