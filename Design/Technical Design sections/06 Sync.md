## 6. Sync

### 6.1 How sync works

SwiftData mirrors the store to the user's private CloudKit database through NSPersistentCloudKitContainer under the hood. The app does no manual CloudKit record handling.

> **TD-07 · Sync on by default, one-time choice, switchable without restart**
>
> **Decision:** Following Apple's iCloud guidance, the app syncs automatically by default. At first launch, if an iCloud account is available, the user chooses once between Use iCloud and Only on this device (SYNC-05). The choice is stored per device and can be changed in Settings. Both modes use the same store file; switching rebuilds the ModelContainer with or without the CloudKit configuration while the app is running.
>
> **Why:** Apple recommends that iCloud just works, and that any choice be offered once, simply, for all data. v1's switch failed because it needed a restart; rebuilding the container in place removes that. One store file means no data is hidden or lost when the mode or the account changes.

```swift
enum SyncMode: String { case iCloud, deviceOnly }      // stored in UserDefaults (device setting)

enum StoreFactory {
    static let storeURL = URL.applicationSupportDirectory.appending(path: "OutLoud.store")

    static func make(mode: SyncMode, inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(versionedSchema: SchemaV1.self)
        let config: ModelConfiguration
        if inMemory {
            config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true,
                                        cloudKitDatabase: .none)
        } else {
            config = ModelConfiguration(schema: schema, url: storeURL,
                cloudKitDatabase: mode == .iCloud
                    ? .private("iCloud.com.<company>.outloud") : .none)
        }
        return try ModelContainer(for: schema, migrationPlan: OutLoudMigrationPlan.self,
                                  configurations: config)
    }
}

@Observable @MainActor
final class AppModel {
    private(set) var container: ModelContainer
    func setSyncMode(_ mode: SyncMode) async throws {
        try await flushAllEditors()             // SaveScheduler.flush on open editors
        container = try StoreFactory.make(mode: mode)   // views re-bind via .modelContainer
        UserDefaults.standard.set(mode.rawValue, forKey: "syncMode")
    }
}
```

#### Switching modes

- Device only to iCloud: the rebuilt container begins mirroring; existing records upload. Because both modes use the same store file and record identities, existing documents are not duplicated.
- iCloud to device only: the rebuilt container stops mirroring. Local data stays intact. Copies already in iCloud remain there; Settings explains that they can be removed from iOS Settings > Apple Account > iCloud.
- While switching, open editors are flushed, sheets are dismissed and a short progress state is shown. Navigation returns to the document list.
- The first-launch choice is part of the setup flow (PROF-06). If no iCloud account is available, the question is skipped, setup shows two steps, and the mode is deviceOnly with a device flag iCloudChoicePending. SyncStatusMonitor watches for an account becoming available; the first time it does, the app presents the same choice once as a sheet over Documents, the answer sets the mode through setSyncMode, and the flag is cleared (SYNC-05). Nothing syncs before the user answers.

> **Note:** Partly checked in M1 (section 18.3): rebuilding a container on the same file works without CloudKit; the CloudKit half is still open. Spike in M1 together with the Decimal check: confirm that switching cloudKitDatabase on the same store file in-process is reliable, uploads existing records without duplicates, and survives repeated switching. If it is not reliable, fall back to applying the change on the next launch with a clear message, which still meets the "no surprise" intent.

If container creation fails (a corrupt store, a failed migration), the app shows the recovery screen in ERR-06 (Couldn't Open Your Documents, with Try Again, and Share Diagnostics only in the navigation bar's ••• menu). It never silently creates a new empty store.

As built December 18, in a small form (ERR-06; the full recovery screen waits for M9): `AppModel` keeps the container and the store as state it can replace. `StoreFailureView` shows the title, Try Again and a ••• menu with Share Diagnostics. Try Again is `retryOpeningStore()`, which calls `StoreFactory.make` again and, when it succeeds, puts the store in place with no restart. Nothing on the screen deletes or resets. The line under the title in ERR-06 is not drawn yet. A Debug launch argument, `-failStoreOpen`, makes the first try fail for the UI test.

As built in M2: `StoreFactory.make(mode:cloudContainer:inMemory:url:)`. The container name is passed in by the app, because it is not chosen yet (section 3.2); asking for iCloud without one throws `missingCloudContainer` instead of quietly opening a device-only store. The `url` parameter exists for tests. Only the device-only and in-memory paths have run so far.

### 6.2 Account changes

SyncStatusMonitor checks CKContainer.accountStatus at launch and on CKAccountChanged notifications. When the account changes from one Apple Account to another, the mirrored store is reset by the system so the new account's data appears (SYNC-04). The app shows a short notice that documents now reflect the current iCloud account.

> **Note:** Still open after M1: it could not be run without a signed build and an iCloud account (section 18.3). Open until the M1 spike. SYNC-01 and scenario H expect the app to keep working locally after sign-out, and TD-07 expects one store file to mean nothing is hidden, but a mirrored store may be cleared by the system when the account signs out or changes. The spike must record what happens to documents on sign-out, on sign-in to the same account and on sign-in to a different account, including documents created while signed out (SYNC-04 forbids merging two accounts). The rule, the notice text and the Settings › iCloud state for "not signed in" are written after the spike; see the owner's open items.

### 6.3 Sync status

SwiftData does not expose detailed sync progress. SyncStatusMonitor therefore reports what can be known reliably: the user's chosen mode (Only on this device is shown as such), account status (available, no account, restricted, temporarily unavailable), whether the network is reachable, and the time of the last remote change (from NSPersistentStoreRemoteChange notifications). Settings shows On this iPhone only, Syncing with iCloud, or Up to date as of a time (SYNC-02). The app does not claim a particular document has synced.

### 6.4 Conflicts

- Finalizing is terminal in the same way as void (SYNC-06). If either side of a conflict has finalizedAt set, the merged record keeps the finalized side's fields, number, PDF, thumbnail and stored amounts, and line changes from the draft side are discarded. If both sides finalized the same draft, the earlier finalizedAt wins and the other number is skipped (highestXNumberUsed already covers it). The remote change coordinator reapplies this after each import and raises the one-time notice on the device whose version was discarded.
- Finalized documents never change content, so their only conflicts are state changes (paid on one device while voided on another). Each state change also sets modifiedAt; the record with the later save wins (so a later Mark Unpaid beats an earlier Mark Paid on another device, and the reverse), with one exception: void is terminal (LIFE-06). If either side has voidedAt set, the merged record stays void with the earliest voidedAt, whatever the save order. The remote change coordinator reapplies this after each import.
- Drafts edited on two devices at once: the later save wins for the record. This is acceptable for a single-user app and is stated in SYNC-03.
- The company profile merge (TD-05) runs on each remote change as well as at launch. Each Next Number is the one with the later edit time, and a missing edit time loses; the retired numbers merge by union, so a number retired on one device is retired on both (NUM-06; `ProfileStore.merge`). Nothing merges by maximum any more.
- DuplicateNumberDetector runs after remote changes: it groups finalized, non-replaced documents that are not deleted and have no reissuedAs by kind, prefix and number value (NUM-05, TERM-04; until December 18 the prefix was ignored), and sets duplicateNumberFlag on any group larger than one, clearing it elsewhere (NUM-05). The later-finalized member of a group offers Reissue.
- Calendar days (DATE-05; December 18): a document's days are stored as integers, so two devices in different time zones store and show the same day, and a conflict on a day is a conflict on one number. Nothing is converted on import.
- A finished document can arrive before its PDF (App-wide edge cases, case N4). Its screen says the PDF is not on the device yet, Share, Print and Save to Files are disabled, and the PDF is never drawn from the fields (LIFE-02, 9.7).
- Undo after a change on another device (case N5): `undo` and `undoPaidDay` apply only while the document is still in the state the change produced, so an Undo the other device has overtaken is refused with That Undo is no longer available. (5.8, ERR-01).
- An editor that holds a draft another device finalized or deleted closes and says so (SYNC-06, 9.5).

### 6.5 Remote changes and derived data

A RemoteChangeCoordinator listens for NSPersistentStoreRemoteChange, debounces for one second, then runs the profile merge, duplicate detection and draft thumbnail regeneration for changed drafts on a background actor.

---

