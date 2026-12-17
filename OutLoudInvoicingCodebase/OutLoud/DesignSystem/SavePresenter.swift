import SwiftUI
import UniformTypeIdentifiers

/// The system's own save screen (SEND-15), presented the way iOS presents it. No message
/// follows a save; one that fails asks the question Share asks (ERR-05).
struct SavePresenter: ViewModifier {
    @Environment(AppModel.self) private var app
    @State private var isPresented = false

    func body(content: Content) -> some View {
        content
            .onChange(of: app.saveItem?.id) { _, id in isPresented = id != nil }
            .fileExporter(
                isPresented: $isPresented, document: app.saveItem.map { PDFFile(data: $0.data) },
                contentTypes: [.pdf], defaultFilename: app.saveItem?.name
            ) { result in
                if case .failure = result, let id = app.saveItem?.documentID {
                    app.pdfFailure = PDFFailure(documentID: id, action: .save)
                }
                app.saveItem = nil
            } onCancellation: {
                app.saveItem = nil
            }
    }
}

/// Finished PDF bytes, written exactly as they are.
nonisolated private struct PDFFile: FileDocument {
    static let readableContentTypes: [UTType] = [.pdf]
    let data: Data

    init(data: Data) { self.data = data }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
