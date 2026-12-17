import Foundation

/// Spots an ID number written like a US Social Security number (PROF-02), so Company can point out
/// that it prints on every document. Only the shape is looked at; nothing is blocked or kept.
public enum SocialSecurityNumber {
    /// Nine digits as 3-2-4 with hyphens or spaces, or nine digits with no separators. An EIN
    /// (00-0000000) has another shape.
    public static func hasItsShape(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.wholeMatch(of: /[0-9]{9}|[0-9]{3}[- ][0-9]{2}[- ][0-9]{4}/) != nil
    }
}
