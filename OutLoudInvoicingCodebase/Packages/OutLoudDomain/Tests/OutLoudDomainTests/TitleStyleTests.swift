import Foundation
import Testing

/// What you tap or what names a screen is title-style; what you read is sentence-style (Styling Guidelines
/// section 3). The app's labels live outside this package, so these tests read the String Catalog and the
/// app's sources from the checkout, as the layer rule tests do. A catalog entry is a label when its comment
/// starts with "Title-style" (Technical Design 18.7).
@Suite("Title-style labels")
struct TitleStyleTests {
    @Test(
        "The rule itself",
        arguments: [
            ("Start Invoice from Estimate", true), ("Replace with New Version", true), ("Describe the Job", true),
            ("Estimate or Quote", true), ("Mark Open Again", true), ("Remind If No Customer", true),
            ("Estimates Valid For", true), ("Couldn't Prepare the PDF", true), ("+%lld Currencies", true),
            ("Use %@ and Finalize", true), ("Reset to %@", true), ("Add Another Line", true),
            ("Choose from Contacts", true),
            ("Mark paid", false), ("Start Invoice From Estimate", false), ("the Lines", false),
            ("Estimates valid for", false), ("Describe The Job", false),
        ])
    func rule(label: String, passes: Bool) {
        #expect(TitleStyle.problem(in: label) == nil ? passes : !passes, "\(label)")
    }

    @Test("Catalog labels are title-style", .enabled(if: AppSources.readable))
    func catalog() throws {
        let labels = try AppSources.catalogLabels()
        #expect(labels.count > 50)
        for label in labels {
            #expect(TitleStyle.problem(in: label) == nil, "\(label): \(TitleStyle.problem(in: label) ?? "")")
        }
    }

    @Test("Labels written in the views are title-style", .enabled(if: AppSources.readable))
    func views() throws {
        for (file, label) in try AppSources.viewLabels() {
            #expect(TitleStyle.problem(in: label) == nil, "\(file): \(label)")
        }
    }
}

enum TitleStyle {
    static let minor: Set<String> = [
        "a", "an", "the", "and", "or", "but", "nor", "to", "of", "from", "with", "in", "on", "at", "by", "for", "as",
        "per",
    ]

    /// Proper names that start lowercase keep their own capitals in either style.
    static let ownCapitals: Set<String> = ["iCloud", "iPhone", "iPad"]

    /// Nil when the label is title-style; otherwise the word that breaks the rule.
    static func problem(in label: String) -> String? {
        let words = label.replacing(/\\\([^)]*\)/, with: "%@").split(separator: " ").map(String.init)
            .filter { word in word.contains { $0.isLetter } || word.contains("%") }
        for (index, word) in words.enumerated() {
            guard !word.contains("%"), let first = word.first(where: \.isLetter) else { continue }
            let bare = word.lowercased().filter(\.isLetter)
            let edge = index == 0 || index == words.count - 1
            if !edge, minor.contains(bare) {
                if first.isUppercase { return word }
            } else if !first.isUppercase, !ownCapitals.contains(word.filter(\.isLetter)) {
                return word
            }
        }
        return nil
    }
}

enum AppSources {
    private static let codebase = URL(filePath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()
    private static let app = codebase.appending(path: "OutLoud")

    static var readable: Bool { FileManager.default.isReadableFile(atPath: app.path) }

    static func catalogLabels() throws -> [String] {
        let data = try Data(contentsOf: app.appending(path: "Resources/Localizable.xcstrings"))
        let root = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let strings = root?["strings"] as? [String: [String: Any]] ?? [:]
        return strings.compactMap { key, entry in
            (entry["comment"] as? String)?.hasPrefix("Title-style") == true ? key : nil
        }
    }

    /// The first string literal given to a control or a title, wherever a view states it directly.
    static func viewLabels() throws -> [(String, String)] {
        let pattern =
            /\b(?:Button|Label|Toggle|LabeledContent|Section|Picker|navigationTitle|settingsScreen|row)\((?:String\(localized: )?"([^"]+)"/
        var found: [(String, String)] = []
        let files = FileManager.default.enumerator(at: app, includingPropertiesForKeys: nil)
        while let url = files?.nextObject() as? URL {
            guard url.pathExtension == "swift" else { continue }
            for match in try String(contentsOf: url, encoding: .utf8).matches(of: pattern) {
                found.append((url.lastPathComponent, String(match.1)))
            }
        }
        return found
    }
}
