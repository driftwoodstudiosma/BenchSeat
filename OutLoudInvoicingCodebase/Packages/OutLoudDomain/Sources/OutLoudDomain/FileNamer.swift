import Foundation

/// The name of a shared PDF (SEND-05): the number with its version label, then the customer.
/// Never the type; the number's prefix already says it.
public enum FileNamer {
    public static func pdfName(number: String?, customer: String) -> String {
        let parts = [number ?? "", customer].map(clean).filter { !$0.isEmpty }
        let base = String(parts.joined(separator: " ").prefix(80)).trimmingCharacters(in: .whitespaces)
        return "\(base.isEmpty ? "Document" : base).pdf"
    }

    /// The name of a print job (SEND-07): the shared file's name without .pdf, so the printer
    /// queue reads INV-0042 Rosa Kettering.
    public static func printJobName(number: String?, customer: String) -> String {
        String(pdfName(number: number, customer: customer).dropLast(".pdf".count))
    }

    /// Letters of any language, digits, spaces, dots, hyphens and underscores stay; & becomes
    /// and; every other symbol is dropped.
    private static func clean(_ text: String) -> String {
        var allowed = CharacterSet.letters
        allowed.formUnion(.decimalDigits)
        allowed.insert(charactersIn: " .-_")
        let kept = text.replacingOccurrences(of: "&", with: "and").unicodeScalars.filter(allowed.contains)
        return String(String.UnicodeScalarView(kept))
            .split(separator: " ", omittingEmptySubsequences: true)
            .joined(separator: " ")
    }
}
