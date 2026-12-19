import Foundation
import OutLoudDomain
import Testing
import UIKit

@testable import OutLoudServices

/// Pictures of whole pages, compared with the ones kept in Snapshots/. A change to the layout
/// shows up here even when every measured rule still holds.
///
/// To accept a deliberate change, record again and look at the new pictures before keeping them:
/// TEST_RUNNER_RECORD_SNAPSHOTS=1 xcodebuild -scheme OutLoudServices -destination '...' test
@Suite("Page snapshots", .enabled(if: Snapshot.folderIsReadable))
struct SnapshotTests {
    static let cases: [(name: String, input: LayoutInput, template: TemplateSpec)] = [
        ("classic-invoice", Samples.invoice(), .classic),
        ("classic-estimate-tax", Samples.estimate(), .classic),
        ("classic-preview", Samples.estimate(provisional: true), .classic),
        ("classic-a4", Samples.invoice(paper: .a4), .classic),
        ("classic-minimal", SnapshotTests.minimal, .classic),
        ("classic-every-field", SnapshotTests.everyField, .classic),
        ("classic-hostile", SnapshotTests.hostile, .classic),
        ("classic-60-lines", Samples.kitchen(60), .classic),
        ("compact-invoice", Samples.invoice(), .compact),
        ("compact-estimate-tax", Samples.estimate(), .compact),
        ("compact-60-lines", Samples.kitchen(60), .compact),
        ("statement-invoice", Samples.invoice(), .statement),
        ("statement-quote-tax", Samples.estimate(term: .quote), .statement),
        ("statement-on-receipt", Samples.invoice(due: .onReceipt), .statement),
        ("classic-unfinished", SnapshotTests.unfinished, .classic),
        ("compact-unfinished", SnapshotTests.unfinished, .compact),
        ("classic-longest-number", SnapshotTests.longestNumber, .classic),
        ("classic-three-decimal-rate", SnapshotTests.threeDecimalRate, .classic),
        ("compact-three-decimal-rate", SnapshotTests.threeDecimalRate, .compact),
        ("classic-buddhist-calendar", SnapshotTests.buddhistCalendar, .classic),
        ("classic-other-scripts", RoundCTests.otherScripts, .classic),
        ("classic-largest-pesos", RoundCTests.largestPesos, .classic),
        ("compact-largest-pesos", RoundCTests.largestPesos, .compact),
    ]

    /// A device set to the Buddhist calendar still prints Dec 8, 2026, never 2569 (D4).
    static var buddhistCalendar: LayoutInput {
        var input = Samples.invoice()
        input.locale = Locale(identifier: "en_US@calendar=buddhist")
        return input
    }

    /// A rate keeps the decimals it was typed with, so 100 ft × $0.125 reads beside $12.50.
    static var threeDecimalRate: LayoutInput {
        Samples.invoice(
            lines: [
                LineValues(
                    description: "Trim molding", category: .materials, unit: .feet, quantity: 100,
                    price: Decimal(string: "0.125")),
                LineValues(description: "Rebuild 3 treads", unit: .hours, quantity: 6, price: 85),
            ])
    }

    /// The longest number the rules allow (NUM-03, NUM-04): six letters, seven digits and a
    /// two-digit version, on the header, the total band and the continuation header.
    static var longestNumber: LayoutInput {
        var input = Samples.kitchen(30)
        input.number = DocumentNumber(prefix: "ABCDEF", value: 9_999_999, version: 12)
        return input
    }

    /// PDF-04: no price, no quantity, neither, no description, and a typed 0.
    static var unfinished: LayoutInput {
        Samples.invoice(
            lines: [
                LineValues(description: "Rebuild 3 treads", unit: .hours, quantity: 6, price: 85),
                LineValues(description: "Sand and refinish", unit: .hours, quantity: 2, price: nil),
                LineValues(description: "Haul away old treads", unit: .hours, quantity: nil, price: 85),
                LineValues(description: "Touch-up paint", category: .materials, unit: .each),
                LineValues(
                    description: "", category: .materials, unit: .each, quantity: 4, price: Decimal(string: "62.50")),
                LineValues(description: "Site cleanup", category: .other, unit: .flat, price: 0),
            ])
    }

    static var minimal: LayoutInput {
        Samples.invoice(
            lines: [Samples.stairLines[0]], notes: "", customer: CustomerBlock(name: "Rosa Kettering"), job: "",
            source: nil, company: .init(name: "Brindle Falls Woodworks"), logo: nil)
    }

    static var everyField: LayoutInput {
        var company = Samples.company
        company.idNumber2 = "42-5550134"
        return Samples.invoice(
            lines: Samples.tileLines, taxRate: Decimal(string: "6.625"),
            customer: .init(
                name: "Rosa Kettering", address: "803 Sorrel Ct\nBrindle Falls, IA 51734", phone: "(515) 555-0147",
                email: "rosa@kettering.example"),
            company: company, logo: Samples.logo(wide: true))
    }

    static var hostile: LayoutInput {
        Samples.invoice(
            lines: [
                LineValues(description: "Deck boards 🌲🔨 (cedar)", unit: .each, quantity: 40, price: 12),
                LineValues(description: String(repeating: "W", count: 180), unit: .flat, price: 75),
                LineValues(description: "תיקון מדרגות אחוריות", unit: .hours, quantity: 3, price: 85),
                LineValues(
                    description: String(repeating: "Remove, haul and replace rotted sill plate. ", count: 7),
                    unit: .flat, price: Decimal(string: "12345.67")),
            ],
            customer: .init(name: "رزا كترينغ", address: "803 Sorrel Ct"))
    }

    @Test("Every page matches its picture", arguments: cases.map(\.name))
    func page(name: String) throws {
        let entry = try #require(Self.cases.first { $0.name == name })
        let model = Samples.pages(entry.input, entry.template)
        // First, second and last page cover the header, a continuation and the totals.
        let indexes = Set([0, min(1, model.pages.count - 1), model.pages.count - 1]).sorted()
        for index in indexes {
            let suffix = model.pages.count > 1 ? "-page\(index + 1)" : ""
            try Snapshot.check(model.bitmap(page: index), named: name + suffix)
        }
    }

    @Test("A page stays readable in grayscale")
    func grayscale() throws {
        // The band is the only tint. Its gray must stay clearly lighter than the ink on it
        // and visibly darker than the paper (PDF-09).
        let stone = DocumentStyle.standard.stone
        let ink = DocumentStyle.standard.ink
        func luminance(_ color: InkColor) -> Double {
            func linear(_ value: Double) -> Double {
                value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear(color.red) + 0.7152 * linear(color.green) + 0.0722 * linear(color.blue)
        }
        let contrast = (luminance(stone) + 0.05) / (luminance(ink) + 0.05)
        #expect(contrast >= 7)
        #expect(luminance(stone) < 0.9)
    }
}

enum Snapshot {
    static let folder = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "Snapshots")

    /// False where the checkout is not mounted, such as a physical device.
    static var folderIsReadable: Bool { FileManager.default.fileExists(atPath: folder.path) }

    static var isRecording: Bool { ProcessInfo.processInfo.environment["RECORD_SNAPSHOTS"] != nil }

    struct Mismatch: Error, CustomStringConvertible {
        var description: String
    }

    /// The first page of a PDF, drawn at the same scale as a page model's bitmap.
    static func firstPage(of pdf: Data) throws -> UIImage {
        guard let provider = CGDataProvider(data: pdf as CFData), let document = CGPDFDocument(provider),
            let page = document.page(at: 1)
        else { throw Mismatch(description: "not a PDF") }
        let box = page.getBoxRect(.mediaBox)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: box.size, format: format).image { context in
            UIColor.white.setFill()
            context.fill(box)
            context.cgContext.translateBy(x: 0, y: box.height)
            context.cgContext.scaleBy(x: 1, y: -1)
            context.cgContext.drawPDFPage(page)
        }
    }

    static func check(_ image: UIImage, named name: String) throws {
        let url = folder.appending(path: "\(name).png")
        guard let png = image.pngData() else { throw Mismatch(description: "\(name): could not encode the page") }
        if isRecording || !FileManager.default.fileExists(atPath: url.path) {
            try png.write(to: url)
            if !isRecording { Issue.record("\(name): no picture was kept yet. One was recorded; run again.") }
            return
        }
        guard let reference = UIImage(contentsOfFile: url.path) else {
            throw Mismatch(description: "\(name): the kept picture cannot be read")
        }
        let (expected, actual) = (pixels(reference), pixels(image))
        guard expected.width == actual.width, expected.height == actual.height else {
            Issue.record("\(name): the page size changed")
            return
        }
        // A small allowance for antialiasing differences between runs; a moved line of text
        // changes far more pixels than this.
        var different = 0
        for index in stride(from: 0, to: expected.bytes.count, by: 4) {
            let delta =
                abs(Int(expected.bytes[index]) - Int(actual.bytes[index]))
                + abs(Int(expected.bytes[index + 1]) - Int(actual.bytes[index + 1]))
                + abs(Int(expected.bytes[index + 2]) - Int(actual.bytes[index + 2]))
            if delta > 48 { different += 1 }
        }
        let allowed = expected.width * expected.height / 2000
        if different > allowed {
            let failed = folder.appending(path: "\(name).failed.png")
            try? png.write(to: failed)
            Issue.record("\(name): \(different) pixels differ (allowed \(allowed)). See \(failed.lastPathComponent).")
        }
    }

    private static func pixels(_ image: UIImage) -> (bytes: [UInt8], width: Int, height: Int) {
        guard let source = image.cgImage else { return ([], 0, 0) }
        let (width, height) = (source.width, source.height)
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
            context?.draw(source, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return (bytes, width, height)
    }
}
