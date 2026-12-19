## 5. Persistence

### 5.1 Store choice

> **TD-04 · SwiftData with CloudKit mirroring**
>
> **Decision:** Use SwiftData with a ModelConfiguration whose cloudKitDatabase is the private database of the app's container.
>
> **Why:** It is the native way to get local storage plus private iCloud sync with no server and no accounts, which is the product's core promise. v1 proved it works for this shape of data.

File protection (recorded December 18; App-wide edge cases, case R6): no file-protection setting is made for the store file or for the copies written to `tmp/Shared PDFs`, so both take the system default. Whether that is intended is the owner's to confirm (Items waiting for the owner); nothing changes until then.

### 5.2 CloudKit compatibility rules

These rules apply to every model in every schema version. Code review rejects a model change that breaks one.

- Every stored property has a default value or is optional.
- No @Attribute(.unique) and no #Unique.
- Every relationship is optional and has an inverse.
- No .deny delete rules.
- Enumerations are stored as their String raw value through a backing property, so that unknown future values from a newer app version decode safely.
- Large binary data (PDFs, thumbnails, logo) uses @Attribute(.externalStorage).

### 5.3 Schema version 1

```swift
enum SchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] {
        [Document.self, LineItem.self, CompanyProfile.self]
    }

    @Model final class Document {
        #Index<Document>([\.lastActivityAt], [\.modifiedAt], [\.kindRaw, \.numberValue], [\.stateRaw])

        var id: UUID = UUID()
        var kindRaw: String = DocumentKind.estimate.rawValue
        var issuedTermRaw: String?            // DocumentTerm set at finalize, never changed afterward (TERM-05)
        var stateRaw: String = DocumentState.draft.rawValue
        var stateBeforeDeletionRaw: String?

        // Numbering (nil while draft)
        var numberPrefix: String?
        var numberValue: Int?
        var version: Int = 1
        var duplicateNumberFlag: Bool = false

        // Customer and job (all optional by design)
        var customerName: String = ""
        var jobName: String = ""
        var address: String = ""            // shown as Address
        var customerPhone: String = ""
        var customerEmail: String = ""
        var notes: String = ""
        var searchText: String = ""          // denormalized, folded: primary fields plus line descriptions and notes (TD-06)
        var primarySearchText: String = ""   // folded customer, job, address, phone, email and number only; sorts first (LIST-08)

        // Dates
        var createdAt: Date = Date()
        var modifiedAt: Date = Date()
        var lastActivityAt: Date = Date()     // list order (LIST-09): set by create, finalize, transitions, restore and editor close after a change; never by autosave, sync, overdue/expired, open or share
        // Calendar days (DATE-05): CalendarDay.rawValue, year × 10,000 + month × 100 + day
        var issueDayRaw: Int?
        var dueDayRaw: Int?
        var validUntilDayRaw: Int?
        var paidDayRaw: Int?
        var acceptedDayRaw: Int?
        var declinedDayRaw: Int?
        // Retired December 18: issueDate, dueDate, validUntil, paidAt, acceptedAt, declinedAt. Read only by
        // LegacyDates.convert, so a store from an earlier test build keeps its dates; removed at the schema
        // review before the production CloudKit schema is deployed (18.4).
        var issueDate: Date?
        var dueDate: Date?
        var validUntil: Date?
        var termsData: Data?                 // encoded PaymentTerms / ValidityPeriod
        var endDatePickedByUser: Bool = false // false: due or valid-until date follows termsData and moves at finalize
        var finalizedAt: Date?
        var paidAt: Date?
        var acceptedAt: Date?
        var declinedAt: Date?
        var voidedAt: Date?
        var deletedAt: Date?

        // Captured settings
        var currencyCode: String = "USD"       // set from the profile when created, never changed (MONEY-03); copied by convert and newVersion
        var paperSizeRaw: String = "letter"
        var templateID: String = "classic"
        var taxRate: Decimal?
        var taxLabel: String?
        var taxFromOriginal: Bool = false    // version draft keeps its original's tax (LIFE-04); an invoice draft holds its estimate's (NEW-05)
        var sourceTaxSettled: Bool = false   // the invoice draft's line about its estimate's tax was answered (NEW-05)
        var reissuedAs: UUID?                // copy made by Reissue with a new number (NUM-05)
        var companySnapshotData: Data?       // encoded CompanySnapshot at finalize

        // Stored amounts: written at finalize and kept current on drafts whenever lines or tax change, so list rows,
        // Owed to you and export never load lines (LIST-12, PERF-02), and a finished document's figures cannot drift from its PDF (SYNC-06)
        var subtotalAmount: Decimal = 0
        var taxAmount: Decimal = 0
        var totalAmount: Decimal = 0

        // Issued artifacts
        @Attribute(.externalStorage) var pdfData: Data?
        @Attribute(.externalStorage) var thumbnailData: Data?

        // Relationships
        @Relationship(deleteRule: .cascade, inverse: \LineItem.document)
        var lines: [LineItem]? = []
        @Relationship(inverse: \Document.versions) var previousVersion: Document?
        var versions: [Document]? = []
        @Relationship(inverse: \Document.invoicesFromThis) var sourceEstimate: Document?
        var invoicesFromThis: [Document]? = []
        var sourceEstimateNumberDisplay: String?   // survives deletion of the estimate

        init() {}
    }

    @Model final class LineItem {
        var id: UUID = UUID()
        var position: Int = 0
        var itemDescription: String = ""
        var categoryRaw: String = LineCategory.labor.rawValue
        var unitRaw: String = LineUnit.hours.rawValue
        var quantity: Decimal?
        var price: Decimal?
        var isTaxable: Bool = false
        var addedByVoice: Bool = false          // from a description, spoken or typed (EDIT-10)
        var needsNumberCheck: Bool = false      // Check this number, until confirmed (VOICE-62)
        var document: Document?
        init() {}
    }

    @Model final class CompanyProfile {
        var singletonKey: String = "company"   // fixed identity (section 5.6)
        var name: String = ""
        var address: String = ""
        var phone: String = ""
        var email: String = ""
        var website: String = ""             // printed without scheme or trailing slash (PROF-02)
        var idLabel1: String = "Lic."            // PROF-02: label is editable, number optional
        var idNumber1: String = ""
        var idLabel2: String = "Tax ID"
        var idNumber2: String = ""
        var paymentInstructions: String = ""
        @Attribute(.externalStorage) var logoData: Data?
        var logoShapeRaw: String = "square"
        var templateID: String = "classic"
        var paperSizeRaw: String = "letter"   // set from the region at first launch (PDF-02)
        var currencyCode: String?             // set from the region at first launch (MONEY-03); nil only before setup
        var invoiceTermsData: Data?           // PaymentTerms, default 15 days
        var estimateValidityData: Data?       // ValidityPeriod, default 30 days
        var taxSettingsData: Data?            // TaxSettings, default disabled
        var estimatePrefix: String = "EST"
        var estimatePrefixIsDefault: Bool = true  // follows documentTerm (EST/QUO) until the user edits it (TERM-04)
        var documentTermRaw: String = DocumentTerm.estimate.rawValue  // synced; set by the first setup step (TERM-01, TERM-02)
        var invoicePrefix: String = "INV"
        var laborWordRaw: String = "labor"     // Labor or Time (TERM-10); display only
        var remindMissingCustomer: Bool = true   // Remind If No Customer (SET-03, SEND-10); synced
        var nextEstimateNumber: Int = 1
        var nextInvoiceNumber: Int = 1
        var nextEstimateNumberEditedAt: Date?    // when Next Number last changed, by the user or a finalize; the later edit wins in a merge (NUM-06)
        var nextInvoiceNumberEditedAt: Date?
        var retiredNumbersData: Data?            // JSON, a sorted array of RetiredNumber; nil when empty; merged by union (NUM-06)
        var editedAt: Date = Date()
        init() {}
    }
}
```

> **Note:** The local half was checked in M1 and passed (section 18.3); the CloudKit half is still open. Decimal storage with SwiftData and CloudKit must be verified in the first spike (milestone M1). If Decimal does not round-trip exactly through CloudKit, store amounts as String in a fixed invariant format behind a computed Decimal property. The rest of the design is unaffected.

### 5.4 Typed access

Raw backing properties are never used outside the Persistence package. Extensions expose typed values and conversions to Domain types.

```swift
extension Document {
    var kind: DocumentKind {
        get { DocumentKind(rawValue: kindRaw) ?? .estimate }
        set { kindRaw = newValue.rawValue }
    }
    var state: DocumentState { ... }
    var number: DocumentNumber? { ... }        // nil while draft
    var orderedLines: [LineItem] { (lines ?? []).sorted { $0.position < $1.position } }
    var lineValues: [LineValues] { orderedLines.map(\.values) }
    var currency: CurrencyCode { CurrencyCode(identifier: currencyCode) }
    var totals: Totals { Totals.compute(lineValues, currency: currency, taxRate: taxRate) }
    // The editor uses totals. List rows, Owed to you and export read the stored subtotalAmount, taxAmount and totalAmount.
}
```

As built in M2: the typed accessors fall back to a safe value when a raw string is not recognized (a state written by a newer app version reads as draft, a category as other, a unit as flat), so an older build never crashes on newer data. PaperSize (letter, a4, and the Letter region list from section 11) lives in OutLoudDomain. CompanySnapshot holds the profile's text fields and the labor word; it does not hold the logo, which is already inside the stored PDF and thumbnail. `Document.refreshDerived(settings:)` keeps a draft's stored amounts and search text current and never rewrites a finished document's amounts (SYNC-06).

### 5.5 Versioning and migration

```swift
enum OutLoudMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [SchemaV1.self] }
    static var stages: [MigrationStage] { [] }
}
```

- Model classes live only inside their SchemaVn enum. Typealiases (typealias Document = SchemaV1.Document) point the rest of the code at the current version, so a future SchemaV2 freezes V1 by construction. This fixes v1's "V4 that silently follows the live models" problem.
- Every new version adds a migration stage, even a lightweight one, and a test that opens a fixture store from the previous version.
- Because of CloudKit, new versions may only add optional or defaulted properties and new models. Renames and removals are forbidden after the production schema is deployed.
- Until the first tester (TestFlight) build, SchemaV1 is changed in place. The two December 18 changes went through one review (18.4): numbering removed two CompanyProfile fields and added three, and the app-wide edge cases added six day numbers and `sourceTaxSettled` to Document. There is no new version and no migration stage; SchemaV1 is still 1.0.0. `EdgeCaseTests` opens `Fixtures/StoreBeforeDecember18.store`, a store file written by the schema as it stood before both changes, and checks that it opens and that its dates become days once. The file is replaced whenever the schema changes again.
- From the first tester build, every model change is a new schema version with a migration stage, or that build's release notes state that test data is reset (ENG-07; December 18). `CLAUDE.md` carries the same rule. It moves the line that stood at release to the first tester build.
- `LegacyDates.convert(in:calendar:)` runs when the store opens, at launch and after Try Again on the recovery screen. For a store from an earlier test build it fills each day number from its old moment, read in the device's calendar, and clears the moment; on any other store it finds nothing. It goes, with the six old properties, at the schema review before the production CloudKit schema is deployed (15.4, 18.4).

### 5.6 The company profile singleton

> **TD-05 · Fixed key plus merge on launch**
>
> **Decision:** There is one CompanyProfile, found by singletonKey == "company". ProfileStore.current() fetches all profiles; if there are several (two devices created one before syncing), it merges them field by field, preferring non-empty values from the record with the latest editedAt, deletes the extras and saves.
>
> **Why:** CloudKit cannot enforce uniqueness, so duplicates are possible on first sync. A deterministic merge on launch and on remote-change notifications keeps exactly one (PROF-01).

As built in M2: `ProfileStore.current(in:defaults:)` takes the first-launch defaults (currency and paper size from the region, and the localized tax label) so the package never reads the device itself. Text fields merge as described. Each of nextEstimateNumber and nextInvoiceNumber is the one with the later edit time (nextEstimateNumberEditedAt, nextInvoiceNumberEditedAt; a missing time loses), and the retired numbers are the union of both records' (December 18; until then the next numbers and the highest-number fields merged by maximum). Ties on editedAt are broken by name and then by nextInvoiceNumber, so every device keeps the same record.

For M9 (recorded December 18; App-wide edge cases, case N1): the profile edited later keeps all its values, so a field changed on the other device is lost. Take the later value field by field. How each field's time is known is designed with M9.

### 5.7 Search

Search must match customer, job name, address, phone, email and number, ignoring case and accents (LIST-08), and stay under 100 ms for 5,000 documents (LIST-12).

> **TD-06 · A denormalized, folded search field**
>
> **Decision:** Document.searchText is rebuilt whenever a searchable field changes, including any line's description and the notes (LIST-08): the fields and the number display joined with spaces, folded with case and diacritic insensitivity (String.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)). Queries fold the user's text the same way and use a predicate with contains on searchText. Results whose primarySearchText also contains the query sort first; for the others, the view model finds the first line description or the notes containing the query and passes it to the row as a matchHint (Line: …, Notes: …), shown in place of the status line.
>
> **Why:** Predicates over many fields with case- and accent-insensitive comparisons are slow and not fully supported in SwiftData predicates. One pre-folded field makes the query simple and fast.

```swift
func listDescriptor(filter: ListFilter, query: String) -> FetchDescriptor<Document> {
    let folded = Search.fold(query)
    let deleted = DocumentState.deleted.rawValue
    let replaced = DocumentState.replaced.rawValue
    var d = FetchDescriptor<Document>(
        predicate: #Predicate { doc in
            doc.stateRaw != deleted && doc.stateRaw != replaced &&
            (folded.isEmpty || doc.searchText.contains(folded))
            // plus the filter's kind/state condition
        },
        sortBy: [SortDescriptor(\.lastActivityAt, order: .reverse),
                 SortDescriptor(\.numberValue, order: .reverse),
                 SortDescriptor(\.version, order: .reverse)])   // LIST-09; the Owed to you view sorts by dueDayRaw, then issueDayRaw, ascending instead
    d.propertiesToFetch = [...]   // row fields only; PDF data is never fetched for the list
    return d
}
```

As built in M2: the descriptor is `DocumentQueries.list(filter:query:)`, with `owed()`, `estimatePicker(query:)`, `deleted()` and `byID(_:)` beside it. Estimates and Invoices exclude drafts, which appear only under All and Drafts (LIST-07). `DocumentQueries.primaryMatchesFirst` orders search results and `Document.matchHint(for:)` returns the line or the notes line that matched. OwedSummary groups unpaid invoices by currency and picks the main one (LIST-06); it takes plain values, so the list can build it from row snapshots.

Search by words, number forms, phone digits and totals (LIST-08; December 18). `Search.Terms` splits the folded text into words, and a document matches when every word is found in `searchText`, in any order (`Document.matches`). A predicate cannot take a list of words of any length, so the fetch is narrowed by up to three of them: `Search.Terms.anchor`, the longest word, and `alsoNarrowBy`, the next two. The rest are checked on the rows returned. Narrowing by one word alone left every row holding a common word to be loaded. Text made only of digits, spaces and phone punctuation is also compared as one run of digits (`Terms.digits`); then the anchor alone narrows, as the word or the run. `Document.rebuildSearchText()` adds to the primary text the phone's digits-only form and, beside INV-0042, the forms INV0042 and INV42. For a finished document it adds the stored total to the full text as plain digits with the currency's decimals (820.00), never to the primary text. A primary match has every word in `primarySearchText`; `matchHint(for:)` names the first line or note line that holds one of the words. `DocumentQueries.list` and `estimatePicker` share all of this.

`Search.textVersion` is 2. It is raised whenever the stored search text gains something. At launch the app compares it with the device setting `searchTextVersion` and, when the setting is lower, calls the store's `rebuildSearchText()` once for every document, then records the version. Text that did not change is not written again.

Measured with 5,000 documents on the test Mac (`ScaleTests`, December 18): 7 to 27 ms for searches that narrow the list, with several words, a number form or a line. A word every document holds takes about 190 ms, which is what loading the whole list costs. The measurement on a device is still to be made (LIST-12, PERF-03).

### 5.8 Store operations

All multi-step writes go through DocumentStore, a @ModelActor that owns a background ModelContext. Each operation is one transaction: it either saves completely or rolls back and throws.

| Operation | Steps | Requirement |
| --- | --- | --- |
| createDraft(kind) | Create a Document in memory; insert only when first meaningful content is committed | NEW-03 |
| convertToInvoice(estimateID) | New Invoice; copy customer, job fields, notes, lines (new IDs, same order); set sourceEstimate and sourceEstimateNumberDisplay; save. A draft source is first finalized (as finalize) and marked accepted with today's date in the same transaction, and the operation returns an UndoToken holding the allocated number | NEW-04, NEW-05, LIFE-10 |
| undoDraftConversion(token) | Only while the toast shows and the invoice is unedited: hard-delete the invoice draft, return the estimate to draft (clear number, issue date, stored PDF, accepted date); clearing the number frees it, and Next Number (with its earlier edit time, both held in DraftConversionUndo) is put back when it still equals the allocated number plus one; if another finalize moved it, it is left alone (NUM-06; until December 18 the number was skipped). `undoDraftConversion(_:profileDefaults:)` | NEW-04 |
| existingInvoice(for: estimateID) | The most recent invoice in invoicesFromThis that is neither void nor deleted, if any, with its state, dates and stored total; used by Start Invoice's already-invoiced action sheet. The picker reads `Document.pickerPlacement` instead (December 15) | NEW-04, NEW-06 |
| reissue(id) | For a flagged duplicate: duplicate(id), then void it (invoices) or soft-delete it (estimates) in the same transaction, and set reissuedAs to the copy's id; the Void · Reissued as INV-0044 detail reads the copy's number once it is finalized | NUM-05, LIFE-06 |
| duplicate(id) | Same copy as conversion, same kind, no source link, no version; issue date today and endDatePickedByUser = false so the end date follows the default; currency kept; returns the new id for the New draft copied from · Undo toast, whose Undo hard-deletes the never-finalized copy | NEW-07. `for: DuplicateRecipient` (`.sameCustomer` by default): `.newCustomer` takes the content through `CopiedContent.duplicated(for:)` (OutLoudDomain), which clears the customer name, phone, email and address (NEW-07) |
| finalize(id, rendered:) | Validate; allocate number (`NumberingQueries.nextNumber`); set the issue date; recompute the due or valid-until date from it unless endDatePickedByUser (section 4.6); capture snapshot, template, paper, tax and currency; write the stored amounts; store PDF and thumbnail bytes; set state; mark the previous version replaced if this is a new version; set Next Number to the number taken plus one and stamp its edit time (not for a version); save | LIFE-01, NUM-02 |
| transition(id, t) | StateMachine.apply; set the matching day, today as a calendar day on this device (DATE-05); bump modifiedAt and lastActivityAt (returning the previous lastActivityAt so Undo can restore it); save | LIFE-03, LIST-05, LIFE-06, LIST-09 |
| newVersion(id) | If a draft already has previousVersion = original, return it (LIFE-04); otherwise copy as a draft with same kind, same prefix and number, version + 1, previousVersion = original, the original's taxRate and taxLabel, and taxFromOriginal = true | LIFE-04 |
| softDelete(id) / restore(id, keepingPlace:) | Record stateBeforeDeletion and deletedAt / restore both. Restore in Recently Deleted moves the row to the top; Undo right after a delete passes keepingPlace and leaves lastActivityAt as it was | LIFE-07, LIFE-08, LIST-09 |
| purgeExpired(now) | Hard-delete documents with deletedAt older than 30 days, through `removeForGood`, which first retires their numbers (see deleteNow) | LIFE-08, NUM-06 |

Finalize is the most sensitive operation. Rendering happens before the transaction (it is slow and pure), and the transaction then writes everything at once. If the save fails, nothing is finalized and no number is consumed (ERR-01).

As built in M2, finalize is two calls, because the page has to print the number and dates before they are stored:

- `finalizePlan(for:now:calendar:profileDefaults:)` validates the draft and returns a FinalizePlan: the number it will take, the issue date, the end date, the issued word, the tax rate and label, the totals, the CompanySnapshot, the template and the paper size. It changes nothing.
- The caller lays the page out from the plan and calls `finalize(plan:rendered:calendar:profileDefaults:)` with the PDF and thumbnail bytes. The transaction works the plan out again. If another finalize took the number in between it throws `numberChanged`; if the lines, the tax setting or the profile changed it throws `planOutOfDate`. In both cases nothing is written and the caller lays the page out again.

convertToInvoice takes the same plan and rendered page when its source is a draft, and returns a DraftConversionUndo (the UndoToken above) that also holds the estimate's earlier amounts, dates and list position. transition returns a TransitionReceipt with the earlier state, its days and lastActivityAt, and the state the change produced (`resultingState`). `undo(_:)` writes them back only while the document is still in that state, and otherwise throws `undoNoLongerPossible` (ERR-01; December 18). Before, Undo was refused only once the document was void, replaced or deleted, so Mark Paid, Mark Unpaid by another path and then the first Undo put Paid back. The same rule covers an Undo overtaken by another device (6.4).

Operations added to the table above while building:

| Operation | Steps | Requirement |
| --- | --- | --- |
| discardDraft(id) | Hard-delete a draft. Used by Undo after Duplicate | NEW-07 |
| deleteNow(id) | Hard-delete a deleted document and the deleted versions in its chain. Goes through `removeForGood`, as purgeExpired does: before deleting, it adds to the profile's retired numbers every kind, prefix and number that no remaining document carries, once per version chain; a version draft removed alone retires nothing, because its original still carries the number | LIFE-08, NUM-06 |
| refreshDraftAmounts() | Rewrite every draft's stored amounts after the tax setting changes; version drafts that still follow their original are left on its rate | TAX-01, LIFE-04 |
| detectDuplicateNumbers() | Run DuplicateNumberDetector in the store's context | NUM-05 |

Numbering operations (December 18), in `NumberingStore.swift`. `NumberingQueries` holds the reads; `nextNumber(for:prefix:profile:in:)` fetches only the documents of that kind and prefix with a number at or above the start, plus the retired numbers, so finalize makes one lookup. It also has `usedNumbers`, `usedPrefixes`, `usedByPrefix`, `carriers(of:)` and `sheet(for:)`.

| Operation | Steps | Requirement |
| --- | --- | --- |
| nextNumber(for:prefix:profileDefaults:) | The true next number for a kind: the first unused number at or above the saved Next Number, with the given prefix or the saved one. The one source for every screen and for finalize | NUM-02, NUM-03 |
| nextEstimateNumber(ifTerm:profileDefaults:) | The next estimate number as it would be with that word chosen, for the Estimate or Quote screens (35h, 35i) | TERM-02, TERM-04 |
| numberingSheet(for:profileDefaults:) | The one facts read when the sheet opens: a `NumberingSheet` with the saved prefix and Next Number and its `NumberingFacts` | NUM-07 |
| saveNumbering(for:prefixText:nextText:now:profileDefaults:) | Reads fresh facts and evaluates the typed texts inside the transaction. Either writes the prefix, Next Number, its edit time and editedAt and returns `.saved(DocumentNumber)`, the true next number, or returns `.refused(NumberingSheet)` with the fresh facts and writes nothing (`NumberingSaveOutcome`). Replaces setPrefix, setNextNumber and NextNumberOutcome | NUM-03, NUM-04, NUM-07 |
| resetTestData(now:profileDefaults:) | Tester builds only: delete every document in every state, empty the retired numbers and set both Next Numbers to 1; the profile, logo, template, prefixes and other settings stay. `documentCount()` gives the count for its question | VOICE-92 |

On CompanyProfile (`TypedAccess.swift`, `ProfileEditing.swift`): `configuredNext(for:)`, `setConfiguredNext(_:for:at:)`, `retiredNumbers` and `setDocumentTerm(_:invoiceUsed:)`. Removed with the hard floor: `setPrefix`, `setNextNumber`, `NextNumberOutcome`, `CompanyProfile.nextNumber(for:)`, `highestNumberUsed(for:)` and `recordUsed`.

Added or changed December 18 (app-wide edge cases), in `Lifecycle.swift` and `DraftEditing.swift`:

| Operation | Steps | Requirement |
| --- | --- | --- |
| setPaidDay(id, to:today:now:) | A paid invoice only. Refuses a day after today (`notAllowed`); a day before the issue day is allowed (owner, December 19); writes the paid day; returns a `PaidDayReceipt` with the earlier day | LIFE-11 |
| undoPaidDay(receipt) | Only while the invoice is still paid on the day the change set; otherwise `undoNoLongerPossible` | LIFE-11, ERR-01 |
| resetEndDateToDefault, restoreEndDate | Use the default date and finalize is still two steps. `resetEndDateToDefault` now returns the `PickedEndDate` it replaced, and when the finalize that follows throws, the app calls `restoreEndDate`, so a failed finalize leaves the picked date | SEND-10, ERR-01 |
| useSourceTax(for:now:profileDefaults:) | An invoice draft takes its estimate's rate and label and sets `taxFromOriginal` and `sourceTaxSettled`, so totals and finalize use the path a version draft uses. `useCurrentTax(for:)` goes back to the setting | NEW-05 |
| newestIssued(kind) | The newest finalized document of a kind by issue day, then number: what the finalize question checks today against | SEND-10 |
| rebuildSearchText() | Rebuilds every document's search text; run once when `Search.textVersion` rises (5.7) | LIST-08 |
| draftSnapshot | Also returns `sourceEstimateFacts` (an invoice draft whose source is finalized, that has not answered and holds no tax from its estimate), `newerSourceVersion` (the newest finalized version in the source's chain, when it is newer than the one the draft came from) and `businessDetailsChanged` (a version draft whose original's `CompanySnapshot` differs from `profile.snapshot`; the logo is in neither) | NEW-05, LIFE-05 |
| saveDraft, the profile save | Every text field goes through `TextRules` with its `TextLimit` before it is written: one-line fields on one line, blocks trimmed, all cut to their limits. A business name of only spaces is saved empty | VAL-05 |

convertToInvoice itself is unchanged: it copies the lines and the draft follows the current tax setting. The comparison with the estimate is `SourceTaxOffer` (4.3), built by the editor from the snapshot.

As built in M6: `saveDraft` answers `noLongerDraft` instead of throwing when the document is not a draft any more. The editor's last scheduled save can arrive just after finalize, and that is not an error the user should see; nothing is written. Three small operations were added in `Lifecycle.swift`: `resetEndDateToDefault` (Use the default date and finalize, SEND-10), `setRemindMissingCustomer` (Finalize and don't mention again, SEND-10) and `useCurrentTax(for:)` (a version draft stops following its original's tax, LIFE-04).

Other points settled in the code: void hard-deletes the invoice's version draft (LIFE-06); softDelete on a finalized estimate and restore move the whole version chain, and DocumentQueries.recentlyDeletedHeads gives one item per chain; finalizing an invoice accepts the current version of its source estimate, not a replaced one (LIFE-10); existingInvoice looks across every version of the estimate and ignores version drafts.

### 5.9 Empty-document rule

NEW-03 requires that an untouched new document leaves no record. The editor works on an EditorModel that holds an uninserted Document. The first time meaningful content is committed (customer name, any job detail, notes, or a line with any content), EditorModel inserts the Document and its lines into the context. When the editor closes, a draft that is still empty (an existing draft the user emptied out) is kept, which matches v1 behavior and avoids surprise data loss.

As built in M5: there is no uninserted Document. A new document is the route `DetailRoute.newDocument(kind, id)`: it has its id before it exists, and `newDraftSnapshot` supplies the defaults. The first save whose content is meaningful (`DraftContent.hasMeaningfulContent`) creates the record under that id; until then saveDraft answers nothingToSave. The editor stays in place when the record appears, because the route does not change.

---

