## 13. Errors, logging and diagnostics

### 13.1 Error handling

```swift
enum AppError: LocalizedError {
    case saveFailed(underlying: Error)          // ERR-01
    case storageFull                            // ERR-02
    case pdfUnavailable                         // ERR-03 (not yet downloaded)
    case logoUnreadable                         // ERR-04
    case finalizeValidationFailed(DocumentIssues)
    case storeOpenFailed(underlying: Error)
}
```

An ErrorCenter on the main actor receives errors from view models and stores, de-duplicates them and presents one alert or inline banner at a time with a recovery action (Try Again, Open Settings). Text the user typed is never cleared because of an error.

As built (ERR-01; December 18): `AppModel.attempt(isUndo:_:)` runs every change, and `FailureKind` sorts what it throws in one place. `cannotBeRetried` is `StoreError.documentNotFound`, `notAllowed`, `undoNoLongerPossible` and `notADuplicateNumber`: no alert, since asking again would fail the same way; the screen closes if its document is gone; and where the user tapped Undo, a toast with no button says That Undo is no longer available. Everything else is `canBeRetried(noSpace:)`: Couldn't Save That Change with Try Again. `isOutOfSpace` looks down the chain of underlying errors for `NSFileWriteOutOfSpaceError`, POSIX `ENOSPC` or SQLite's code 13 (disk full), and then the alert adds There's no space left on this iPhone., with the device's word from `DeviceWords`. `restore` and `deleteNow` still catch their own cases and end quietly. Before, every thrown error became the Try Again alert.

### 13.2 Logging

Logging uses os.Logger with subsystem com.<company>.outloud and categories store, sync, layout, voice, export and ui. Customer data is never logged in clear: names and addresses use privacy: .private. The words of a description and line text are never logged at all (VOICE-73, section 7.5). Signposts (OSSignposter) mark finalize, layout, thumbnail and voice conversion for Instruments.

A store that does not open and a store operation that fails are logged as `FailureKind.summary(of:)`: the error's type, domain and code, and nothing else. Until December 18 `AppModel.init` used `try?` on `StoreFactory.make`, so the reason was lost.

### 13.3 Diagnostics

Settings > About has Help and Support, Share Diagnostics and Acknowledgements rows (SET-04). Share Diagnostics collects app version, OS version, device model, document counts by state, sync status and recent log entries for the outloud subsystem (with private values redacted) into a text file shared through the share sheet. Nothing is sent automatically (PRIV-01).

As built in M8: `DiagnosticsReport` (OutLoudServices) builds the text from values the app hands it, and `recentLogLines` reads this run's entries for the OutLoudInvoicing subsystem from OSLogStore, at most 200. The app logs error types only. The file is Out Loud Invoicing diagnostics.txt, shared through the same presenter as PDFs (`ShareItem.documentID` is nil for it) and removed when the share sheet closes. Storage reads Only on this device until M9 adds the sync status. Privacy is one row that opens the policy on the website (SET-04, changed in 1.40); About has no footer (the Require Face ID sentence was removed December 16, PRIV-05), and there is no summary screen.

Since December 18 the report works with no store: its counts are optional, and when the store did not open it carries `AppModel.storeOpenFailure`, the summary above, in their place. The recovery screen shares it through the same presenter (ERR-06).

---

