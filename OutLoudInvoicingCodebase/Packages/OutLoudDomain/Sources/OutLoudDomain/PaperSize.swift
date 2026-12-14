import Foundation

public enum PaperSize: String, Codable, CaseIterable, Sendable {
    case letter, a4

    /// Set once at first launch from the device's region (PDF-02). Everywhere outside this list uses A4.
    public static func forRegion(of locale: Locale) -> PaperSize {
        guard let region = locale.region?.identifier else { return .a4 }
        return letterRegions.contains(region) ? .letter : .a4
    }

    private static let letterRegions: Set<String> = [
        "US", "CA", "MX", "CO", "CR", "GT", "SV", "HN", "NI", "PA", "DO", "PH",
    ]
}
