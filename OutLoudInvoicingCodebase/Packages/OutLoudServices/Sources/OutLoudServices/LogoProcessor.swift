import CoreGraphics
import Foundation
import ImageIO
import UIKit
import UniformTypeIdentifiers

/// The two frames a logo is cropped to (PROF-04). Both print at the same height.
public enum LogoShape: String, CaseIterable, Sendable {
    case square, wide

    /// Width over height.
    public var aspect: CGFloat { self == .wide ? 3 : 1 }
}

/// Where the user left the image in the cropper's frame.
public struct LogoPlacement: Equatable, Sendable {
    /// 1 is the whole image fitted inside the frame.
    public var zoom: CGFloat
    /// How far the image's middle is from the frame's middle, as fractions of the frame's width and height.
    public var offset: CGSize

    public static let fitted = LogoPlacement(zoom: 1, offset: .zero)
    public static let zoomRange: ClosedRange<CGFloat> = 0.5...6

    public init(zoom: CGFloat, offset: CGSize) {
        self.zoom = zoom
        self.offset = offset
    }

    /// The image's rectangle in a frame of any size: the cropper draws with it in points and
    /// the processor in pixels, so what is saved is what was shown.
    public func imageRect(imageSize: CGSize, in frame: CGSize) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0 else { return .zero }
        let fit = min(frame.width / imageSize.width, frame.height / imageSize.height) * zoom
        let size = CGSize(width: imageSize.width * fit, height: imageSize.height * fit)
        return CGRect(
            x: (frame.width - size.width) / 2 + offset.width * frame.width,
            y: (frame.height - size.height) / 2 + offset.height * frame.height,
            width: size.width, height: size.height)
    }

    /// Keeps at least a quarter of the frame's width and height over the image, so it cannot be lost off the edge.
    public func clamped(imageSize: CGSize, in frame: CGSize) -> LogoPlacement {
        var copy = self
        copy.zoom = min(max(zoom, Self.zoomRange.lowerBound), Self.zoomRange.upperBound)
        copy.offset = .zero
        let centered = copy.imageRect(imageSize: imageSize, in: frame)
        let limitX = (centered.width / 2 + frame.width / 4) / frame.width
        let limitY = (centered.height / 2 + frame.height / 4) / frame.height
        copy.offset = CGSize(
            width: min(max(offset.width, -limitX), limitX), height: min(max(offset.height, -limitY), limitY))
        return copy
    }
}

/// Reads a chosen logo file and saves the cropped result at one standard size (PROF-04, TD 7.6).
public enum LogoProcessor {
    public enum Failure: Error, Equatable {
        /// Not an image the app can read: damaged, or a format such as SVG (ERR-04).
        case unreadable
    }

    public static let maxPixels: CGFloat = 1000
    public static let maxBytes = 300_000

    /// JPEG, PNG, HEIC, or the first page of a PDF, no larger than 2000 pixels on its long side.
    public static func load(_ data: Data) throws -> CGImage {
        if data.starts(with: Data("%PDF".utf8)) { return try firstPage(ofPDF: data) }
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
            let type = CGImageSourceGetType(source).flatMap({ UTType($0 as String) }),
            [UTType.jpeg, .png, .heic, .heif].contains(where: { type.conforms(to: $0) })
        else { throw Failure.unreadable }
        // Downsampled while decoding, so a 48-megapixel photo is never held at full size.
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 2000,
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            throw Failure.unreadable
        }
        return image
    }

    private static func firstPage(ofPDF data: Data) throws -> CGImage {
        guard let provider = CGDataProvider(data: data as CFData), let document = CGPDFDocument(provider),
            let page = document.page(at: 1)
        else { throw Failure.unreadable }
        let box = page.getBoxRect(.cropBox)
        guard box.width > 0, box.height > 0 else { throw Failure.unreadable }
        // A page saved turned (its /Rotate) is drawn the way a PDF viewer shows it (PROF-04).
        let angle = ((Int(page.rotationAngle) % 360) + 360) % 360
        let (w, h) = (box.width, box.height)
        let turn: CGAffineTransform =
            switch angle {
            case 90: CGAffineTransform(a: 0, b: -1, c: 1, d: 0, tx: 0, ty: w)
            case 180: CGAffineTransform(a: -1, b: 0, c: 0, d: -1, tx: w, ty: h)
            case 270: CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: h, ty: 0)
            default: .identity
            }
        let shown = angle == 90 || angle == 270 ? CGSize(width: h, height: w) : CGSize(width: w, height: h)
        let scale = maxPixels / max(shown.width, shown.height)
        let size = CGSize(width: (shown.width * scale).rounded(), height: (shown.height * scale).rounded())
        guard let context = bitmap(size) else { throw Failure.unreadable }
        context.scaleBy(x: scale, y: scale)
        context.concatenate(turn)
        context.translateBy(x: -box.minX, y: -box.minY)
        context.drawPDFPage(page)
        guard let image = context.makeImage() else { throw Failure.unreadable }
        return image
    }

    /// The saved logo: the frame's content, transparent where the image does not reach. PNG
    /// when anything is transparent, otherwise JPEG; never over 1000 pixels or 300 KB.
    public static func cropped(_ image: CGImage, shape: LogoShape, placement: LogoPlacement) -> Data? {
        let imageSize = CGSize(width: image.width, height: image.height)
        // No larger than the source can fill sharply.
        let unit = CGSize(width: shape.aspect, height: 1)
        let fit = min(unit.width / imageSize.width, unit.height / imageSize.height) * placement.zoom
        var width = min(maxPixels, (shape.aspect / fit).rounded(.up))
        width = max(width, min(maxPixels, 300))
        let covers = placement.imageRect(imageSize: imageSize, in: unit).insetBy(dx: -0.0005, dy: -0.0005)
            .contains(CGRect(origin: .zero, size: unit))
        let opaque = covers && !image.hasAlpha

        var quality: CGFloat = 0.85
        while width >= 100 {
            let frame = CGSize(width: width.rounded(), height: (width / shape.aspect).rounded())
            guard let context = bitmap(frame) else { return nil }
            context.interpolationQuality = .high
            let rect = placement.imageRect(imageSize: imageSize, in: frame)
            // Core Graphics counts y from the bottom; the placement counts from the top.
            context.draw(
                image, in: CGRect(x: rect.minX, y: frame.height - rect.maxY, width: rect.width, height: rect.height))
            guard let result = context.makeImage() else { return nil }
            let picture = UIImage(cgImage: result)
            if opaque {
                while quality >= 0.4 {
                    if let data = picture.jpegData(compressionQuality: quality), data.count <= maxBytes { return data }
                    quality -= 0.15
                }
                quality = 0.7
            } else if let data = picture.pngData(), data.count <= maxBytes {
                return data
            }
            width *= 0.8
        }
        return nil
    }

    private static func bitmap(_ size: CGSize) -> CGContext? {
        CGContext(
            data: nil, width: max(1, Int(size.width)), height: max(1, Int(size.height)), bitsPerComponent: 8,
            bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    }
}

extension CGImage {
    var hasAlpha: Bool {
        switch alphaInfo {
        case .none, .noneSkipFirst, .noneSkipLast: false
        default: true
        }
    }
}
