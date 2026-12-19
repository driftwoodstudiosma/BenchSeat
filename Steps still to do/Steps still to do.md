# Out Loud Invoicing: steps still to do

Work that a milestone called for but that could not be finished when the milestone was built. Each round adds a section. Tick a box when the step is done, and move a finished section to the bottom under Done.

_Last updated December 13, 2026._

_December 19, 2026: the Word review copies were removed, so the "rebuild the Word copies" step was dropped from every round. Open only the round you are working on; there is no need to read this file whole._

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

- [x] **Real thumbnails (M4).** Done in M4. Rows show a stand-in drawing of a page. Replace it with the miniature of the real first page, so a six-line job looks fuller than a two-line one (LIST-03).
- [x] **The sample estimate's page (M4).** Done in M4, except that the face is Arial until the Arimo files are added (round 4). It is a stand-in drawn in SwiftUI with the system font. Replace it with the real page in Arimo from the layout engine (SAMPLE-01, PDF-01).
- [x] **Row share button (M6).** Done in M6; confirmed and given a UI test (`testRowShareButton`) December 14. It opened the document at first. It should share the stored PDF, or open Preview on a draft (LIST-10).
- [x] **Choosing a draft estimate in the picker (M6).** Done: it asks Finalize and accept this estimate? with Finalize, Accept and Start Invoice (`testInvoiceFromADraftEstimate`; confirmed December 14). Moved from M4: the page can be drawn now, but the step also needs finalize. Tapping a draft does nothing yet; it needs the page drawn to finalize it on the way (screen 11c, NEW-04).
- [x] **Row menu: Share, Replace with new version, Delete, Void (M4 to M6).** Done: the menu now also holds Share, Replace with New Version, Previous Versions, Void Invoice and Delete, by state (confirmed December 14). The menu has Mark paid, Mark unpaid, Start invoice, Mark accepted, Mark declined, Mark Open again and Duplicate.
- [ ] **The document screen (M5 and M6).** Drafts and new documents open the editor (done in M5). Finished documents still open a stand-in screen (M6).
- [x] **Settings button on the list (M8).** Not shown yet.
- [ ] **Statuses at midnight (M11).** A list left open overnight does not yet turn Unpaid into Overdue until it redraws.
- [ ] **String Catalog pass (M11).** Only the plural phrases are in the catalog; the rest are picked up when the project is next opened in Xcode.
- [ ] **Redraw the golden screens that say Open · Until Dec 31** as Open · Valid until Dec 31 (05, 05c, 05d, 06, 09, 11 and their copies). Decided December 13; the app already says Valid until.

For the owner, on a real phone (from the plan's M3 checklist):

- [ ] Hold the app beside the golden screens. Check five rows fit, amounts line up and status is quiet text.
- [ ] Try it with large text.

## Round 4 · Milestone M4 · the document page

The layout engine, the three templates, the PDF, thumbnails and the PAID and VOID stamps are built and tested. These are still open.

- [x] **Add the Arimo font files.** Done December 13: Arimo-Regular.ttf, Arimo-Bold.ttf (version 1.33) and Arimo-OFL.txt are in the Services package's Resources. The page pictures and sample PDFs were made again in Arimo, the embedded-face test runs, and lint fails if a file is missing.
- [x] **Show Arimo's licence in Settings › About › Acknowledgements (M8).** It is the SIL Open Font License 1.1, not Apache 2.0 as first written. The text to show is Arimo-OFL.txt (SET-04).
- [ ] **Preview with Finalize (M6).** The stand-in document screen shows a draft's page with its provisional number. The Preview screen itself (Edit, the template and paper label, Pinch to zoom, Finalize; screens 24 and 24c) comes with finalize.
- [x] **The page under a header that scrolls with it (M6).** Done: finished documents in M6; the sample screen on December 14, now one scrolling column with Start Your First Invoice pinned at the bottom. On the sample estimate and the stand-in document screen the page scrolls by itself under a fixed header. Screens 27 and 28 show the amount and buttons scrolling away with the page.
- [x] **A logo on the sample data (M8).** The fixtures have no logo, so no screen shows one yet. The layout with a square and a wide logo is covered by the page pictures.
- [x] **Template and Paper size screens (M8).** The templates exist; choosing one is in Settings (screens 35b, 35c, 35g).
- [ ] **Draft thumbnails kept on disk (M11, only if needed).** They are drawn on demand and kept in memory (Technical Design 7.3).

For the owner (from the plan's M4 checklist):

- [ ] Open the sample PDFs in `Claude outputs/M4 sample PDFs/` on your Mac and print one. Check the total, the fonts and the page breaks.
- [x] Confirmed December 13: the two-column customer and job block, and Draft in place of a missing number.
- [x] Decided December 13: the tax row keeps "on $1,400.00" for partly taxed documents, and a document with tax on but nothing taxable still shows the $0.00 tax row.
- [ ] **Redraw the golden screens that show the customer and job on one line** (24, 24c, 28 and the other finished-document screens) as the two columns on 35c. The owner chose on December 13 to leave the pictures as they are for now. Scope when it is done: the one-line block is in about 95 canvas boards (Preview and every finished-document screen, all five sample customers, with their dark, iPad and iPhone Duo copies), and Open · Until Dec 31 is in about 95 boards (every screen that shows the list). Rendering needs Playwright and Node (tools/canvas/README.md), which are not installed on the owner's Mac; installing them needs the owner's OK.

## Round 5 · Milestone M5 · the editor

Writing an estimate by hand works from New to Preview (scenario A), with ten UI tests. These are still open.

- [x] **Preview with Finalize (M6).** Built in round 6.
- [ ] **Describe the job button (M7a).** Shown only in the full test build; it does nothing yet.
- [x] **Company header opens the profile (M8).** Tapping the header, and Add your business name, do nothing yet (EDIT-06).
- [ ] **Phone shaping outside North America.** Numbers are shaped as (515) 555-0163 for US and Canadian regions; elsewhere they stay as typed (EDIT-04). Other countries' patterns need their own rules and tests.
- [ ] **Full postal address from a suggestion.** Choosing one fills the street and town as shown in the list, without state and ZIP (EDIT-05). Resolving the full address costs one more request to Apple per choice.
- [ ] **iPad (M10).** The line sheet is an inspector beside the page, untested on iPad beyond building. Return for Add + another is not wired.
- [ ] **Reopening on the same line after the app is closed** (scene storage) is not built.
- [ ] **Dark mode and large text passes** on the editor were not done in this round.

For the owner to settle:

- [x] **Job details when empty.** Decided December 13: the row shows the hint "Job name, address, phone, email", as on golden screens 12, 12b and 12c. Requirements EDIT-04 now says so.
- [x] **Wording I had to write** (accepted December 13), not on a golden screen: "Delete this draft?" with "It moves to Recently Deleted, where it is kept for 30 days."; "Discard this line?" with Discard line and Keep editing; "No description" on a line without one.
- [x] **The drag handle** (accepted December 13) is three lines, not the six dots drawn on the golden screens (no such system symbol).
- [x] **Buttons under the keyboard.** (accepted December 13) In the line sheets, Add line and Done are covered while the keyboard is up, as drawn on 15b: Done on the keyboard, then Add line. Try it one-handed and say if it is one tap too many.

For the owner, on a real phone (from the plan's M5 checklist):

- [ ] Write a real estimate from one of your own jobs, standing up, one-handed. Note anything slow or awkward.

## Round 6 · Milestone M6 · lifecycle

Finalize, share, invoice from an estimate, mark paid, new version, void and Recently deleted work (scenarios A to D), with seven UI tests. These are still open.

- [ ] **Scenario G, numbering (M9).** The next number, the prefix and never reusing a number are built and tested in the store. Setting the next number and the prefixes by hand is in Settings › Numbering (done in M8, with a UI test). Finding two documents with one number, and Reissue, need two devices (M9).
- [x] **Add business name at finalize (M8).** The note is shown; the button that opens the profile waits for the profile screen (SEND-10).
- [x] **Settings (M8).** The gear opens a sheet with Recently deleted only.
- [ ] **iPad and iPhone Duo (M10).** Where the share sheet and the question popovers point, and keeping the page off the fold are untested beyond building.
- [ ] **Dark mode and large text passes** on Preview, the finished-document screens, Previous versions and Recently deleted were not done in this round.
- [x] **Notes in the finalize question.** Closed December 14 (owner): the standard iOS dialog stays and shows the notes (no customer, past date, zero total) as plain text. Under ADAPT-05 a golden screen fixes a confirmation's wording and buttons, not its layout, so the tinted boxes drawn on 25c to 25g are not built.

For the owner to settle:

- [x] **Wording I had to write** (accepted December 14), not on a golden screen: "Delete EST-0018?"; "The draft INV-0042 v2 will be discarded."; "No tax, as on the original." with "Add Sales tax (7%)"; in Recently deleted, "Delete now?" with "It is removed from all your devices. This can't be undone.", "Nothing deleted" and "Deletes in 12 days".
- [x] **The amount on a finished document** is Large Title bold, as drawn on 27 and 28. Decided December 14: the screens stand, and the Styling Guidelines type table now says so.
- [x] **Couldn't prepare the PDF** names the device, your iPhone or your iPad. Decided December 14; ERR-05 now says so.
- [x] **A draft that cannot be finalized yet opens in the editor.** Agreed December 14; it is Requirements SEND-13.

For the owner, on a real phone (from the plan's M6 checklist):

- [ ] Run scenarios A to D yourself.
- [ ] Share a PDF to yourself by Messages and by email, and open it on another device.

---

## Round 7 · Milestone M8 · Settings and profile

Settings, the company profile and logo cropper, Template, the document defaults, Numbering, Sales tax and About work, and scenario F passes as a UI test. Done items from earlier rounds are ticked above. These are still open.

- [ ] **iCloud and Export rows, and the Your copy section (M9).** Left out of the Data group until sync and export exist.
- [ ] **The Describe the job group (M7).** Left out until voice exists.
- [ ] **First-run setup (M9).** The term, profile and iCloud steps (screens 01b and on) are not built; a new install starts with an empty profile and the defaults.
- [ ] **Diagnostics: iCloud status (M9).** The file says Only on this device for now.
- [ ] **Duplicate number and Reissue (39c, M9).**
- [ ] **iPad and iPhone Duo (M10).** Settings pushed in the list's column beside the document, the cropper's size and the popovers are untested beyond building.
- [ ] **Dark mode, large text and VoiceOver passes** on the new screens. The cropper's adjustable action and Move actions are built but were not tried with VoiceOver on.
- [ ] **A logo from Files, a HEIC and a PDF on a device.** The reader is tested with made-up files; choosing from Files and the photo library was tried in the simulator with a photo only.
- [ ] **Tapping a template's page opens it; so does the rest of the row.** Pinch to zoom on the preview comes from the PDF view and was not tried by hand.

For the owner to settle:

- [ ] **Where Help and support goes** (items waiting for the owner B1 and F12). The row opens a placeholder address at support.outloudinvoicing.example, which leads nowhere. The real address goes in `SupportPage` in SettingsWords.swift. Privacy is settled: one row, opening https://www.driftwood-studios.com/outloud-invoicing/privacy/ (the page is not live yet).
- [ ] **Screen 35 still draws the old About group** (golden screens are left as is); SET-04 is the rule.
- [ ] **No golden screen shows the Estimates and Invoices empty states** added in testing remediation (LIST-11). Their wording is mine: "No estimates yet", "Estimates appear here.", "No invoices yet", "Invoices appear here."
- [ ] **No golden screen shows the sample invoice**, and screen 35 still reads View sample estimate where the app now reads View sample document (SAMPLE-01). My wording: "Sample invoice", "View sample invoice", "Start your first invoice", "View sample document".
- [x] Redraw screen 05b with the Top button: superseded by the Top bubble (Round 16). Was: (LIST-13), iPhone light and dark, and the iPad and iPhone Duo scrolled lists. Boards `S05bListScrolled` and `DarkS05bListScrolled`. For the owner, on the design canvas.
- [ ] **Top bubble while the list is still moving** has no UI test: the test tool waits for the list to settle before it taps. Checked by hand in the simulator after the December 14 fix.
- [ ] **Top bubble: check by hand** that a status bar tap still scrolls the list to the top on a phone (the simulator and UI tests cannot tap the status bar), and try it with VoiceOver, Voice Control ("Top") and Reduce Motion. After Top, the large Documents title stays small until the list is pulled down; say if that should be fixed.
- [ ] **Draw an editor line with the ochre Needs hours and a price note** (VAL-04, decided December 14). No golden screen shows it; screen 18 shows only the red state after Preview.
- [ ] **Redraw screen 03 with View sample invoice** (LIST-11, decided December 14), with its dark, iPad and iPhone Duo copies.
- [ ] **Redraw the list screens with paid rows as Paid, no date** (LIST-04, decided December 14): 05, 05b to 05f, 06, 06b, 09, 43, 46, 46b and their copies. Screen 31 keeps Paid · Dec 1.
- [x] **The golden list screens draw the gear in the navigation bar.** Right again since December 14: the gear is in the bar at the top of the list and gives way to Top when scrolled (SET-05). Not yet looked at on iPad and iPhone Duo (M10).
- [ ] **Screen 07 still draws the line Drafts get a number when you finalize them.** It was removed from the app in testing remediation (LIST-07).
- [ ] **The Require Face ID sentence now sits under About** because the summary screen that held it is gone (PRIV-05). Say if it should go elsewhere or only on the website.
- [x] **Settings is pushed, not a sheet.** Decided December 14: pushed, as on screen 35 (Requirements SET-05). Other sheets may become pushes later; that is a separate look.
- [x] **Wording I had to write** (accepted December 14): the term question with one draft or none; Custom days; the prefix problems; the logo messages and menu; the Payment instructions footer; the Acknowledgements line. (The Privacy summary was removed in testing remediation.)
- [x] **ID number labels.** Decided December 14: the footer adds "Tap a label to change it." (PROF-02).
- [x] **Custom days are limited to 1 to 365.** Accepted December 14 (SET-03).
- [x] **Currency lists the currencies in use today.** Kept, as is typical (MONEY-03).

For the owner, on a real phone (from the plan's M8 checklist):

- [ ] Turn tax on and run scenario F yourself.
- [ ] Add your own logo from Photos and from Files, square and wide, and look at it on a PDF.

---

## Round 8 · Capitalization (December 14)

The app's labels follow Apple's convention (Styling Guidelines 3.3). Code, tests and documents are done. Still open:

- [ ] **Redraw the golden screens with title-style labels.** Most screens show one: Mark Paid, New Estimate, Add Line Item, View Sample Invoice, Replace with New Version, Company Name. All four folders. Until then section 3.3 wins over the pictures for capitalization only.
- [ ] **Redraw screen 03b** (Couldn't Open Your Documents) with Try Again as the only button and a ••• menu in the navigation bar that holds Share Diagnostics (ERR-06, decided December 14). All four folders.
- [ ] **Build the recovery screen that way in M9.** Today `RootView` shows a placeholder with no buttons; the full screen comes with sync.
- [ ] **Owner to confirm the strings Claude was unsure about** (listed in the December 14 report): the choice lists on Invoices Due and Estimates Valid For stay sentence case like the values; Only on this device and Use iCloud (M9, not built) are left as written; Estimates Valid For capitalizes its last word; Price per Ft and Sq Ft capitalize the unit; This Line in the new line sheet; the full-sentence alert titles The logo couldn't be saved and That file can't be used as a logo stay sentence case.

## Round 9 · Finalizing with a missing name (December 15)

SEND-10 now asks one question when a business name or customer is missing (Option B). Code, tests and documents are done. Still open:

- [ ] **Redraw 25d and 25g, and draw 25h**, on iPhone, iPad and iPhone Duo, Light and Dark: 25d Finalize EST-0019 without a customer? with Finalize, Add Customer and Finalize and Don't Ask Again (a third button, December 19; Round 33); 25g Finalize EST-0019 without your business details? with Finalize and Add Business Details; 25h Finalize EST-0019 without your business details or a customer? with Finalize and Add Them First (reworded December 18, Round 23). A sheet, Finalize filled, no Cancel, no message.
- [ ] **Rebuild the Requirements Word copy** with tools/docx/build.py and fix.py once pandoc and python-docx are on the Mac (not installed; see the December 14 note).
- [ ] **Run the Styling Guidelines 2.8 review on the three screens** once they are drawn; the app's sheet was checked in the simulator on December 15.

## Round 10 · Eight open questions (December 15)

Sections 3, 5, 6 and 7 of the handoff are built, with tests and documents. Still open:

- [ ] **Redraw 03 and 07** with one miniature page on the empty card, every device and mode.
- [ ] **Redraw 31d** as the INV-0041 v2 draft with the banner and Discard, and rename it "31d New version draft - paid invoice.png" in every device and mode.
- [ ] **Redraw 35 Settings - full scroll** (and the folded form) without View Sample Document in About.
- [ ] **Draw 07b Documents - draft deleted** with the Draft deleted · Undo message.
- [ ] **Run the Styling Guidelines 2.8 review** on those screens once drawn.
- [x] **Owner: deleting a finalized estimate** (Requirements still undefined, 25). Decided December 16: delete at once with Undo (Round 13).

## Round 11 · Invoice from an estimate, option F (December 15)

The picker, its tests and the documents are done. Still open:

- [ ] **Draw 11 and 11b again, and new 11d, 11e and 11f**, every device and mode (Golden Screens README). Check Tom Alvarez and Priya Nair are not real businesses, and pick an invoice number for Priya Nair other than INV-0039, which is Pat Lindqvist's.
- [ ] **Run the Styling Guidelines 2.8 review** on screens 11 to 11f once drawn.
- [x] **UI tests for the two cases the fixtures couldn't reach:** new fixtures `invoiced`, `invoicedQuotes` and `emptyQuotes`; tests for "No estimates without invoices" and the Quote wording of both empty states (December 15). Both buttons now share the card's width.


## Round 12 · Editor fixes (December 16)

The code, tests and documents for the owner's editor decisions are done (Requirements 1.54, Technical Design 1.52, Styling Guidelines 0.41). Still open:

- [ ] **Draw the editor screens again**, light and dark, and the iPad and iPhone Duo versions where they exist (Golden Screens README):
  - Name size, Contacts button and Job Details row: 12, 12b, 12c, 13, 14, 14b, 14c, 14d, 14e, 14f, 44, 46.
  - New line flow: 15, 15b, 16, 16b, 16c (retired as drawn; they become the line sheet on a new row), 17, 17b.
  - Unfinished lines: 18 (red becomes ochre), 21, 24 and 24c (the strip), and a new 25i, Finalize EST-0019 with 1 unfinished line? with Finalize and Fix Them First.
- [ ] **Run the Styling Guidelines 2.8 review** on those screens once drawn.
- [x] **Owner to confirm the detail line for a missing quantity:** Labor · $85.00 per hr (per day, each, per ft, per sq ft). Claude Code's proposal; the canvas did not draw this case. Confirmed by the owner, December 16.
- [x] **Owner to decide whether the PDF's customer name grows.** It prints at 10.5 pt bold, the same size as a line, while the editor page now shows 16 pt against 15 pt lines. Changing it is a PDF-03 change and needs the owner's OK. Owner, December 16: leave it as is for now; the owner may ask for a change later.
- [x] **Fit check on the smallest iPhone** (iPhone SE 3rd generation, iOS 27.2, UI test `testLineSheetFitsAboveTheKeyboard`, December 16): it fits, with one catch for the owner. With the keyboard up, the label, live amount, Description and the keyboard bar sit above the keyboard. The Hours and Rate fields are behind the bar while the description is being typed; Next scrolls each one into view above the bar, so they are reached in order. With the keyboard hidden, everything shows and the bottom row has 52 pt targets. On the iPhone 17 everything is above the bar from the start. As on every iPhone, iOS raises the sheet to full height while the keyboard is up.
- [x] **Owner to decide whether the SE needs a tighter line sheet** so Hours and Rate also show while the description is being typed (for example less space between the rows at small heights). Not changed without the owner's OK. Owner, December 16: leave it for now; the owner will test on the device and ask for changes if needed.
- [ ] **iPad editor layout and tests (found December 16).** The editor UI tests were run once on the iPad Pro 11-inch simulator (iOS 27.2); ci.sh still runs them on iPhone only. The owner judged the iPad editor does not look right; to be reviewed against the iPad golden screens (46, 46b) before more iPad testing. What the run showed:
  - With the Documents list showing, the line panel opens over the page, which is dimmed, instead of beside it.
  - Tapping the dimmed page closes the panel in most tests, but not after Job Details has been opened and filled in (`testWriteAnEstimateUpToPreview`, 2 of 2 runs); the cause is not found.
  - The UI test helper now closes the panel by tapping the page when there is no sheet grabber; 20 of 21 editor tests pass on the iPad with it.

## Round 13 · Undo or ask first (December 16)

The six changes, their tests and the documents are done (Requirements 1.55, Styling Guidelines 0.42). Still open:

- [ ] **Redraw 31d.** It shows the old question ("You'll get an editable copy, INV-0041 v2…" with Replace with new version). The question is back, with the paid message from LIFE-05 and the buttons Start New Version and Cancel. Round 10's redraw (the v2 draft with its banner) still stands: draw the question and the draft as 31d and 31e, or as the owner prefers, every device and mode.
- [ ] **Redraw 11b** with the new title "EST-0017 already has INV-0042" and the message line "INV-0042 is Unpaid, $820.00. Another invoice would bill Rosa Kettering a second time for this job." (fold this into Round 11's redraw of 11b).
- [ ] **Draw the toasts** if the owner wants them on the canvas: EST-0018 marked open · Undo, EST-0018 deleted · Undo, Logo removed · Undo.
- [x] **Owner: Remove Logo inside the company profile sheet.** Decided December 16: the one toast moves to its own window above the app, so it shows over sheets (`ToastLayer`, UI test `testRemoveLogoThenUndoInTheCompanySheet`).
- [ ] **Redraw 35 Settings - full scroll** (and the folded form) without the Require Face ID footer under About (PRIV-05, December 16), along with Round 10's redraw of 35.
- [ ] **Run the Styling Guidelines 2.8 review** on 11b and 31d once drawn.
- [ ] **ci.sh may not run the Services tests (found December 16).** In the December 16 run its Services step printed "Supported platforms for the buildables in the current scheme is empty", said Testing started and moved on after about 8 seconds, with no test results. Check the Services step's command and confirm the snapshot and PDF tests really run.

## Round 14 · Print (December 16)

Print, Print Draft, the DRAFT mark and Command-P are built and tested (Requirements 1.58, Styling Guidelines 0.43; page https://claude.ai/artifact/7ztkuyAMxhGRzNDwwdcaJX). Golden screens to redraw; don't redraw them unless the owner asks:

- [ ] **06 and 06b**: row menus with Print right after Share.
- [ ] **27c, 29 and 31b**: More menus with Print first, in its own section.
- [x] 24b: no redraw; Print Draft was removed (drafts never print, Requirements 1.63). Its More menu keeps Delete Draft only.
- [x] 25b, the Finalized sheet: no redraw; the sheet was removed the same day (Round 15).
- [ ] **34b**: an earlier version's More menu now has Print and Duplicate.
- [x] A printed DRAFT page: not needed; the DRAFT mark was removed with Print Draft.
- [ ] The print panel is an iOS system screen: never drawn.
- [x] **Owner, optional:** the earlier-version note now names printing: "It can be shared, printed or duplicated, but not changed." (owner, December 16; Round 18).
- [ ] **Check on a real iPad and an AirPrint printer**: the popover points at the top bar's trailing buttons, also when Print was chosen from a row's menu, as the share sheet does today; and a Letter page prints full scale (SEND-07).

## Round 15 · Finalize flow (December 16)

The Finalized sheet is removed and the card has no button, with tests (Requirements 1.59, Technical Design 1.56, Styling Guidelines 0.44; page https://claude.ai/artifact/7MB1CNm4rhyNdiDv417RSr). Golden screens for the owner to redraw; don't redraw them unless asked:

- [ ] **25b: retire** the picture in Light mode and Dark mode (Finalized sheet), and its board `S15bFinalizedSheet` on the canvas.
- [ ] **25c: redraw** in both modes, and its board `S15cShareCard`: the card without its Share button, the main button filled and Share outlined below.
- [ ] **Estimate, quote and invoice versions of the card screen**; check 27, 27d and 28 and their dark versions for anything that still shows the old card.
- [ ] **iPad and iPhone Duo**: the card at the top of the document's pane; remove any centered Finalized card. No picture in those folders is named for it today.
- [ ] **Listen with VoiceOver on a device**: focus starts on the card after finalizing. A UI test cannot check this.
- [ ] **The outlined Share's VoiceOver label.** A11Y-02 says it reads Share Invoice INV-0042; the app's button reads only Share. Found while removing the card's button, not part of this change.

## Round 16 · Back to top bubble (December 16)

The bar's Top button is replaced by the Top bubble, with unit and UI tests (Requirements 1.61, Technical Design 1.57, Styling Guidelines 0.45; page https://claude.ai/artifact/Pg9QyoLHd8mgq96ZA5ybMz). Golden screens for the owner to redraw; don't redraw them unless asked:

- [ ] **05b (scrolled list)**, light and dark: remove Top from the bar. Boards `S05bListScrolled` and `DarkS05bListScrolled`.
- [ ] **New: the scrolled list with the Top bubble** above Search and New, light and dark.
- [ ] **iPad and iPhone Duo list screens** (46 and any scrolled list): the bubble at the bottom of the list column, nothing in the bar.
- [ ] **Check by hand on a device:** VoiceOver (the bubble whenever the header is folded, read as Scroll to top, after the rows), Voice Control ("Top"), Reduce Motion (no fade), and that the glass reads clearly over a busy row. The VoiceOver rule is covered by unit tests only.
- [ ] **iPad and iPhone Duo:** the bubble sits above the list column's bottom bar and never in the document column. Built from the safe area, but untried beyond the iPhone 17 simulator.

## Round 17 · Draft rows (December 16)

Draft rows have no share icon, its room kept, and Finalize from a draft row goes to Preview with no wait (Requirements 1.64, Technical Design 1.59, Styling Guidelines 0.48; page https://claude.ai/artifact/4p7Z7wdfWi1UxZ3hWo2mqU). Golden screens for the owner to redraw; don't redraw them unless asked:

- [ ] **Every list screen with a draft row**: remove the draft's share icon and keep its space: 05, 05b, 05c, 05d, 05f, 06, 07, 09 and their dark versions (check 43), the iPad 46 and the iPhone Duo list screens, and the matching canvas boards (HANDOFF's board mapping). 10 and 10b show the list under the New sheet; check them too.
- [x] Owner: the editor glimpse. On iPhone, Finalize from a draft row shows the editor for about 0.1 s inside the slide before Preview covers it. The owner accepted it on December 16; no more work.
- [ ] **Check on iPad and iPhone Duo**: Preview appears in the document column with the editor beneath it. Untried beyond the iPhone 17 simulator.

## Round 18 · New version messages (December 16)

The Replace with New Version confirmation is trimmed and the earlier-version note names printing, with tests (Requirements 1.68, Styling Guidelines 0.50; page https://claude.ai/artifact/TmvTnVnUDfWDbR7eYYFfh8). Golden screens for the owner to redraw; don't redraw them unless asked.

- [ ] **31d: redraw** in both modes: the message reads "INV-0041 stays Paid until you finalize v2. v2 then starts as Unpaid. Any copy you've already shared stays as it was." (reworded December 18, Round 21).
- [ ] **34b: redraw** in both modes: the note reads "This is an earlier version. It can be shared, printed or duplicated, but not changed."

## Round 33 · Bubbles, Don't Ask Again and three fixes (December 19)

Built and documented (Requirements 1.85, Styling Guidelines 0.66, Technical Design 1.76): Finalize and Don't Ask Again (SEND-10, SET-03; https://claude.ai/artifact/Mxx12R6PNyixoFRs353vc7); address and customer-name suggestions as bubbles (EDIT-03, EDIT-05, PROF-02; https://claude.ai/artifact/1KhrV9Hq4KsjyRkvB7nuGp); the editor's empty Address opens on numbers (EDIT-05); Done at the far left of the keyboard bar when only Done and Add Another Line are on it (LINE-14); the scheme builds the UI tests for testing, so Xcode's editor finds XCTest.

- [ ] **Owner: clock on customer-name bubbles?** Built without one (every customer suggestion is the user's own).
- [ ] **Owner: where three bubbles show instead of four.** The rule is built from the room available. Check on a device at the largest text sizes and on the smallest iPhone, and say whether the result is right.
- [ ] **Owner, in Xcode:** confirm No such module XCTest is gone after the scheme change (close and reopen the project if it stays).
- [ ] **Redraw 25d** with three buttons, and **draw 25j**: the finished document with the message Won't ask again. Change it in Settings › Documents. over the Finalized card. Every device, Light and Dark.
- [ ] **Redraw 12b** (customer-name bubbles), **13c** and **36d** (address bubbles), and **draw 13d**: Address with 803 Sor typed, own bubbles in pale blue with a clock above Apple's white ones, the typed part bold. Every device, Light and Dark.
- [ ] **Redraw the line sheet screens** that show the keyboard bar with Done and Add Another Line alone: Done at the far left.
- [ ] Run the full `Scripts/ci.sh`; only targeted tests were run in this round.
- [ ] Word copies of the three documents are not rebuilt.

## Round 32 · App-wide edge cases (December 18)

Built with tests (Requirements 1.84, Technical Design 1.75, Styling Guidelines 0.65; owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). Rounds A and B of the handover: document dates as calendar days, written in the Gregorian calendar (DATE-05, DATE-06); Paid On… (LIFE-11); text limits and clean-up at save (VAL-05); only a failed save offers Try Again, and Undo applies only while the document is as the change left it (ERR-01); a finished document with no PDF (LIFE-02); the small recovery screen (ERR-06); the date note at finalize (SEND-10); the notes on an invoice draft about its estimate's tax and newer version, and a draft in another currency (NEW-05, MONEY-03); the version banner's sentence (LIFE-05); the editor closing when its draft is gone (SYNC-06); tax on with no rate (TAX-02); rates with the decimals typed (EDIT-07); number entry (LINE-10); search (LIST-08); the model rule from the first tester build (ENG-07). Round D is written into the Requirements and the Technical Design.

### Round C results

Each was tested or measured first; only what failed was changed.

| # | Result | What was done |
| --- | --- | --- |
| D5 | Passed by the second way: the finalize question plans again when it is asked, so a document finalized after midnight gets the new day. The page on screen kept the old date until something redrew it. | The Preview's redraw key now includes the day (DATE-01). No automated test moves the clock inside one run. |
| E3 | Passed. Emoji, Chinese, Arabic and Hebrew print as characters: iOS supplies another font per run, so no font was added. | `RoundCTests.glyphs`; picture `classic-other-scripts`, looked at. |
| E4 | Passed. A 204-character run with no space breaks inside the word in a description and in notes, on all three templates, inside the margins, with nothing lost. | `RoundCTests.unbrokenRuns`. |
| E8 | Passed. At 5,000 documents customer suggestions took 8 to 10 ms on the test Mac, off the main thread. | `ScaleTests.suggestions`. No wait was added. |
| C7 | Not measured: automation cannot judge smooth scrolling. | The miniature cache was given a 48 MB cost limit, so its memory is bounded. Scrolling is a hand check (Device checks, below). |
| C8 | Failed, then fixed. Two words ("rosa stair") took 178 ms at 5,000 documents, because the store narrowed by one word and loaded every row holding it. | The fetch now narrows by up to three words. Narrowed searches take 7 to 27 ms on the test Mac. A word every document holds takes about 190 ms, which is what loading the whole list takes (about 220 ms). C6 (search by total) was kept. `ScaleTests.search`. |
| P2 | Passed. PAID and VOID are on both pages of a two-page document, on Letter and on A4, inside the page; the stamp is placed from each page's own size. | `RoundCTests.stampOnTwoPages`. |
| P3 | Passed on the page: MX$999,999,999.99 is on one line in the line's amount and in the total band, on all three templates. A list row at that amount was not checked by automation. | `RoundCTests.largestAmount`; pictures `classic-largest-pesos` and `compact-largest-pesos`, looked at. |
| P4 | Device check; not done. | Listed below. |
| S1 | Passed. Back from Sales Tax with the cursor still in the rate keeps the typed rate (7.25%). | UI test `testBackFromSalesTaxKeepsTheTypedRate`. |

- [ ] **P3 on a list row.** A row and the Owed to you header at MX$999,999,999.99: nothing cut off. Check by hand or add a fixture.

### Device checks

- [ ] **P4.** An A4 document printed on Letter, and a Letter document on A4, on a real printer: nothing is cut off.
- [ ] **A1.** The Undo message with VoiceOver on, and with Switch Control on, on a device: it stays 15 seconds and does not leave while it has focus. Voice Control cannot be detected by an app, so it keeps 5 seconds (A11Y-02, a known limit).
- [ ] **R1.** The recovery screen on a device with a deliberately damaged store: Couldn't Open Your Documents, Try Again, Share Diagnostics in the More menu, and nothing deleted or replaced (ERR-06).
- [ ] **D1.** Change the device's time zone with documents on screen: no issue, due, valid-until, paid, accepted or declined date moves, and Overdue follows the local day (DATE-05).
- [ ] **C7.** 200 drafts in the list, then a change of template: scrolling stays smooth and memory stays bounded. Automation could not measure this. The miniature cache was given a 48 MB cost limit; it needs a check by hand.
- [ ] **LIST-12.** Search at 5,000 documents on an iPhone 13-class device. The figures in the Requirements are from the test Mac.

### Golden screens that would change

**Owner: the canvas, in a separate design session, not Claude Code.** No golden screen or board was changed. Until they are drawn the requirements win.

- [ ] The finalize question with the date note: "This iPhone's date is Dec 1, 2025, which is before INV-0042 (Dec 18, 2026)." (SEND-10).
- [ ] The invoice draft with the line about its estimate's tax and its button, and the newer-version line above the page (NEW-05). The handover called the first a banner; it is built as a line under the totals, like a version draft's tax line (screen 14d).
- [ ] The version banner with its extra sentence, "Prints your business details as they are now." (LIFE-05, screen 31d's editor).
- [ ] The finished document with no PDF: the message in place of the page, Share, Print and Save to Files disabled (LIFE-02).
- [ ] The recovery screen with its button (ERR-06, screen 03b).
- [ ] Sales Tax with the no-rate footer, "Tax is added to documents once a rate is entered." (TAX-02, screen 38).
- [ ] The paid invoice's menus with Paid On… after Mark Unpaid (screens 31b and 06b), and a new board for the Paid On sheet (LIFE-11).
- [ ] The editor page with "This draft is in MXN." under the total (MONEY-03). Not in the handover's list; added because the page changes.

### Known gaps

- [ ] **A price with too many decimals** shows "Prices can't be negative. Discounts aren't supported yet.", because both cases are `invalidPrice` (Technical Design 4.5).
- [ ] **The Settings row for Sales Tax** still reads 0% when tax is on with no rate. The handover did not name the row, so it was left.
- [ ] **The recovery screen has no line under its title.** ERR-06 words one ("Your documents are still on this iPhone. Nothing has been deleted."); the small screen as built shows the title, Try Again and the More menu only.
- [ ] **The editor closing after a finalize elsewhere** ("EST-0019 was finalized.") has no automated test. The deleted path has a UI test (`testEditorClosesWhenItsDraftIsDeleted`).
- [ ] **No UI automation** for: That Undo is no longer available. on screen (L1; the store's refusal is tested), the background task around the save (R5), the shared-PDF folder removed at launch (P1), the log line for a store that did not open (R3), the out-of-space message (R4), and the Undo message's time with assistive technology (A1). Reset Test Data has no UI test either (Round 31).
- [ ] **No test** for "This draft is in MXN." (M5) or for the version banner's sentence on screen (the store's comparison is tested).
- [ ] **No UI test** for the newer-version line on screen (C2; the store's lookup is tested) or for the date note in the finalize question on screen (D2; `FinalizePromptTests` and the store's lookup are tested).
- [ ] **Legacy date columns.** issueDate, dueDate, validUntil, paidAt, acceptedAt and declinedAt stay in SchemaV1 only so a store from an earlier test build converts once when it opens (`LegacyDates.convert`). Remove them, and `LegacyDates`, before the production CloudKit schema is deployed (Technical Design 15.4, 18.4).
- [ ] **Acceptance boxes.** The new acceptance lines in the Requirements are unticked, like every other line in that document; the tests that cover them are named in Technical Design 14.2.

### For the owner

In `Claude outputs/Out Loud Invoicing items waiting for the owner.md`, section 6.

- [ ] **Owner: Paid On….** The menu's name and its place after Mark Unpaid are the handover's (LIFE-11).
- [ ] **Owner: a new version prints today's business details,** with a sentence in the banner saying so. The alternative is to keep the original's details, as its tax is kept (LIFE-05).
- [ ] **Owner: the text limits.** The numbers are a starting point, not measured against real documents (VAL-05).
- [ ] **Owner: a Not saved yet mark on the editor page.** Not built: it is a visible change to the page. Only the out-of-space message is built (ERR-01, ERR-02).
- [ ] **Owner: file protection.** The store and the shared PDF copies take the system default. Confirm that is intended (Technical Design 5.1).
- [ ] **Owner: the microphone switched off in iOS Settings in the middle of a description** is not covered by Requirements section 12 (`Requirements/Requirements still undefined.md`, December 18 update). A refused microphone is covered (VOICE-24, VOICE-15).

### Passages that now disagree, for the owner

The handover did not name these, so they were left as they are.

- [ ] **Owner: VAL-01.** "Only two things block Preview and Finalize: a line whose amount is too large and a total that is too large." A negative price also blocks (`invalidPrice`), and LINE-10 and VAL-02 now give its message.
- [ ] **Owner: ERR-03.** It says a PDF that cannot be retrieved offers Try Again on its row. LIFE-02 now says a finished document with no PDF shows no retry question on its screen. ERR-03 is about the download, which is not built (M9); the two need one wording then.
- [ ] **Owner: DATA-03 and the decision log's Production CloudKit schema row.** They say the model is final by the first TestFlight build and later versions only add. ENG-07 allows a change with a stated reset of test data from that build. Both can hold only while a reset also resets the CloudKit data.
- [ ] **Owner: Technical Design 13.1.** The `AppError` and ErrorCenter sketch is older than the code, which uses `StoreError`, `FailureKind` and `AppModel.attempt`. The as-built paragraph was added under it; the sketch was left.
- [ ] **Owner: still open from Round 31:** SYNC-06 and Technical Design 6.4 on the skipped number and highestXNumberUsed; the Warn row's "This can't be undone."; VOICE-92 as the ID of a tool that is not a voice feature. This handover names none of them, so they stand as listed there.

### Later

- [ ] **Help.** One line for the support page: documents in Recently Deleted are removed 30 days after they were deleted, counted by the device's date (LIFE-08, SET-04).
- [ ] **M9, profile merge.** Take the later value field by field (Technical Design 5.6).
- [ ] **M9, sync test plan.** The same invoice on two devices in different time zones shows the same due day (Technical Design 14.4).
- [ ] **M9, export.** A range by issue date uses the stored day; the CSV writes rates with the decimals typed (Technical Design 7.8).
- [ ] **M9, recovery.** The full recovery screen replaces the small one (ERR-06).
- [ ] **Next model change.** Consider storing each document's currency decimals with it (Technical Design 4.1).
- [ ] **Check the Lines and the CSV,** when they exist, write rates with `RateFormatter` (EDIT-07).

### Word copies


## Round 31 · Numbering (December 18)

Built with tests (Requirements 1.83, Technical Design 1.74, Styling Guidelines 0.64; owner, December 18; Numbering; https://claude.ai/artifact/KvUH6P1naUag2AzhsAPL8T): the soft floor, the numbering sheet with Cancel and Save, the prefix rules, retired numbers, the merge by later edit, Undo freeing a draft estimate's number, and Reset Test Data in tester builds (NUM-02 to NUM-07, TERM-04, SET-01, NEW-04, VOICE-92).

### Golden screens and canvas boards

**Owner: a separate design session, not Claude Code.** Per the handoff note, new boards are copied from the nearest golden board, never drawn fresh. Until then the requirements win over 39 and 39b.

- [ ] **39 Numbering**: two read-only rows with the full next number, light and dark.
- [ ] **39b**: now a number already used, in the sheet, with the message and Use 0044, light and dark.
- [ ] **New boards for the sheet**: at rest, the going-lower note, the skips note.
- [ ] 39c (Reissue) is unchanged.

### Device checks

- [ ] The sheet at the largest text size: a label sits above its field when they do not fit side by side.
- [ ] VoiceOver through a refusal and a save: the message is announced when it appears, and Next invoice is INV-0043 after Save.
- [ ] A hardware keyboard: Return saves when Save is enabled; Escape cancels.
- [ ] iPad and iPhone Duo presentation of the sheet.
- [ ] The Settings rows with the longest number, `ABCDEF-9999999`: they truncate in the middle so both ends show.

### Cases checked only by hand, or not yet checked

The other rows of the handover's case list are covered by the Domain, Persistence, UI and Services tests.

- [ ] Swipe down on the sheet with changes keeps it open (`interactiveDismissDisabled`).
- [ ] The store fails with the sheet open (ERR-01): the sheet stays with the typed values, with Try Again and Cancel.
- [ ] The app sent to the background and back: the sheet and its edits are still there.
- [ ] Search for 43, and for a digit prefix, with a year prefix such as 2026.
- [ ] Speed with thousands of documents: the sheet reads its facts once; finalize makes one lookup by type, prefix and number.
- [ ] Numbering changed while a draft is in Preview: covered by the existing `numberChanged` path, not tried again by hand.

### Reset Test Data (VOICE-92)

- [ ] **Hand check in a Full test build.** The tester variant compiles (`VARIANT_CONDITIONS=TESTER_TOOLS`), but the row in Settings › About has no UI test, because UI tests run the Core test variant. Check the question's count and device name, Erase Documents, Cancel, and that the first invoice afterwards is INV-0001. The store operation has its own test.
- [ ] **The Describe the job words file (VOICE-72).** It does not exist in code yet, so Reset Test Data does not clear it. Add that when the file is built in the voice rounds.
- [ ] **M9:** offer the row only while storage is Only on This Device. Storage is always that until M9, so the row is always shown in tester builds for now.

### Later

- [ ] **CSV.** Open an export holding a year-style number such as `12-0001` in Numbers and Excel and confirm it stays text.
- [ ] **Help.** One line for the support page: after reinstalling with Only on This Device, numbering starts again at 0001, and Next Number can be set in Settings.
- [ ] **M9, first fetch.** On a new install with iCloud on, the first finalize waits until the first fetch has finished, so a device does not start again at 0001 before its documents arrive (Technical Design section 16).
- [ ] **M9, sync test plan.** The two-device numbering cases: the same prefix and number finalized offline on both; Next Number lowered on one device against an older, higher value; different prefixes set offline; a device going lower into numbers it has not received; the same number under two prefixes; a number retired on one device; signing out or changing account (Technical Design 14.4).
- [ ] **M9, CloudKit.** The retired-numbers storage and the two Next Number edit times have not been tested against CloudKit (Technical Design 18.4).
- [x] **App-wide round.** `DigitInput` reads digits of any script; today only Next Number uses it. Done in Round 32: quantity, price, tax rate and custom days read them too (LINE-10; DecimalInputTests, "Digits in other scripts read as their values in every number field").

### Passages that now disagree, for the owner

The handover did not name these, so they were left as they are.

- [ ] **Owner: SYNC-06 and Technical Design 6.4.** "the later one is discarded and its number is skipped (NUM-06)", its acceptance line "the next document takes the number after the skipped one", and 6.4's "the other number is skipped (highestXNumberUsed already covers it)". The highest-number fields are gone; under the soft floor no document carries the discarded number, so it is free unless it is remembered some other way.
- [ ] **Owner: Undo or ask first, the Warn row** (Requirements 9.2, Styling Guidelines 8.1). The handover puts Discard Changes? and Reset Test Data under Warn, whose description says the confirmation has the words This can't be undone. Neither confirmation, as built from the handover's wording, has those words.
- [ ] **Owner: VOICE-92.** Reset Test Data took the next free ID in the test-builds group, which is a VOICE number although it is not a voice feature.

### Word copies


## Round 30 · Fluid editing, Documents title and search (December 18, second part)

Built with tests (Requirements 1.82, Technical Design 1.73, Styling Guidelines 0.63; canvas https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL): Done on the keyboard bar (LINE-14), the large Documents title and scrolled subtitle (LIST-06, LIST-07), the new-line fade and unfinished lines straight to ochre (EDIT-10, VAL-04), the hard scroll edge under Search and New (LIST-08, VIS-04), Add Your Business Details (SEND-10).

- [ ] **Owner: five rows on Documents.** With the large title back, a standard iPhone shows four whole rows and most of the fifth at rest on the `documents` fixture (the fifth's status line is under the bottom bar). Styling Guidelines 2.5 asks for five. Type was not shrunk; the owner decides whether this is close enough or what gives.
- [ ] **Owner: search.** Option E (the hairline capsule) was turned down in the build and fallback G shipped. If the look of G on a device is not enough, the choice is the owner's again.
- [ ] **Owner: Done with Hours focused.** On a standard iPhone Done starts behind the fade after +¼ +½ +1 and is reached by scrolling the helpers. It follows the handover (Done scrolls, Add Another Line never does); look at it on a device.
- [ ] **Device check:** the fade starts within 0.3 s of the sheet starting to close. A UI test cannot time it: a query waits for the app to rest, which is after the 1 s fade. `NewLineTintTests` holds the numbers; the UI test checks the line is plain within 2.5 s and that an unfinished line is never marked.
- [ ] **Device check:** the hard scroll edge's band matches the bar in Light and Dark mode, and on iPad and iPhone Duo.
- [ ] **UI test:** the filter's name in the scrolled subtitle is checked in landscape, because the fixture's four invoices do not scroll upright. A longer fixture would check it upright.
- [ ] **Golden screens to redraw (the owner's design session):** line sheet with a complete line showing Done beside Add Another Line, Labor Hours and a Flat line; Documents at rest, Light and Dark, with the large title and the search field on its band; Documents scrolled on All and on Invoices; the open title menu; the Quote side (01b, 01c); the editor page with an unfinished line just after the sheet closes; 25g with Add Your Business Details.

## Round 29 · Quick amounts and Company's address keyboard (December 18)

Built, with a Domain test (Requirements 1.81, Technical Design 1.72, Styling Guidelines 0.62): +½ and +1 for Each, Ft and Sq Ft (LINE-03); an empty Company Address opens on the numbers keyboard (PROF-02).

- [x] **UI test:** a Materials line and an Other line by Each show +½ and +1 and no +¼, read as Add a half and Add one, and a Flat line none (`testQuickAmountsOnMaterialsAndOther`).
- [x] **Owner: Job Details' address.** It keeps the letter keyboard with recent addresses (EDIT-05, option C); the owner confirmed on December 18 that only Company's opens on numbers.
- [ ] **Golden screens:** a line sheet with Each showing +½ and +1; 36c with the numbers keyboard on an empty Address.

## Round 28 · UI modernization (December 18)

Documents first, then the code for the screens that are built (Requirements 1.80, Technical Design 1.71, Styling Guidelines 0.61; handover `Claude outputs/Out Loud Invoicing UI modernization handover.md`; pictures https://claude.ai/artifact/TPKvK52v9dA3pDUNicGsdn). Decisions D1 to D10 are in HANDOFF.md section 3 and the Requirements decision log. No golden screen or canvas board was changed. What is done and what is left:

### Code

- [x] `EditorView`: Describe the Job and Preview as glass buttons in a `safeAreaBar`, with no background or divider; Preview full width and 52 pt, the word alone (D3, D6). Toolbar items were built first and turned down as too small. `preview-button` and the `#if VOICE` flag are kept.
- [x] `PreviewView`: Finalize as a full-width, 52 pt glass button in a `safeAreaBar`, with no background or divider (D3). The confirmation dialog is still anchored to the button.
- [ ] Describe the Job sheets: pinned actions as a bar with `.glass` and `.glassProminent`; the system's cancel button (D8). Waits for the sheets, which are not built yet (M7a); `barLabelledAction()` and `barMainAction()` are ready for them.
- [ ] Keyboard bars: try the helpers as a system keyboard toolbar group with Ink labels; keep today's capsules if it reads worse (D9). Not tried: in the line sheet iOS leaves a `.keyboard` toolbar off when focus is set while the sheet is rising (Technical Design 9.5), so the capsules stay there; the email domain bars are the place to try it, on a device.
- [x] Documents: try `.glassProminent` for New. In use; it reads well in the simulator in light mode.
- [x] `Scripts/lint.sh`: add a check for `.background(` or `Divider()` inside a view named for a bar, if a reliable pattern exists. None does: no view is named for a bar, and a search around `.safeAreaInset(edge: .bottom)` also catches the line sheet's own background. No check added.
- [ ] **Owner: two pinned buttons the handover did not name.** The sample document's Start button (`SampleDocumentView`) and the template preview's Use button with its note (`TemplateViews`) are still content pinned with `.safeAreaInset` and a custom background. Say whether they become glass buttons in a `safeAreaBar` like Preview and Finalize.
- [ ] Update UI tests and any snapshot that shows a bottom bar.

### Device checks (light and dark, Reduce Transparency, Increase Contrast, Liquid Glass set to Tinted)

- [ ] The action-blue label on glass is readable with a white page under the bar and with the dark background under it.
- [ ] How iOS draws the top-bar icons with no tint set, and how it draws the sheet's cancel button.
- [ ] iPad and iPhone Duo: the pinned bar with Describe the Job and Preview, and Finalize, in every pose.
- [ ] Describe the Job beside Preview in a voice build: the two buttons' widths, and at the largest text sizes.

### Golden screens to redraw from a real build (bars only)

**Owner: a separate design session the owner will start, not Claude Code.** Leave these unticked until then.

- [ ] 05 and its lettered screens, 07 to 09: Search, New and the Top bubble.
- [ ] 12 to 14 and their lettered screens: the editor's glass bottom buttons, with no strip or divider.
- [ ] 19 to 23 and their lettered screens: the Describe the Job sheet's bar and cancel button.
- [ ] 24 and its lettered screens: Finalize.
- [ ] 15 to 18, 13b, 36c: the keyboard, from a device screenshot.
- [ ] iPad and iPhone Duo screens that show any of these bars.

### Passages that now disagree, for the owner

The handover did not name these, so they were left as they are. Each conflicts with a decision above.

- [ ] **Owner: `CLAUDE.md` UI rules.** The summary still says "No card inside a card"; the guide now says don't nest containers by default (D10). The handover's `CLAUDE.md` list did not include it.
- [ ] **Owner: Styling Guidelines 2.5, Actions row.** "Other actions are outlined or text buttons, toolbar symbols or menu items" does not mention glass buttons in bars (Describe the Job, Type Instead, Talk More). The handover said no change to this row.
- [ ] **Owner: Technical Design 10.2.** It names `PrimaryActionButton` and `SecondaryActionButton`; the code and the new 10.3 use `PrimaryButtonStyle` and `OutlinedButtonStyle`.

### Word copies


## Round 27 · Top of Documents and keyboard bars (December 18)

Built, with tests (Requirements 1.78 and 1.79, Technical Design 1.70, Styling Guidelines 0.60; canvases https://claude.ai/artifact/13V1onnGBEYq9js7YzRE8v and https://claude.ai/artifact/4KWA2K1rUqjHR3A3T3sdqS): no large title on Documents, the bar's title names the filter and is its menu, the owed total leads (LIST-06, LIST-07); every keyboard-bar helper is a neutral capsule and Add Another Line the only filled button (LINE-02, LINE-03, EDIT-16). The PDF and page snapshots don't change. Golden screens for the owner to redraw, every device and mode; don't redraw them unless asked. Until then the Requirements win.

- [ ] **05, 05b, 05c, 05d, 05e, 05f, 05h, 43, 46 and 46b:** no large Documents title; the bar's small title with its chevron (All Documents, or the filter shown; Unpaid Invoices on 05e) and the gear; the owed total as the largest text. Screens that show the list behind a sheet go in the same pass.
- [ ] **New 05i:** the title menu open, with All Documents, Estimates, Invoices and Drafts and a checkmark on the current one.
- [ ] **15, 15b, 16 to 16c, 17, 17b, 18 and 46:** the line sheet's keyboard bar with neutral helper capsules (+¼ +½ +1, Next) and Add Another Line the only filled button.
- [ ] **13b and 36c:** the email domain helpers as neutral capsules, the fourth cut off under the fade.
- [ ] **VoiceOver, on a device:** the system title menu reads the filter's name as a button; the handover's "Filter, Invoices, button" wording and the one-sentence owed header ("Owed to you, 1,460 dollars, 2 unpaid invoices, 1 overdue") aren't forced, because the title is iOS's own and the total and count are separate buttons. Say if either should change.
- [x] **Owner: glass buttons on the keyboard bars.** The handover offered iOS's `.glass` for the helpers and `.glassProminent` for Add Another Line before the custom capsule; not tried. Set aside for a wider UI discussion (owner, December 18). Answered by D9 of the UI modernization: the color and order rules stay, and trying the system's keyboard toolbar for the helpers is a step in Round 28.

## Round 26 · Keyboards and the line sheet (December 18)

Built, with tests (Requirements 1.77, Technical Design 1.69, Styling Guidelines 0.58; canvas https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j): email domain buttons (new EDIT-16), recent addresses before typing (EDIT-05), Company's stacked contact fields and the shared address card (PROF-02), and the line sheet's checkmark and Taxable recorded as they are (LINE-02; no code: the checkmark and Add Another Line already share the 20 pt trailing margin). Golden screens for the owner to redraw, every device and mode; don't redraw them unless asked. Until then the Requirements win.

- [ ] **New 13b:** Customer Email with the domain bar over the keyboard.
- [ ] **New 13c:** the empty Address with its recent addresses as pale blue bubbles with a clock and no heading (803 Sorrel Ct, Brindle Falls · Rosa Kettering, last job), on the numbers keyboard. It shares the bubble with 36d (Round 33).
- [ ] **36:** Company with the contact labels above their values.
- [ ] **New 36c:** Company's Email with the domain bar.
- [ ] **New 36d:** Company's Address with Apple's suggestions as white bubbles with a hairline and no heading (Round 33).
- [ ] **Owner: domains outside the US** (Requirements 27.2), decided with each region's release.
- [x] **On an iPhone:** at the default text size only three domains fit across an iPhone 17's keyboard bar, so @outlook.com is reached by scrolling the bar sideways, as EDIT-16 allows. Settled December 18: the row scrolls under a fade (Round 27).

## Round 25 · Round of six (December 18)

Built, with tests (Requirements 1.76, Technical Design 1.68, Styling Guidelines 0.57; canvas https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv): Duplicate for the same customer or a new one (NEW-07), About's order (SET-04), the Top bubble leaving 1.5 seconds after the list rests (LIST-13), the Sales Tax example with its lines (TAX-07), Valid For's order (SET-03), and Recently Deleted's sheet and swipes (LIFE-08). Golden screens for the owner to redraw, every device and mode; don't redraw them unless asked. Until then the Requirements win.

- [ ] **06, 27c, 29, 31b and 32:** the Duplicate menus with For Rosa Kettering and For a New Customer. **New 06c** (the open submenu) and **14g** (the copy for a new customer: no customer, the job and lines kept, the cursor in the name).
- [ ] **35:** the About group as Privacy, Acknowledgements, Help and Support, Share Diagnostics, Version, and without View Sample Estimate, which 1.52 removed.
- [ ] **35e:** Estimates Valid For with No end date first and Custom last, and its Quote copy if one exists. 35d is unchanged.
- [ ] **38:** the Sales Tax example with its two lines, the header Example with your settings and the footer.
- [ ] **42:** the new intro and footer; **new 42b** (swipe right, Restore) and **42c** (the sheet).
- [ ] **Owner: tune the Top bubble's wait on a real iPhone** between 1 and 2 seconds (`TopBubble.idleSeconds`, 1.5 now). If it lands elsewhere, write the value into LIST-13.
- [x] **Owner: the tax row's wording in the example.** Decided December 18: keep the parentheses, Sales tax (6.625%) on $500.00, as on the document (PDF-03).

## Round 24 · Running total in the line sheet (December 18)

Built, with UI tests (Requirements 1.75, Technical Design 1.67, Styling Guidelines 0.56; canvas https://claude.ai/artifact/P4oxEMcSGNB77e7z9jNM88, option C): the document total under the line amount in the line sheet, live as the user types, hidden while the open line is the only line. No Domain, Persistence or Services change; the PDF and page snapshots are untouched.

- [ ] **Golden screens to redraw** (owner; don't redraw unless asked): 15, 15b, 16 to 16c, 17, 17b, 18 and the iPad line panel on 46, in all four folders, with Estimate total under the line amount. Added to the Round 20 entry for these screens rather than listed twice.
- [x] **Owner: Add Another Line on a one-line document.** The new empty row counts as a line, so the total appears the moment the row opens. Decided December 18: show it at once.
- [ ] **Model test:** `showsDocumentTotalInSheet` lives in `EditorModel`, in the app target, which has no unit-test target (only UI tests). It is covered by the UI tests; a Swift Testing test needs a unit-test target for the app first.

## Round 23 · No business name (December 18)

Built, with tests (Requirements 1.74, Technical Design 1.66, Styling Guidelines 0.55; page https://claude.ai/artifact/SGn6WxC6um9psMwwLoT4Qy, 1 B and 2 B): Finalize asks about the business only when no name, logo, address, phone or email identifies the sender, with the new titles and Add Business Details; the editor placeholder follows the same rule (`SenderIdentity`, tested in OutLoudDomain); the Company screen's name field is Business Name with the hint Or your own name. The fixture takes `-profile noContact`, `phoneOnly` or `websiteOnly` for the UI tests.

- [ ] **Setup step 2, Your business (PROF-06):** not in the codebase yet. When it is built, its name field is Business Name with the hint Or your own name, as on Company.
- [ ] **Golden screens to redraw** (owner; don't redraw unless asked; until then the Requirements win): 25g (new title and Add Business Details; already listed December 15), 25h (without your business details or a customer, to be drawn), 01 and 01f (setup step 2) and 36 (Company): Business Name with the hint. 12c is unchanged for an empty profile; a phone-only profile shows no placeholder. Their dark, iPad and iPhone Duo copies too.

## Round 22 · Unfinished line outline and fill (December 18)

Built, with tests (Requirements 1.73, Styling Guidelines 0.54; page https://claude.ai/artifact/FohMTJC9wusVzsCb13G4iH, option C): an unfinished line on the editor page has a 1.5 pt ochre outline and the pale ochre fill. The choice is `LineRowLook` in OutLoudDomain, tested there (`LineRowLookTests`); a UI test cannot read colors, so the look itself is checked by screenshot. Dark mode: the page forces light colors, so ochre and red keep their light values on the white page; no new palette entries. Services snapshots are unchanged (the PDF and Preview keep flat lines).

- [x] **Screenshots**, before and after, iPhone 17 and iPad Pro 11-inch, light and dark, the José Ortega draft with Grout sealing unfinished: `Claude outputs/Unfinished line screenshots/`.
- [ ] **Check this number**: Describe the Job isn't in the codebase yet (VOICE-25). When the mark is built in the editor, pass it as `noted` to `LineRowLook` so it gets the same outline and fill.
- [ ] **M11, colour blindness:** check the editor with a colour-blind tester or iOS Color Filters (Accessibility › Display & Text Size › Color Filters). Ochre and red are almost the same lightness, so an unfinished and a too-large line may look alike apart from their words.
- [ ] **Golden screens to redraw** (owner; don't redraw unless asked; until then the Requirements win): 18 (already waiting for the ochre note), 21 (lines from Describe the Job), 44 (editor in dark mode), the 46 iPad editor, and any other editor screen with a line missing a value. Screens 12 to 14f only if they show an unfinished line once redrawn with rounded rows.

## Round 21 · Replace with New Version wording (December 18)

Built, with tests (Requirements 1.72, Styling Guidelines 0.53; page https://claude.ai/artifact/M2cDRHy713ZerYMna7e1Re): four messages that state facts, one per state and never naming the customer; `NewVersionQuestion` without a customer name; a lint check that no message says need to, needs to, make sure, remember to or don't forget. Golden screens for the owner to redraw; don't redraw them unless asked. Until then the Requirements win over the pictures on this message.

- [ ] **31d: redraw** in every device and mode that has it: the confirmation over the paid INV-0041 reads "INV-0041 stays Paid until you finalize v2. v2 then starts as Unpaid. Any copy you've already shared stays as it was."
- [ ] **Any other board that draws the Replace with New Version question**: find it on the canvas by the old wording ("needs to be sent", "You'll edit a copy") and redraw it with the message for its state.

## Round 20 · Editor fixes 2 (December 17)

All five approved changes are built, with tests (Requirements 1.71, Technical Design 1.64, Styling Guidelines 0.52; canvas https://claude.ai/artifact/1mGJEEv6Vn94xnFDZZrR1c). Golden screens for the owner to redraw, every device and mode; don't redraw them unless asked. Until then the requirements and Styling Guidelines win over these pictures.

- [ ] **12, 12b, 12c, 13, 14 and 14b to 14f**: the full-width company header, the top-bar checkmark while a page field has the cursor (no Done bar), rounded line rows.
- [ ] **15, 15b, 16 to 16c, 17, 17b and 18**: the line sheet's status line, checkmark, smart Next, Add Another Line (filled once the line is complete) and content-height sheet; no Hide Keyboard; and, from December 18 (Round 24), Estimate total under the line amount, also on the iPad line panel on 46, in all four folders.
- [ ] **21 and 24**: rounded line rows.
- [ ] **44, 46 and 46b**: the same on dark mode and iPad.
- [ ] **Owner: try rate-first and hours-first on a real iPhone**, with gloves if possible.
- [x] **Owner: confirm the checkmark's second step** (keyboard down closes the sheet). Decided December 17: one tap closes the line, keyboard and all.
- [ ] **Owner: confirm Add Another Line reads clearly**, or choose one name for both buttons (Add Line Item).
- [ ] **Owner: look at the rounded rows next to Preview** and decide whether the hairline (the page rule color, 1 pt) is the right weight.
- [ ] **Owner: decide whether Sales Tax in Settings loses its Done bar too.** The company profile has none. Numbering is settled (December 18, Round 31): its fields moved to the numbering sheet, which has no Done bar (NUM-07).
- [ ] **Check on a real iPad and iPhone Duo**: the line panel (the inspector) with the status line and checkmark; the content-height sheet does not apply there.
- [ ] **Listen with VoiceOver on a device**: the status line read with the header, On the estimate said once, the checkmarks read as Done.

## Round 19 · M8 questions (December 17)

All seven answers are built, with tests (Requirements 1.70, Technical Design 1.63, Styling Guidelines 0.51; page https://claude.ai/artifact/FSc1aSD9KbknEz7Hn9VPNA). Golden screens for the owner to redraw; don't redraw them unless asked. Until then the requirements win.

- [ ] **36 (Company)**: the letterhead at the top with its caption and Change Logo. **New 36b**: the full page opened from it.
- [ ] **36 or a new lettered screen**: the Social Security note under ID Numbers, with 000-00-0000.
- [ ] **35 (Settings)** and its folded iPhone Duo form: the business as the first row, Template in the group after it.
- [ ] **04, 24, 24b, 24c and 35c**: remove Pinch to zoom.
- [ ] **06, 06b, 27c, 29, 31b and 34b**: Duplicate as New Invoice or New Estimate, and Save to Files after Print.
- [ ] **14c (the editor's More menu)**: Preview, then Delete Draft in its own section.
- [ ] The Save to Files screen is an iOS system screen: never drawn.
- [ ] **Owner: confirm the wording under the Company page** for the cases the decision didn't word: the latest estimate or quote, and the sample.
- [ ] **Owner: confirm double-tap on iPad**: where the page already fits at actual size, it goes to twice actual size.
- [ ] **TestFlight:** watch whether people zoom. If they don't, bring back the one-time tip (option 4C).
- [ ] **Check on a real iPad and iPhone Duo**: the Company letterhead and full page, and the Save to Files screen. Seen on the iPad Air 11-inch simulator (December 17); iPhone Duo is untried.
- [ ] **Listen with VoiceOver on a device**: the letterhead button, and Zoom In and Zoom Out on a page.

---

## Done

Nothing yet.
