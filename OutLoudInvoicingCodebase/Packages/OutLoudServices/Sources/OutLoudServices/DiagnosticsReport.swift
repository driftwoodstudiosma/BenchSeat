import Foundation
import OSLog
import OutLoudDomain

/// The text file behind Share diagnostics (SET-04, TD 13.3). It holds counts and versions,
/// and nothing from any document: no names, addresses, amounts or line text.
public struct DiagnosticsReport: Sendable {
    public var appVersion: String
    public var build: String
    public var system: String
    public var deviceModel: String
    public var storage: String
    /// nil when the store did not open, so there is nothing to count.
    public var counts: [DocumentState: Int]?
    /// Why the store did not open: the error's type, domain and code, never anything of the user's.
    public var storeFailure: String?
    public var logLines: [String]
    public var date: Date

    public init(
        appVersion: String, build: String, system: String, deviceModel: String, storage: String,
        counts: [DocumentState: Int]?, storeFailure: String? = nil, logLines: [String], date: Date
    ) {
        self.appVersion = appVersion
        self.build = build
        self.system = system
        self.deviceModel = deviceModel
        self.storage = storage
        self.counts = counts
        self.storeFailure = storeFailure
        self.logLines = logLines
        self.date = date
    }

    /// Plain English on purpose: it is read by the developer, not shown in the app.
    public var text: String {
        var lines = [
            "Out Loud Invoicing diagnostics",
            "Made: \(date.formatted(.iso8601))",
            "App: \(appVersion) (\(build))",
            "System: \(system)",
            "Device: \(deviceModel)",
            "Storage: \(storage)",
        ]
        if let storeFailure { lines.append("Store: did not open (\(storeFailure))") }
        lines.append("")
        lines.append("Documents by state")
        if let counts {
            for state in DocumentState.allCases {
                lines.append("  \(state.rawValue): \(counts[state, default: 0])")
            }
        } else {
            lines.append("  (not read: the store did not open)")
        }
        lines.append("")
        lines.append("Recent log entries")
        lines.append(contentsOf: logLines.isEmpty ? ["  (none)"] : logLines.map { "  " + $0 })
        return lines.joined(separator: "\n") + "\n"
    }

    /// The app's own entries from this run, newest last. The app logs error types only, never
    /// document content, and the system redacts anything not marked public.
    public static func recentLogLines(subsystem: String, limit: Int = 200) -> [String] {
        guard let store = try? OSLogStore(scope: .currentProcessIdentifier),
            let entries = try? store.getEntries(
                at: store.position(timeIntervalSinceLatestBoot: 0),
                matching: NSPredicate(format: "subsystem == %@", subsystem))
        else { return [] }
        let lines = entries.compactMap { entry -> String? in
            guard let entry = entry as? OSLogEntryLog else { return nil }
            return "\(entry.date.formatted(.iso8601)) [\(entry.category)] \(entry.composedMessage)"
        }
        return Array(lines.suffix(limit))
    }
}
