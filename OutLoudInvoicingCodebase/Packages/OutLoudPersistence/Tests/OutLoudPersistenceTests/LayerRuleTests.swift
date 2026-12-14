import Foundation
import Testing

/// The compiler stops a package importing another package it does not declare, but it cannot stop
/// a system framework import. These tests close that gap for the layer rules in Technical Design 2.1.
@Suite("Layer rules")
struct LayerRuleTests {
    @Test("Persistence never imports SwiftUI or UIKit", .enabled(if: SourceImports.sourcesAreReadable))
    func imports() throws {
        let imports = try SourceImports.all()
        #expect(imports.isDisjoint(with: ["SwiftUI", "UIKit"]), "Found: \(imports.sorted())")
    }
}

enum SourceImports {
    private static let sources = URL(filePath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appending(path: "Sources/OutLoudPersistence")

    /// False when tests run somewhere the checkout is not mounted, such as a physical device.
    static var sourcesAreReadable: Bool {
        FileManager.default.isReadableFile(atPath: sources.path)
    }

    static func all() throws -> Set<String> {
        let pattern = /^\s*(?:@\w+\s+)*(?:public\s+|internal\s+|package\s+)?import\s+(?:\w+\s+)?(\w+)/
        var found: Set<String> = []
        let files = FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil)
        while let url = files?.nextObject() as? URL {
            guard url.pathExtension == "swift" else { continue }
            for line in try String(contentsOf: url, encoding: .utf8).split(separator: "\n") {
                if let match = line.firstMatch(of: pattern) { found.insert(String(match.1)) }
            }
        }
        return found
    }
}
