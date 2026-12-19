## 2. Architecture overview

### 2.1 Layers

The app is split into four layers with one-way dependencies. Lower layers never import higher ones.

| Layer | Contents | May depend on | Must not depend on |
| --- | --- | --- | --- |
| Domain | Value types and pure logic: money, lines, totals, tax, dates, numbering, document states and transitions, Describe the job reading and verification (text tidier, number reader, line builder, yardstick labeller, verifier) | Foundation only | SwiftUI, SwiftData, UIKit, PDFKit |
| Persistence | SwiftData models, schema versions, migration plan, store operations, profile singleton, queries | Domain, SwiftData | SwiftUI, UIKit |
| Services | PDF layout and rendering, thumbnails, voice capture, the trained reader, the Apple model reader, the device-only transcript store, export, logo processing, address completion, sync status | Domain, Persistence, Apple frameworks | SwiftUI views |
| Features | SwiftUI views, @Observable view models, navigation, design system components | All layers | Nothing above it |

> **TD-01 · Local Swift packages enforce the layers**
>
> **Decision:** Domain, Persistence and Services are local Swift packages inside the repository (OutLoudInvoicingCodebase/Packages/OutLoudDomain and so on). The app target holds the Features layer.
>
> **Why:** A package cannot import a module it does not declare, so the compiler enforces the dependency rules. Domain tests run in seconds without a simulator.

### 2.2 Module map

| Module | Key types |
| --- | --- |
| OutLoudDomain | Money, CurrencyCode, DecimalInput, LineCategory, LineUnit, LineValues, Totals, TaxSettings, PaymentTerms, ValidityPeriod, DocumentKind, DocumentState, DisplayStatus, Transition, StateMachine, DocumentNumber, NumberAllocator, PrefixValidator, RetiredNumber, NumberingSheet, DigitInput, TextTidier, NumberReader, TradeWords, LineReader, MoneyAnchoredReader, LineBuilder, LineVerifier, StagedLine, ValidationIssue, LineValidator |
| OutLoudPersistence | SchemaV1 (Document, LineItem, CompanyProfile), OutLoudMigrationPlan, StoreFactory, DocumentStore (@ModelActor), ProfileStore, DocumentQueries, CompanySnapshot, PurgeJob, DuplicateNumberDetector, NumberingQueries |
| OutLoudServices | DocumentLayoutEngine, TemplateSpec, PageModel, PDFRendererService, ThumbnailService, StatusStamper, SpeechCaptureService, TranscriptStore, TaggedReader, ModelReader, ModelPolicy, ExportService, CSVWriter, LogoProcessor, AddressCompleter, SyncStatusMonitor, FileNamer |
| OutLoud (app) | OutLoudApp, AppModel, Router, DocumentListView, DocumentRowView, DocumentThumbnailView, NewDocumentSheet, EstimatePickerView, EditorView, DocumentPageView, LineSheet, LineFields, VoiceSheet, VoiceModel, PreviewView, IssuedDocumentView, SettingsView, ProfileView, LogoCropperView, ExportView, RecentlyDeletedView, design system (Palette, StatusLine, PrimaryActionButton) |

### 2.3 Data flow for one edit

Following one change end to end shows how the layers cooperate and how v1's per-keystroke saving is avoided.

- The user taps a line on the page. EditorView presents LineSheet with a LineDraft, a plain value copied from the LineItem.
- The user types a price. LineSheet updates the LineDraft. The page shows the live amount by asking Domain for Totals of the document's lines with the draft substituted. The line sheet's header reads the same totals for the document total under the line amount (LINE-02), so the two never disagree. No store write happens.
- The user taps Done, + Another line, another line on the page, or dismisses the sheet. EditorModel validates the draft and writes it into the LineItem in one change, then schedules a save.
- SaveScheduler coalesces writes and calls modelContext.save() once after one second of inactivity, and immediately when the editor disappears or the app moves to the background.
- SwiftData mirrors the change to CloudKit in the background. The list's @Query updates the row. ThumbnailService regenerates the draft thumbnail off the main thread.

#### As built in M5

The editor does not hold a SwiftData object. EditorModel holds a DraftContent value (customer fields, notes, terms, end date and the lines as LineValues) read once through `DocumentStore.draftSnapshot`. Every change sets that value; SaveScheduler waits one second after the last change and then calls `DocumentStore.saveDraft(id:kind:content:now:profileDefaults:)` on the store's own actor, which writes the document and its lines in one transaction and returns nothingToSave, unchanged, created or updated. Committing a line, reordering, deleting and leaving the editor save at once. Writes are queued in order, so a slow save never lands after a newer one. modifiedAt moves only when the stored content differs (EDIT-14). lastActivityAt is set once, by `finishEditing`, when the editor closes after a change, so the row does not jump while the user types. The reason for the change: main-actor views never touch a model object owned by another context, and typing never waits on the store.

### 2.4 Countermeasures for v1 failures

| v1 problem | Countermeasure in this design |
| --- | --- |
| Business logic inside views | Domain package with no UI imports; view models call Domain; views only bind (TD-01, section 9) |
| Numbers and kinds stored as strings | Enums and Decimal in the schema; text only inside input fields (section 5) |
| Save on every keystroke | LineDraft plus SaveScheduler (section 2.3, 9.6) |
| File reads and writes while drawing list rows | Thumbnails stored as data and decoded off the main thread with a memory cache (section 7.3) |
| Model returned prices as unchecked text | The app's own reader on every device; every number checked against the words by LineVerifier (sections 4.9, 4.10) |
| One error message for every voice failure | Typed errors mapped to specific messages and fallbacks (section 7.5) |
| Schema not frozen; no migration plan | VersionedSchema from day one; CloudKit deploy checklist (sections 5.5, 15.4) |
| Duplicate company profiles after sync | Fixed-identity singleton plus merge on launch (section 5.6) |
| Three navigation styles mixed | One Router with value-based navigation (section 9.2) |
| Hard-coded colors and forced light mode | Asset-catalog palette with dark variants (section 10) |

---

