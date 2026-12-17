import Foundation
import OutLoudDomain
import SwiftData

/// The user's one choice about iCloud (SYNC-05). A device setting, never synced.
public enum SyncMode: String, Sendable {
    case iCloud, deviceOnly
}

public enum StoreFactory {
    /// Both modes use this one file, so switching never hides or duplicates documents (TD-07).
    public static var storeURL: URL {
        URL.applicationSupportDirectory.appending(path: "OutLoud.store")
    }

    /// `cloudContainer` is the iCloud container identifier; `.iCloud` without one is a programming
    /// error surfaced as `StoreError.missingCloudContainer`, never a silent device-only store.
    public static func make(
        mode: SyncMode, cloudContainer: String? = nil, inMemory: Bool = false, url: URL? = nil
    ) throws -> ModelContainer {
        let schema = Schema(versionedSchema: SchemaV1.self)
        let configuration: ModelConfiguration
        if inMemory {
            configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        } else {
            let database: ModelConfiguration.CloudKitDatabase
            switch mode {
            case .deviceOnly: database = .none
            case .iCloud:
                guard let cloudContainer else { throw StoreError.missingCloudContainer }
                database = .private(cloudContainer)
            }
            let storeURL = url ?? Self.storeURL
            try FileManager.default.createDirectory(
                at: storeURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            configuration = ModelConfiguration(schema: schema, url: storeURL, cloudKitDatabase: database)
        }
        return try ModelContainer(for: schema, migrationPlan: OutLoudMigrationPlan.self, configurations: configuration)
    }
}

public enum StoreError: Error, Equatable {
    case missingCloudContainer
    case documentNotFound(UUID)
    case notAllowed(Transition, DocumentState)
    case validationFailed(DocumentIssues)
    /// Another finalize took the number between preview and confirm; lay the document out again.
    case numberChanged(expected: Int, next: Int)
    /// The document or the settings changed after its page was drawn; lay it out again.
    case planOutOfDate
    case notADuplicateNumber
    case undoNoLongerPossible
    /// A version draft whose original can no longer have a new version (LIFE-08).
    case cannotRestore(RestoreRefusal)
}

/// Why a discarded version draft stays in Recently Deleted. Each names the original's number.
public enum RestoreRefusal: Equatable, Sendable {
    /// The original has another version draft open.
    case originalHasNewVersion(String)
    case originalVoided(String)
    /// A later version of the original was finalized meanwhile.
    case originalReplaced(String)
    /// The original is in Recently Deleted too: it comes back first.
    case originalDeleted(String)
    case originalUnavailable(String)
}
