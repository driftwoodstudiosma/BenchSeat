import Foundation
import Testing

@testable import OutLoudServices

/// Writes the sample PDFs the owner opens and prints (milestone M4). Runs only when a folder
/// is named: TEST_RUNNER_SAMPLE_PDF_DIR=/path xcodebuild ... test
@Suite struct SamplePDFTests {
    @Test(.enabled(if: ProcessInfo.processInfo.environment["SAMPLE_PDF_DIR"] != nil))
    func writeSamples() throws {
        let folder = URL(fileURLWithPath: ProcessInfo.processInfo.environment["SAMPLE_PDF_DIR"] ?? "")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let renderer = PDFRendererService()
        var documents: [(String, Data)] = []
        for template in TemplateSpec.all {
            let name = template.id.capitalized
            documents.append(("\(name) invoice", renderer.render(Samples.pages(Samples.invoice(), template))))
            documents.append(
                ("\(name) estimate with tax", renderer.render(Samples.pages(Samples.estimate(), template))))
            documents.append(("\(name) 60 lines", renderer.render(Samples.pages(Samples.kitchen(60), template))))
        }
        documents.append(("Classic invoice A4", renderer.render(Samples.pages(Samples.invoice(paper: .a4)))))
        let paid = StatusStamper().stamped(renderer.render(Samples.pages(Samples.invoice())), with: .paid)
        documents.append(("Classic invoice paid", paid))
        let void = StatusStamper().stamped(renderer.render(Samples.pages(Samples.invoice())), with: .void)
        documents.append(("Classic invoice void", void))
        for (name, data) in documents {
            try data.write(to: folder.appendingPathComponent("\(name).pdf"))
        }
        // Pictures of the same pages, for a quick look without opening each PDF.
        for template in TemplateSpec.all {
            let model = Samples.pages(Samples.invoice(), template)
            try model.bitmap(page: 0, scale: 2).pngData()?.write(
                to: folder.appendingPathComponent("\(template.id).png"))
            try ThumbnailService().image(for: model, isDraft: false).pngData()?.write(
                to: folder.appendingPathComponent("\(template.id)-thumbnail.png"))
        }
        let long = Samples.pages(Samples.kitchen(60))
        try long.bitmap(page: 1, scale: 2).pngData()?.write(to: folder.appendingPathComponent("long-page-2.png"))
        try long.bitmap(page: long.pages.count - 1, scale: 2).pngData()?.write(
            to: folder.appendingPathComponent("long-last-page.png"))
        try Samples.pages(Samples.estimate(provisional: true)).bitmap(page: 0, scale: 2).pngData()?.write(
            to: folder.appendingPathComponent("estimate-preview.png"))
    }
}
