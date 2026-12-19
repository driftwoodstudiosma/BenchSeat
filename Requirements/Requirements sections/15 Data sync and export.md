## 15. Data, sync and export

#### DATA-01 · Storage

**Priority:** Must

Documents, lines, the profile and synced settings are stored with SwiftData. PDF bytes, thumbnails and the logo use external storage attributes. Files written for sharing are temporary and removed after use.

**Acceptance**

- [ ] The app keeps no document content outside the SwiftData store, apart from three device-only items: the Describe the job words file (VOICE-72), the draft thumbnail cache, and device preferences such as the last filter and the last export date.

#### DATA-02 · Typed model

**Priority:** Must

Types, states, categories and units are stored as enumerations, quantities and prices as decimals. Raw text is kept only while a field is being edited.

**Acceptance**

- [ ] No stored property holds a number as text.

#### DATA-03 · Schema discipline

**Priority:** Must

The schema is declared as a frozen versioned schema with a migration plan from 2.0 onward, and is compatible with CloudKit: every attribute optional or defaulted, no unique constraints, all relationships optional. The production CloudKit schema is deployed before the first TestFlight build, because TestFlight builds use the production environment. The model, including the attributes Describe the job needs, is therefore final by then, and later versions only add to it.

**Acceptance**

- [ ] Changing a model property requires a new schema version and a migration stage.

#### SYNC-01 · Automatic iCloud sync

**Priority:** Must

Following Apple's iCloud guidance, sync is on by default: when the user is signed into iCloud and has chosen Use iCloud (SYNC-05), data syncs automatically through their private CloudKit database with no manual steps. When iCloud is unavailable (signed out, turned off for the app in iOS Settings, or no network), the app works locally without alerts and syncs when it becomes available.

**Acceptance**

- [ ] A draft created on iPhone appears on iPad signed into the same Apple Account.
- [ ] With iCloud signed out, the app works normally, shows no alert, and Settings shows On this iPhone only.

#### SYNC-05 · Choosing iCloud

**Priority:** Must

The first time the app opens, it asks once whether to keep documents in iCloud so they are on all the user's devices, with two choices: Use iCloud (default, highlighted) and Only on this iPhone (or iPad). The choice covers all data; there is no per-document choice. If the user is not signed into iCloud, the question is skipped, setup has two steps (Step 1 of 2 and Step 2 of 2), and the app works locally with nothing synced. The first time an iCloud account becomes available after that, the app asks the same question once, as a sheet over Documents with the same two choices and wording as screen 02; nothing syncs until it is answered, and it is never asked again. Settings shows the current choice and lets the user change it at any time without restarting the app.

Only on this iPhone says what is at stake. In setup, the line under the buttons reads With Only on this iPhone, deleting the app deletes your documents. You can change this any time in Settings. (screen 02). In Settings › iCloud the choice's subtitle reads Deleting the app deletes your documents (screen 40). When it is the current choice, Settings › iCloud adds a Your copy group (screen 40b): Last export, showing the date of the last completed export on this device (EXP-01) or Never, and Export documents, which opens Export. Its footer reads Your iPhone backup includes your documents. Export to keep a copy anywhere. There is no reminder alert or badge. A backup that Out Loud Invoicing can restore is deferred (27.1).

**Acceptance**

- [ ] A fresh install signed into iCloud shows the choice once; it does not appear on later launches.
- [ ] A fresh install with no iCloud account shows Step 1 of 2 and Step 2 of 2 and no iCloud question. Signing in to iCloud later and opening the app shows the question once; until it is answered nothing reaches CloudKit.
- [ ] Choosing Only on this iPhone keeps all data on the device and nothing reaches CloudKit.
- [ ] Switching to Use iCloud in Settings starts syncing existing documents without a restart and without duplicates.
- [ ] Switching to Only on this iPhone keeps every document on the device, stops syncing, and explains that copies already in iCloud stay there until removed from iOS Settings.
- [ ] With Only on this iPhone chosen on a fresh install, Settings › iCloud shows Last export · Never; after a Save to Files export completes, it shows that day's date.
- [ ] With Use iCloud chosen, the Your copy group is not shown.

#### SYNC-02 · Sync status

**Priority:** Should

Settings shows the iCloud state: syncing, up to date, not signed in, or a problem with a short explanation.

**Acceptance**

- [ ] Signing out of iCloud changes the status within a minute.

#### SYNC-03 · Conflicts

**Priority:** Must

Finalized documents never change, so conflicts are limited to drafts, statuses and settings (a draft that is finalized on one device while it changes on another is covered by SYNC-06). The most recent change wins per record, with no prompt; this includes Mark Paid and Mark Unpaid made on different devices (void is the exception and always wins, LIFE-06). A draft edited on two devices at once keeps the later save.

**Acceptance**

- [ ] Marking the same invoice paid on two devices results in one Paid state.
- [ ] Marking an invoice unpaid on one device after it was marked paid on another leaves it unpaid on both after sync.

#### SYNC-06 · Finalizing wins

**Priority:** Must

Once a document is finalized on any device it stays finalized on all of them, in the same way that void is final (LIFE-06). An edit made to the same draft on another device, before that device learned of the finalize, is dropped when the devices sync: the finalized content, number, totals and PDF stand. If the same draft was finalized on two devices while both were offline, the earlier finalize stands; the later one is discarded and its number is skipped (NUM-06). The device whose version was discarded says so once, on that document's screen, and that if the user already sent their copy they should send this one again. Nothing is renumbered and no stored PDF is redrawn.

**An editor left open** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). When the editor holds a document that is no longer a draft, because it was finalized or deleted somewhere else, it stops taking input and closes: to the document's screen with the message EST-0019 was finalized., or to Documents with This draft was deleted. Nothing typed after that is written anywhere. It cannot happen on one device today; sync will need it.

**Acceptance**

- [ ] Finalize a draft on an iPhone that is offline, change a line of the same draft on an iPad, then reconnect both: both show the finalized document with the iPhone's lines, total and PDF.
- [ ] Finalize the same draft on two offline devices, then reconnect: both show one finalized document, with the number and PDF of the earlier finalize, and the next document takes the number after the skipped one.
- [ ] A finalized document never returns to Draft on any device.
- [ ] With a draft open in the editor and deleted behind it, the next change closes the editor to Documents with "This draft was deleted.", and the draft is not in the list.
- [ ] With a draft open in the editor and finalized on another device, the editor closes to the finished document with "EST-0019 was finalized."

#### SYNC-04 · Account changes

**Priority:** Must

If the iCloud account changes, the app shows the new account's data and never merges two accounts' documents.

**Acceptance**

- [ ] Signing into a different Apple Account does not show the previous account's documents.

#### EXP-01 · Export

**Priority:** Must

Export (Settings › Export) lets the user choose a date range and document types, shows what will be produced, and then saves or shares it.

- **Range:** This year, Last year or Custom. Custom shows From and To rows in action blue; each opens the compact calendar (DATE-04), and a To date earlier than the From date cannot be chosen. A document is in the range when its issue date (the finalize date printed on the PDF, DATE-01) falls within it, both ends included.
- **Types:** Estimates and Invoices switches, both on by default.
- **What is included:** finalized documents only. Drafts and documents in Recently Deleted are never included. For a document with newer versions only the current version is included; earlier versions stay in Previous Versions (LIFE-09). Void invoices are included, with the VOID mark on every page (PDF-06), and paid invoices with the PAID mark (PDF-11).
- **Summary:** a card names the folder (Out Loud Invoicing 2026 for a full year, Out Loud Invoicing Jul 1 – Dec 8, 2026 for a custom range) and says how many PDFs it holds, with a spreadsheet (CSV), and that void invoices are marked VOID. It updates as the range or types change.
- **Nothing to export:** when the choices match no documents (for example both switches off, or an empty range), the card reads No finished documents in this range, with Turn on Estimates or Invoices, or choose another range under it, and its folder icon turns gray (screen 41d). The buttons stay enabled; tapping either one explains that there is nothing to export instead of writing an empty folder.
- **Save to Files** (the main button) opens the system Save to Files picker and writes the folder, unzipped, wherever the user chooses (On My iPhone, iCloud Drive or another provider).
- **Share as zip** (a secondary text button) puts the same contents in one zip, named like the folder, and opens the share sheet for emailing or AirDropping.
- **Contents and names:** each PDF uses the same file name as when shared (SEND-05, for example INV-0042 Rosa Kettering.pdf; INV-0042 v2 Rosa Kettering.pdf for a new version). The CSV is named after the folder (Out Loud Invoicing 2026.csv) and follows EXP-02. If two files would get the same name (for example duplicate numbers from offline devices, NUM-05), the later one gets (2), then (3), before the extension.
- **Progress and failure:** while files are prepared, the two buttons are replaced by a card reading Preparing (n) documents with a progress bar and (done) of (n), and an outlined Cancel button (screen 41e). Cancel, or a failure such as running out of storage, leaves nothing half-written: no partial folder or zip is saved or shared, and a failure shows a plain message saying what happened and to try again. Temporary files are always removed.
- **Last export:** a completed export (Save to Files written, or the zip shared from the share sheet) records its date on this device. It is not synced, and a cancelled or failed export does not count. Settings › iCloud shows it when documents are kept only on this device (SYNC-05).

**Acceptance**

- [ ] Save to Files for last year writes a folder with one PDF per finalized document and a CSV with one row each, with no zip.
- [ ] Share as zip opens the share sheet with one zip containing the same files.
- [ ] Choosing Custom shows From and To rows in action blue; each opens the compact calendar, and the summary updates its count and folder name.
- [ ] A To date earlier than the From date cannot be chosen.
- [ ] An invoice finalized on Dec 31 is in This year; one drafted on Dec 31 and finalized on Jan 2 is in the next year.
- [ ] Drafts and documents in Recently Deleted are never exported.
- [ ] After INV-0042 gets a new version, the export holds INV-0042 v2 Rosa Kettering.pdf and not the original.
- [ ] A void invoice is exported with VOID on every page.
- [ ] With both switches off, the card reads No finished documents in this range, and tapping Save to Files explains why without opening the picker.
- [ ] Two documents that would share a file name are saved as name.pdf and name (2).pdf.
- [ ] Cancelling during Preparing leaves no folder or zip behind.
- [ ] A completed Save to Files updates Last export; a cancelled export does not.
- [ ] The CSV in last year's folder is named Out Loud Invoicing 2025.csv and its row count equals the number of PDFs.

#### EXP-02 · CSV columns

**Priority:** Must

The CSV has: type, number, version, status, customer, job name, address, issue date, due or valid-until date, subtotal, tax, total, currency, paid date, voided date and source estimate number. Dates are ISO 8601 and amounts use a dot decimal. It has a header row, then one row per exported document (the same set as the PDFs, EXP-01), sorted by issue date, oldest first, then by number. Subtotal and tax are filled whether or not tax applies (tax 0.00 when none), so every row has the same columns. Should line-level columns ever be added, an unfinished line's missing quantity, rate and amount are left empty, never 0 (PDF-04).

**Acceptance**

- [ ] The CSV opens correctly in Numbers and Excel.
- [ ] The CSV rows are in issue-date order and match the PDFs in the folder one to one.

---

