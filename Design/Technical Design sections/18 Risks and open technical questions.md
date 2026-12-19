## 18. Risks and open technical questions

| Risk or question | Impact | Mitigation or next step |
| --- | --- | --- |
| Decimal storage through CloudKit may lose precision or fail to sync | High | Spike in M1; fall back to invariant-format strings behind computed properties |
| Switching sync mode in place may misbehave (duplicates, stalled mirroring) | Medium | Spike in M1; fall back to applying the change on next launch |
| SpeechAnalyzer and Foundation Models APIs are new and may differ from this document | Medium | Spikes in M1; update sections 7.5 and 9.8 with verified signatures |
| Speech accuracy on job sites is below the bar: wrong or missing numbers before any reader runs | Medium | Level warning, Type Instead, sound-alike marks, measured engine and audio-mode choice per tier |
| DictationTranscriber is weaker for long descriptions on T1: older phones get worse results | Medium | Measure in V0; Talk more encourages shorter rounds; typing is a full path |
| The yardstick labeller misses common phrasings in round V0: lines missing or merged, for internal testers only | Medium | It is not the release reader; words that made no line stay visible; misses feed the generation grid |
| The trained reader does not meet the bars: the launch waits | Medium | More real transcripts, a wider grid, retrain; the yardstick labeller only as an explicit last-resort decision (VOICE-91) |
| Apple's model changes or regresses: T4 results change after an iOS update | Medium | Off by default on untested iOS versions; never the only reader |
| A confidently misheard number: a wrong price reaches the document | Medium | Check the Lines, highlighted words, grand-total comparison; speech bars |
| Tester reports carry customer details: privacy | Medium | Opt-in per report, TestFlight only, names replaced, deleted after 90 days |
| The native editor page could drift from the PDF in content, labels or figures | Medium | Shared DocumentStyle, labels and Totals; a test compares lines, labels and totals with the PDF (ENG-03) |
| Custom layout engine edge cases (very long text, right-to-left scripts) | Medium | Snapshot suite with hostile inputs; split oversized rows by line |
| Duplicate numbers from offline devices | Low | Detection and user-driven fix (TD-03) |
| iPhone Duo behaviors (side bars, fold, new poses) and later changes by Apple | Low to medium | No device-specific code; standard split view, toolbar, inspector and sheets so the system adapts them (ADAPT-05); build with the current SDK; re-run scenario I in Device Hub for each iOS release; redraw iPhone Duo golden screens from a real build in M10 |
| CloudKit schema mistakes after production deploy are permanent | High | Deployment checklist (15.4); review gate on every model change |
| No server means no remote fix for data problems | Medium | Diagnostics export (13.3); conservative migrations |
| The bundled document face (Arimo) lacks a character in a customer's name or a currency symbol | Low | System font fallback in attributed strings; snapshot tests with accented, Cyrillic, CJK and currency-symbol text |
| iCloud sign-out or account change may clear the local store | High | M1 spike (section 6.2); the requirement is written from what the spike shows |

---

### 18.1 Describe the job: to confirm on a device

- [ ] Exact availability and locale calls for both transcribers on iOS 26 and 27.
- [ ] Whether each engine reports per-word confidence, and how useful it is for numbers.
- [ ] Whether DictationTranscriber gives live (volatile) results suitable for the live words and tray.
- [ ] Whether contextualStrings helps trade words on DictationTranscriber, and whether it has any effect on SpeechTranscriber.
- [ ] Whether a speech recognition permission prompt appears in addition to the microphone prompt.
- [ ] The Apple model's real context size, guardrail options and sampling options on iOS 26 and 27.
- [ ] Time and memory for both readers on an iPhone 11.
- [ ] Voice processing on or off, per engine, against the noise recordings.

### 18.2 Describe the job: sources

- Apple: [SpeechTranscriber](https://developer.apple.com/documentation/speech/speechtranscriber), [DictationTranscriber](https://developer.apple.com/documentation/speech/dictationtranscriber), [TestFlight overview](https://developer.apple.com/help/app-store-connect/test-a-beta-version/overview-of-testflight/), [Create ML word tagger](https://developer.apple.com/documentation/createml/mlwordtagger), [NLModel](https://developer.apple.com/documentation/naturallanguage/nlmodel), [adapter training](https://developer.apple.com/apple-intelligence/foundation-models-adapter).
- Apple developer forums: [hardware requirements for SpeechTranscriber](https://developer.apple.com/forums/thread/801197), [supported devices](https://developer.apple.com/forums/thread/807739), [run-time check advice](https://developer.apple.com/forums/thread/802863), [adapters ended from OS 27](https://developer.apple.com/forums/thread/831314).
- Developer write-ups, not Apple statements: [vocabulary hints per transcriber](https://simplememofast.com/en/blog/ios26-speechanalyzer-custom-vocabulary), [Foundation Models context size in OS 27](https://deployedwork.com/writing/apple-foundation-models-primer).

---

### 18.3 M1 spike findings

Recorded December 13, 2026, on Xcode 27.2 with the iOS 27.2 SDK. This Mac had no signing identity, no developer team and no iCloud container, so anything that needs CloudKit, an Apple Account or a microphone could not be run. Those rows say Not run; they are not passed.

| Spike | Result | What was done | What it means |
| --- | --- | --- | --- |
| Decimal in the local store | Passed | A throwaway SwiftData model with `Decimal` and `Decimal?` properties, saved to a file store on the Mac and read back through a second container. 100,005 values across the app's whole range (up to 999,999,999.999, three decimals) came back equal; predicates and sorting on the property worked. | Decimal properties stay as designed in section 5.3. |
| How Decimal is stored | Finding | SQLite declares the column DECIMAL but holds each value as a REAL, a binary double. The round trip is exact because the app's values have at most 12 significant digits and a double keeps 15. | The limits in LINE-10 (9 whole digits, 3 decimals) are what make storage exact. Raising them, or storing a product of quantity and price unrounded, would need the string fallback. Stored amounts are always rounded first (section 5.3), so this holds. |
| Decimal through CloudKit | Not run | Needs the container and a signed build. | Still open. The local finding suggests the mirrored value is also a double, which would be exact for the same reason; that is a guess until two devices have synced the test values. Do this before the schema review gate at the end of M2. |
| Rebuilding the container on one store file | Passed without CloudKit | A second container on the same file after the first was released read every row; two live containers on the file at once both saw a new row. | The in-place rebuild in TD-07 is sound for the local store. |
| Switching sync mode in place | Not run | Needs CloudKit. | Still open, with its fallback (apply on next launch). |
| iCloud sign-out and account change | Not run | Needs a device or simulator signed in to an Apple Account, and the container. | Still open; owner item A5 waits on it. |
| Seeing sync errors | Not run | Needs CloudKit. | Still open; owner item B11 waits on it. To try first: the eventChangedNotification that NSPersistentCloudKitContainer posts, which carries each import and export with its error. |
| SpeechAnalyzer streaming | API checked, not run | The SDK's Speech interface was read. SpeechAnalyzer (an actor), SpeechTranscriber, DictationTranscriber, SpeechDetector, AssetInventory and AnalyzerInput are all present from iOS 26. Both transcribers offer volatile results and a `results` async sequence; SpeechAnalyzer has `analyzeSequence`, `finalizeAndFinishThroughEndOfInput` and `bestAvailableAudioFormat(compatibleWith:)`; AssetInventory has `assetInstallationRequest(supporting:)`; SpeechTranscriber has `isAvailable`, `supportedLocales` and `installedLocales`. | The two-engine design in section 7.5 matches the SDK. Latency and accuracy need a device and are measured in round V0. |
| Foundation Models typed output | API checked, not run | The SDK's FoundationModels interface was read. `@Generable` and `@Guide` exist; `Decimal` conforms to Generable, as do Int, Double, String, Bool, Array and Optional; `LanguageModelSession.respond(to:generating:)` returns typed content; `SystemLanguageModel.Availability` is available or unavailable for deviceNotEligible, appleIntelligenceNotEnabled or modelNotReady. | The output schema in section 7.5 can use Decimal directly, with no Double-through-string step. Behavior needs an Apple Intelligence device and is measured in round V2. |

### 18.5 Fixtures for UI tests and screenshots

Debug builds accept the launch argument `-fixture <name>`: `empty`, `documents` (the list on screen 05), `currencies` (screen 05c), `quotes` (screen 05f), `invoiced` and `invoicedQuotes` (screen 11e: only EST-0017 and its INV-0042, so every estimate is invoiced) or `emptyQuotes` (no documents, Quote chosen). With `-profile long` as well, the company profile has the longest invented details the editor's header has to hold (a long name, a phone with an extension, a 36-character email, a 38-character website and two ID numbers; EDIT-06). The app then uses an in-memory store seeded with that data, fixes today to December 12, 2026 so status lines match the golden screens, and starts from a fresh install's settings. Fixtures are compiled out of Release builds. UI tests always launch with one, so they never read or change real documents. Each fixture sets both Next Numbers itself (December 18): `documents` gives Next Invoice INV-0043 and Next Estimate EST-0019. What is used is what the fixture's documents carry; the fixtures hold no document for every number below the highest, so lower numbers are free in them, which is correct under the soft floor (section 4.8). Fixture dates are written as calendar days (December 18). Three more Debug launch arguments serve the app-wide edge cases: `-withoutPDFs` (finished documents as they arrive before their PDF), `-loseDraft` (the draft is deleted behind the open editor) and `-failStoreOpen` (the first try to open the store fails).

In UI tests, `typeText` arrives as hardware key presses, so iOS hides the software keyboard and brings it back about two seconds later; a tap that lands during that change goes to the keyboard's own scene and never reaches the app (seen in the simulator's log, December 16). The `type` helper therefore waits for the cursor and taps again if it did not move. This is the test tool, not the app: typing on the on-screen keyboard does not hide it.

### 18.6 Layout tests and page pictures

The Services tests run in the simulator. LayoutEngineTests check the measured pages against the PDF requirements by block role (one test or more per acceptance line of PDF-03 to PDF-10, EDIT-11 and SEND-01). PDFTests cover the bytes, thumbnails, stamps and RenderSource. SnapshotTests compare whole pages with pictures kept in `Tests/OutLoudServicesTests/Snapshots/` (each template, tax, A4, the preview, a minimal and a full document, hostile text and 60 lines, and unfinished lines), allowing a small antialiasing difference. To accept a deliberate layout change, record again with `TEST_RUNNER_RECORD_SNAPSHOTS=1` and look at the new pictures before keeping them. `TEST_RUNNER_SAMPLE_PDF_DIR=<folder>` makes the same run write the sample PDFs the owner checks.

### 18.7 Capitalization test

Labels are title-style and read text is sentence-style (Styling Guidelines 3.3). `TitleStyleTests` in the OutLoudDomain test target holds the check, because it runs on the Mac and already reads the checkout, as the layer rule tests do. It reads `OutLoud/Resources/Localizable.xcstrings` and checks every entry whose comment starts with **Title-style** (for example "Title-style menu item."): that comment is the convention that marks a catalog string as a button, menu item, title, Settings row, field label, section header or alert button. It also reads the app's Swift sources and checks the first string literal given to `Button`, `Label`, `Toggle`, `LabeledContent`, `Section`, `Picker`, `navigationTitle`, `settingsScreen` and the Settings `row` helper, so a new label written in a view is checked even before it has a catalog entry. The lowercase words are the articles, coordinating conjunctions and prepositions of four letters or fewer (with per); the first and last words are always capitalized; placeholders keep their place in the label; iCloud, iPhone and iPad keep their own capitals. A string with the same words in two roles is two catalog entries: Valid Until and Valid until, Due on Receipt and Due on receipt, Sales Tax and Sales tax, `%lld Days` and `%lld days`.

### 18.8 App-wide edge cases: the changes that needed a design step

Owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj. Written before the code, as the handover asks, and corrected to the code afterwards where the two differed (1.75). The sections these change (4.6, 5.3, 5.5, 9.5 to 9.7, 13) carry the result; this section holds the reasoning in one place.

**Calendar days (D1, with N3 and N7).** A document's own dates are days on a calendar, not moments. Stored as moments they moved: an invoice due January 2, finalized in New York, read January 1 in Los Angeles and turned Overdue a day early, while its PDF still said January 2.

- `CalendarDay` in the Domain holds a year, month and day in the Gregorian calendar. It is `Comparable`, adds and subtracts whole days with no time zone involved, and converts to and from a `Date` only when given a calendar: `CalendarDay(date, calendar:)` reads the day that moment falls on in that calendar's zone, and `date(in:)` gives that day's start. Its stored form is one integer, year × 10,000 + month × 100 + day (20261218), which sorts in date order, so the Owed to you sort and the list's ties need nothing else. It is a raw backing property, not text.
- Calendar days: the issue date, the due date, the valid-until date, and the paid, accepted and declined dates. Moments, unchanged: created, modified, last activity, finalized, voided, deleted, and the Next Number edit times.
- The device's zone is read at exactly two points: "today" (the current moment as a day in the device calendar, as before, so statuses still follow a change of time zone, DATE-03), and a day picked in a date picker (the picker's day, read in the picker's own calendar). Nothing else converts. `EndDateResolver` adds days to a day; `StatusCalculator` compares days; the finalize plan carries the issue day as well as the finalize moment; `DateWords` and the PDF format a day.
- The model stores `issueDayRaw`, `dueDayRaw`, `validUntilDayRaw`, `paidDayRaw`, `acceptedDayRaw` and `declinedDayRaw` as optional integers. The six `Date` properties they replace stay in SchemaV1 for now, read by nothing except a one-time pass when the store opens (`LegacyDates.convert`) that fills each day from its old moment, in the device's calendar, and clears the moment. Stores made by earlier test builds therefore keep their dates. The six old properties are removed in the schema review before the production CloudKit schema is deployed (15.4); until then SchemaTests lists them as retired.
- This is the same in-place change to SchemaV1 as the numbering change of December 18, under one review (18.4): no new version, no migration stage, and the store written before both changes is opened after them in a test (`Fixtures/StoreBeforeDecember18.store`).
- Sync (M9) inherits this: two devices in different zones store and show the same day, and a conflict on a day is a conflict on one integer. Export by date range (7.8) compares the stored issue day with the range's days; no time zone enters.

**The device's date is wrong at finalize (D2).** `FinalizePrompt.Input` gains the newest finalized document of the same type (`newestFinalized`: its number and issue day), read by the store when the question is built (`newestIssued`). It is not passed for a new version. When today is earlier than that day, the prompt carries a note with both dates and the number; the buttons do not change. A date set ahead cannot be told from a real one and is left alone.

**One calendar for written dates (D4).** Every date the app writes, on documents and in status lines, is formatted in the Gregorian calendar with the user's locale for month names and order. `DayWords` in the Domain is the one place: it formats a `CalendarDay` with a fixed Gregorian calendar, so a device set to the Buddhist or Japanese calendar still prints Dec 18, 2026. The layout engine and the app both call it. Date pickers are given the same calendar.

**The paid date (M4, LIFE-11).** `DocumentStore.setPaidDay(_:to:today:now:)` changes `paidDayRaw` on a paid invoice, refuses a day after today (a day before the issue day is allowed; owner, December 19), and returns a `PaidDayReceipt` holding the earlier day; its Undo, `undoPaidDay`, applies only while the invoice is still paid with the new day (the same rule as L2). Paid On… is in the More menu and the row menu of a paid invoice and opens a sheet with a graphical date picker limited to the issue day through today. Choosing a day saves and closes; the sheet has Cancel and no Save. Mark Paid is unchanged.

**A draft in another currency (M5).** No model change. The editor compares the draft's currency with the profile's and shows one line under the total when they differ.

**Tax changed between an estimate and its invoice (C1).** The comparison is a Domain type, `SourceTaxOffer` (first sketched as `SourceTaxComparison`), given `SourceEstimateFacts` (the source estimate's number, stored total, rate, label and lines), the draft's lines and the rate and label the draft would use now. It returns nil when they agree, or the words' inputs and one of three actions: use the estimate's rate, remove tax, or add the estimate's tax. The store builds it for an invoice draft whose source is a finalized estimate, only while the draft's lines still equal the estimate's (same values in the same order), and only while the draft has not chosen. Choosing sets the draft's `taxRate`, `taxLabel` and `taxFromOriginal`, the fields a version draft already uses, so finalize and the totals need no new path; a new Bool, `sourceTaxSettled`, records that the line was answered. The default stays the current setting. As built it is not a banner above the page: it is a line under the totals with one button, the row a version draft's tax line already uses, and after the choice the same row names the estimate (Tax rate from EST-0019, 6%.) and offers the setting again (`useSourceTax`, `useCurrentTax`).

**The estimate was replaced after the invoice draft was started (C2).** No model change. For an invoice draft with a source, the store reads the newest finalized version in the source's chain; when it is newer than the version the draft was made from, the editor shows one line naming it. No button.

**A new version after the business details changed (L4).** No model change. The version banner compares `profile.snapshot` with the original's `companySnapshot` and adds one sentence when they differ. The behavior (print today's details) stays.

**A finished document whose PDF is missing (L5).** `ShownPDF.finished` already returns nil without bytes. The document's screen shows a plain message in place of the page, and Share, Print and Save to Files are disabled, so the retry alert cannot be reached. The PDF is never drawn again from the fields (LIFE-02). This is also what a document that has synced before its PDF shows (N4).

**The store cannot be opened (R1, R3).** `AppModel` keeps the container and the store as state it can replace. The failure screen (`StoreFailureView`) has Try Again (`retryOpeningStore()`), which calls `StoreFactory.make` again and, when it succeeds, puts the store in place with no restart, and Share Diagnostics in a ••• menu. The diagnostics report takes its counts as optional and carries the failure as the error's type, domain and code, never a document or customer value. No delete or reset here; the full recovery screen (ERR-06) still waits for M9.

**Model changes between tester builds (R2).** From the first TestFlight build, every model change is a new schema version with a migration stage, or that build's release notes say test data is reset. Before that build, SchemaV1 changes in place. A test opens a store file written by the schema as it stood before the two December 18 changes; the file is kept with the Persistence tests and replaced whenever the schema changes again.

**The editor holds a document that is no longer a draft (N2).** `saveDraft` already answers `.noLongerDraft`. The editor then stops scheduling saves, ends editing and closes: to the document's screen when it was finalized, with "(number) was finalized.", or to the list when it was deleted, with "This draft was deleted." A Debug launch argument, `-loseDraft`, deletes the draft behind the open editor, so the next save answers `.noLongerDraft`, for the UI test. The finalized path has no automated test.

### 18.4 M2 schema review

Reviewed December 13, 2026. The rules of section 5.2 are checked by SchemaTests on every run, not by eye, so a later change that breaks one fails the build. The two model changes of December 18, numbering and then calendar days with `sourceTaxSettled`, were reviewed together as one change to SchemaV1 (5.5).

| Check | Result |
| --- | --- |
| Every attribute is optional or has a default | Passed, tested against the built schema |
| No unique attributes or constraints | Passed, tested |
| Every relationship is optional and has an inverse; none denies deletion | Passed, tested (6 relationships) |
| pdfData, thumbnailData and logoData use external storage | Passed, tested |
| Every field the 2.0 release needs is in SchemaV1, including addedByVoice and needsNumberCheck | Passed: the test holds the full field list for the three models, so adding or removing a field fails until the list and this document are updated |
| Enums stored as raw strings, read with a fallback | Passed, tested |
| Decimal survives a save to a file and a reopen | Passed on the Mac |
| Decimal survives iCloud | Not run. Needs the container and a signed build (Steps still to do, spike 1) |
| Development CloudKit schema generated, two-device sync | Not run. Same reason |
| Retired numbers (retiredNumbersData, added December 18: one optional Data holding JSON) and the two Next Number edit times survive iCloud | Not run. The storage is CloudKit-compatible by the rules of 5.2 and is in SchemaTests' field list, but it has not been tested against CloudKit. Same reason |
| The six calendar-day numbers (issueDayRaw, dueDayRaw, validUntilDayRaw, paidDayRaw, acceptedDayRaw, declinedDayRaw: optional integers) and sourceTaxSettled (a Bool with a default), added December 18 | Passed for the rules of 5.2 and in SchemaTests' field list. Not run against CloudKit. Same reason |
| A store written before the December 18 changes opens after them, and its dates become days once | Passed: EdgeCaseTests opens `Fixtures/StoreBeforeDecember18.store` |
| The six retired date properties (issueDate, dueDate, validUntil, paidAt, acceptedAt, declinedAt) | Still in SchemaV1, for one reason: a store from an earlier test build converts once when it opens (`LegacyDates.convert`). SchemaTests lists them as retired, and nothing else reads them. **To do before the production CloudKit schema is deployed:** remove them and `LegacyDates` (15.4; Steps still to do, Round 32) |

The gate in 15.4 is therefore passed for everything that can be checked without iCloud. The schema must not be deployed to production until every row marked Not run is run and the retired date properties are removed.

---

