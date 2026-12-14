import CoreText
import UIKit

/// The document face (PDF-01). The font files are bundled with this package and registered
/// once per process, so the app, its previews and the tests all draw with the same face.
public enum DocumentFonts {
    private static let registered: Bool = {
        let urls = Bundle.module.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? []
        for url in urls {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        return !urls.isEmpty
    }()

    /// True when the bundled face is present. False means documents are drawn in the stand-in
    /// face, which must never reach a release build.
    public static var isDocumentFaceAvailable: Bool {
        registered && UIFont(name: DocumentStyle.standard.regularFont, size: 10) != nil
    }

    /// The face's licence, shown under Acknowledgements (SET-04).
    public static var licenceText: String {
        Bundle.module.url(forResource: "Arimo-OFL", withExtension: "txt")
            .flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? ""
    }

    /// Arial has the same letter widths as Arimo, so wrapping and page breaks do not move
    /// when the bundled face is missing.
    static func font(bold: Bool, size: CGFloat, style: DocumentStyle) -> UIFont {
        _ = registered
        if let font = UIFont(name: bold ? style.boldFont : style.regularFont, size: size) { return font }
        if let font = UIFont(name: bold ? "Arial-BoldMT" : "ArialMT", size: size) { return font }
        return bold ? .boldSystemFont(ofSize: size) : .systemFont(ofSize: size)
    }
}
