import Foundation
import OutLoudDomain
import PDFKit
import Testing
import UIKit

@testable import OutLoudServices

@Suite("Logo processing and diagnostics")
struct LogoAndDiagnosticsTests {
    /// A picture with enough detail that its size on disk is realistic.
    private func photo(_ width: Int, _ height: Int, opaque: Bool = true) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = opaque
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
            if opaque {
                UIColor(red: 0.95, green: 0.94, blue: 0.9, alpha: 1).setFill()
                context.fill(CGRect(x: 0, y: 0, width: width, height: height))
            }
            for index in 0..<60 {
                UIColor(hue: CGFloat(index) / 60, saturation: 0.6, brightness: 0.7, alpha: 1).setFill()
                let side = CGFloat(min(width, height)) / 6
                context.cgContext.fillEllipse(
                    in: CGRect(
                        x: CGFloat(index * 137 % width), y: CGFloat(index * 89 % height), width: side, height: side))
            }
        }
    }

    private func pixelSize(_ data: Data) -> CGSize {
        let image = UIImage(data: data)!.cgImage!
        return CGSize(width: image.width, height: image.height)
    }

    private func isPNG(_ data: Data) -> Bool { data.starts(with: [0x89, 0x50, 0x4E, 0x47]) }

    @Test("PROF-04: a 4000 × 3000 photo is saved no larger than 1000 pixels and under 300 KB, square or wide")
    func largePhoto() throws {
        let source = try LogoProcessor.load(photo(4000, 3000).jpegData(compressionQuality: 0.9)!)
        #expect(max(source.width, source.height) <= 2000)
        for shape in LogoShape.allCases {
            let data = try #require(LogoProcessor.cropped(source, shape: shape, placement: .fitted))
            let size = pixelSize(data)
            #expect(max(size.width, size.height) <= 1000)
            #expect(abs(size.width / size.height - shape.aspect) < 0.02)
            #expect(data.count <= 300_000)
        }
    }

    @Test("PROF-04: an image that fills the frame is saved as JPEG; one that leaves a gap, as PNG")
    func formatFollowsCoverage() throws {
        let source = try LogoProcessor.load(photo(1200, 400).pngData()!)
        let filled = try #require(LogoProcessor.cropped(source, shape: .wide, placement: .fitted))
        #expect(!isPNG(filled))
        // A wide logo in the square frame: transparent above and below.
        let gapped = try #require(LogoProcessor.cropped(source, shape: .square, placement: .fitted))
        #expect(isPNG(gapped))
        let image = UIImage(data: gapped)!.cgImage!
        #expect(image.hasAlpha)
    }

    @Test("PROF-04: a transparent PNG keeps its transparency")
    func transparency() throws {
        let source = try LogoProcessor.load(photo(600, 600, opaque: false).pngData()!)
        let data = try #require(LogoProcessor.cropped(source, shape: .square, placement: .fitted))
        #expect(isPNG(data))
    }

    @Test("PROF-04: the first page of a PDF opens as an image")
    func pdf() throws {
        let page = CGRect(x: 0, y: 0, width: 300, height: 100)
        let data = UIGraphicsPDFRenderer(bounds: page).pdfData { context in
            context.beginPage()
            UIColor.black.setFill()
            context.fill(CGRect(x: 20, y: 20, width: 260, height: 60))
        }
        let image = try LogoProcessor.load(data)
        #expect(image.width == 1000)
        #expect(image.height == 333)
    }

    @Test("PROF-04: a PDF page saved turned opens the way a viewer shows it")
    func turnedPDF() throws {
        let page = CGRect(x: 0, y: 0, width: 300, height: 100)
        let flat = UIGraphicsPDFRenderer(bounds: page).pdfData { context in
            context.beginPage()
            UIColor.black.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 60, height: 100))
        }
        let document = try #require(PDFDocument(data: flat))
        document.page(at: 0)?.rotation = 90
        let data = try #require(document.dataRepresentation())
        let image = try LogoProcessor.load(data)
        #expect(image.width == 333)
        #expect(image.height == 1000)
        // The black band on the page's left runs along the top once turned clockwise.
        let pixels = try #require(image.dataProvider?.data as Data?)
        let row = image.bytesPerRow
        let alphaFirst = image.alphaInfo == .premultipliedFirst || image.alphaInfo == .first
        // Ink: opaque and black. The page around the band is transparent.
        func dark(_ x: Int, _ y: Int) -> Bool {
            let start = y * row + x * 4
            let alpha = pixels[start + (alphaFirst ? 0 : 3)]
            let i = start + (alphaFirst ? 1 : 0)
            return alpha > 200 && pixels[i] < 60 && pixels[i + 1] < 60 && pixels[i + 2] < 60
        }
        #expect(dark(166, 20))
        #expect(!dark(166, 900))
    }

    @Test("ERR-04: SVG and damaged files are refused")
    func unreadable() {
        let svg = Data("<svg xmlns=\"http://www.w3.org/2000/svg\"><rect width=\"10\" height=\"10\"/></svg>".utf8)
        #expect(throws: LogoProcessor.Failure.unreadable) { try LogoProcessor.load(svg) }
        #expect(throws: LogoProcessor.Failure.unreadable) { try LogoProcessor.load(Data([0xFF, 0xD8, 0x00, 0x01])) }
    }

    @Test("The cropper and the saved file place the image the same way")
    func placement() {
        let frame = CGSize(width: 300, height: 300)
        let fitted = LogoPlacement.fitted.imageRect(imageSize: CGSize(width: 1200, height: 400), in: frame)
        #expect(fitted == CGRect(x: 0, y: 100, width: 300, height: 100))
        let moved = LogoPlacement(zoom: 2, offset: CGSize(width: 0.1, height: 0))
            .imageRect(imageSize: CGSize(width: 1200, height: 400), in: frame)
        #expect(moved == CGRect(x: -120, y: 50, width: 600, height: 200))
        let lost = LogoPlacement(zoom: 9, offset: CGSize(width: 40, height: -40))
            .clamped(imageSize: CGSize(width: 400, height: 400), in: frame)
        #expect(lost.zoom == 6)
        #expect(lost.offset.width == 3.25)
        #expect(lost.offset.height == -3.25)
    }

    @Test("SET-04: the diagnostics file lists versions and counts")
    func diagnostics() {
        let report = DiagnosticsReport(
            appVersion: "2.0", build: "1", system: "iOS 26.0", deviceModel: "iPhone", storage: "Only on this device",
            counts: [.draft: 2, .unpaid: 1],
            logLines: ["2026-12-12T10:00:00Z [store] Store operation failed: StoreError"],
            date: Date(timeIntervalSince1970: 1_796_000_000))
        let text = report.text
        #expect(text.contains("App: 2.0 (1)"))
        #expect(text.contains("  draft: 2"))
        #expect(text.contains("  paid: 0"))
        #expect(text.contains("Store operation failed: StoreError"))
    }

    @Test("R1, R3: with no store the report still writes, and carries why the store did not open")
    func withoutAStore() {
        let report = DiagnosticsReport(
            appVersion: "2.0.0", build: "1", system: "iOS 27.0", deviceModel: "iPhone", storage: "Only on this device",
            counts: nil, storeFailure: "CocoaError NSCocoaErrorDomain 259", logLines: [],
            date: Samples.day(2026, 12, 12))
        #expect(report.text.contains("Store: did not open (CocoaError NSCocoaErrorDomain 259)"))
        #expect(report.text.contains("(not read: the store did not open)"))
        #expect(!report.text.contains("Rosa") && !report.text.contains("Brindle"))
    }
}
