# Out Loud Invoicing: steps still to do

Work that a milestone called for but that could not be finished when the milestone was built. Each round adds a section. Tick a box when the step is done, and move a finished section to the bottom under Done.

_Last updated December 13, 2026._

---

## Round 1 · The M1 spikes that could not be run

Milestone M1 asked for six spikes. Two were run on the Mac and passed (Decimal in the local store; rebuilding the store on one file). The four below need iCloud, and this Mac had no signing identity, no developer team and no iCloud container. Two more were only checked against the SDK and still need a device.

The full findings so far are in Technical Design section 18.3. When a spike below is run, write its result into that table and change its row from "Not run".

### Before any of them can start

- [ ] Apple Developer Program membership is active under the seller name.
- [ ] The bundle ID and iCloud container are confirmed. Likely values: `com.driftwoodstudios.outloudinvoicing` and `iCloud.com.driftwoodstudios.outloudinvoicing`. The container can never be renamed or deleted once it is registered.
- [ ] The confirmed bundle ID and the team ID are written into `OutLoudInvoicingCodebase/Config/Identity.xcconfig`.
- [ ] The iCloud capability (CloudKit, with the container) and the Remote notifications background mode are added to the project with an entitlements file (Technical Design 3.3).
- [ ] Two devices, or one device and one simulator, are signed in to the same Apple Account. A second Apple Account is on hand for spike 3.
- [ ] A throwaway spike build exists that uses the CloudKit development environment, never production.

### Spike 1 · Decimal through iCloud

**Question:** does a `Decimal` come back exactly the same after it has synced to another device?

**Why it matters:** if it does not, amounts must be stored as text behind a computed property (Technical Design 5.3). This must be settled before the schema review gate at the end of M2, because the production schema can only be added to.

- [ ] Save the test values on device A: 0.1, 0.333, 1.005, 33.125, 62.505, 820, 999999999.99, 999999999.999, plus a few hundred random values up to 9 whole digits and 3 decimals.
- [ ] Wait for device B to receive them and compare every value for exact equality.
- [ ] Look at the record in the CloudKit Console and note the field type CloudKit gave the property.
- [ ] Record the result. If any value differs, switch the schema to the text fallback before M2 ends.

### Spike 2 · Switching iCloud on and off without restarting

**Question:** can the app rebuild its store with and without iCloud, on the same file, while it is running?

**Why it matters:** TD-07 and SYNC-05 promise that the iCloud choice changes in Settings with no restart. The fallback is to apply the change on the next launch with a clear message.

- [ ] Start in Only on this device, create documents, switch to Use iCloud in place. Confirm the existing documents upload and appear on device B once each, with no duplicates.
- [ ] Switch back to Only on this device. Confirm the documents stay on device A, and that changes made now do not reach device B.
- [ ] Switch back and forth five times, editing between switches. Confirm nothing is duplicated, lost or stalled.
- [ ] Switch while an edit is unsaved. Confirm the edit survives.
- [ ] Record the result. If it is not reliable, write the next-launch fallback into TD-07 and SYNC-05.

### Spike 3 · Signing out of iCloud and changing account (owner item A5)

**Question:** what happens to the documents on the device when the user signs out of iCloud, signs back in, or signs in to a different Apple Account?

**Why it matters:** the documents currently promise three different things (SYNC-01, SYNC-04, TD-07). The rule, the notice text and the Settings › iCloud screen for "not signed in" are written from what this shows.

- [ ] With synced documents on device A, sign out of iCloud in iOS Settings. Note whether the documents stay, disappear or become read-only, and whether the app keeps working.
- [ ] Create a document while signed out.
- [ ] Sign back in to the same account. Note whether the earlier documents return and what happens to the one made while signed out.
- [ ] Sign out again and sign in to a second Apple Account. Note what the app shows, and confirm the two accounts' documents are never merged (SYNC-04).
- [ ] Record the result. Then the owner decides the rule, and Settings › iCloud "not signed in" is drawn and screen 40 updated.

### Spike 4 · Seeing sync problems (owner item B11)

**Question:** can the app tell when sync is failing, for example when the iCloud account is full?

**Why it matters:** it decides what the sync status line may claim (SYNC-02), and whether screen 40 may say "Up to date · Last synced 2 minutes ago".

- [ ] Listen for the event notification that the underlying iCloud container posts for each import and export, and log what arrives during a normal sync.
- [ ] Turn on Airplane Mode, make changes, turn it off. Note which events and errors appear.
- [ ] Fill the test account's iCloud storage, or use an account that is already full, and make a change. Note whether a quota error can be seen.
- [ ] Note whether a reliable "last synced" time can be read.
- [ ] Record the result. Then the owner decides the two or three plain messages and what the status line may say.

### Later, on devices · the two spikes checked only against the SDK

These are not blocking. The design matches the SDK; what is missing is behavior on real hardware, which the Describe the job rounds measure anyway.

- [ ] **Speech recognition while talking.** Run both speech engines on an iPhone 11 or SE 2nd generation, an iPhone 13 or 14, and an iPhone 15 Pro or later. Note the delay before words appear and whether words arrive while the user is still talking. Planned for round V0 (M7a).
- [ ] **Apple's on-device model returning typed lines.** On a device with Apple Intelligence, ask for lines in the schema from Technical Design 7.5, with `Decimal` amounts, and note whether the output always fits the schema. Planned for round V2 (M7c).

## Round 2 · Milestone M2 · what the store could not check without iCloud

The store, its operations and the schema rules are built and tested on the Mac. These steps finish the schema review gate (Technical Design 15.4 and 18.4). They need the same prerequisites as Round 1.

- [ ] Open the store in Use iCloud mode with the real container name. This path of `StoreFactory.make` has never run.
- [ ] Generate the development iCloud schema by running the app with every model and every property filled in at least once.
- [ ] In the CloudKit Console, check that the three record types and all their fields are there, and that pdfData, thumbnailData and logoData are assets.
- [ ] Run Round 1, spike 1 (Decimal through iCloud) against the real models.
- [ ] Do not deploy the schema to production until these pass. After deployment only additive changes are allowed.

## Round 3 · Milestone M3 · parts of the list that wait for later screens

The list works with sample data. These parts were left as stand-ins, on purpose, because the screen each one needs is built in a later milestone. Each should be ticked when that milestone replaces it.

- [ ] **Real thumbnails (M4).** Rows show a stand-in drawing of a page. Replace it with the miniature of the real first page, so a six-line job looks fuller than a two-line one (LIST-03).
- [ ] **The sample estimate's page (M4).** It is a stand-in drawn in SwiftUI with the system font. Replace it with the real page in Arimo from the layout engine (SAMPLE-01, PDF-01).
- [ ] **Row share button (M4 and M6).** It opens the document for now. It should share the stored PDF, or open Preview on a draft (LIST-10).
- [ ] **Choosing a draft estimate in the picker (M4).** Tapping a draft does nothing yet; it needs the page drawn to finalize it on the way (screen 11c, NEW-04).
- [ ] **Row menu: Share, Replace with new version, Delete, Void (M4 to M6).** The menu has Mark paid, Mark unpaid, Start invoice, Mark accepted, Mark declined, Mark Open again and Duplicate.
- [ ] **The document screen (M5 and M6).** Opening a row, New estimate and New invoice lead to a stand-in screen.
- [ ] **Settings button on the list (M8).** Not shown yet.
- [ ] **Statuses at midnight (M11).** A list left open overnight does not yet turn Unpaid into Overdue until it redraws.
- [ ] **String Catalog pass (M11).** Only the plural phrases are in the catalog; the rest are picked up when the project is next opened in Xcode.
- [ ] **Redraw the golden screens that say Open · Until Dec 31** as Open · Valid until Dec 31 (05, 05c, 05d, 06, 09, 11 and their copies). Decided December 13; the app already says Valid until.

For the owner, on a real phone (from the plan's M3 checklist):

- [ ] Hold the app beside the golden screens. Check five rows fit, amounts line up and status is quiet text.
- [ ] Try it with large text.

---

## Done

Nothing yet.
