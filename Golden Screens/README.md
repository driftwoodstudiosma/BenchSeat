# Golden Screens

Reference pictures of every screen in Out Loud Invoicing. Match these when building.

| Folder | What it holds | How complete |
| --- | --- | --- |
| `iPhone/Light mode` | Every screen, numbered in the order a user meets them (00 to 42) | Complete (112 files). This is the reference set. |
| `iPhone/Dark mode` | The same screens in dark mode, with the same file names, plus hand-drawn 43, 44 and 45 | Complete, first pass. Made by swapping the light colors for the dark colors in the Styling Guidelines section 5. The document page stays white. Where a picture and the Styling Guidelines disagree on a dark color, the Styling Guidelines win. |
| `iPad/Light mode`, `iPad/Dark mode` | Only the screens whose layout differs on a wide screen, plus hand-drawn 46 and 46b | 18 screens per mode, first pass |
| `iPhone Duo/Light mode`, `iPhone Duo/Dark mode` | Key screens in three poses (see below) | 24 screens per mode, first pass |

**Capitalization.** Labels on the pictures still use the old sentence case (Mark paid, New estimate, Add line item) until they are redrawn. Capitalization moved to Apple's convention on December 14: title-style for what you tap or what names a screen, sentence-style for what you read. Until the redraw, Styling Guidelines section 3.3 wins over the picture for capitalization only.

**Screens 25c, 25e and 25f.** The tinted note boxes in the finalize question are for context only. The app uses the standard iOS confirmation dialog, which shows the notes as plain text; the wording and buttons on the pictures are what count (ADAPT-05, closed December 14).

**Screens 25d, 25g and 25h (to be redrawn, December 15).** A missing business name or customer is now one question in a sheet, with no message: 25d Finalize EST-0019 without a customer? with Finalize, Add Customer and Finalize and Don't Ask Again (three buttons since December 19); 25g Finalize EST-0019 without a business name? with Finalize and Add Business Name; new 25h Finalize EST-0019 without a business name or customer? with Finalize and Add Them First. No Cancel button; Finalize is filled. Until they are redrawn, the pictures of 25d and 25g show the old notes and Finalize and Don't Mention It Again, which is gone (SEND-10).

**Editor fixes of December 17 (to be redrawn, every device and mode; don't draw them unless the owner asks).** 12, 12b, 12c, 13, 14 and 14b to 14f (the full-width company header, the top-bar checkmark for page fields, rounded line rows); 15, 15b, 16 to 16c, 17, 17b and 18 (the line sheet's status line, checkmark, smart Next and Add Another Line, no Hide Keyboard, content-height sheet); 21 and 24 (rounded rows); 44, 46 and 46b (dark mode and iPad). Until then Requirements 1.71 and Styling Guidelines 0.52 win over these pictures.

**Editor decisions of December 16 (to be redrawn).** The editor screens show the old editor until they are redrawn: the full-height New Line Item sheet, Done and Add Line, the Job Details hint, Choose from Contacts as a suggestion row, a 15 pt customer name and red marks on unfinished lines. The list is in `Steps still to do` (December 16 round): 12, 12b, 12c, 13, 14, 14b to 14f, 44, 46; 15, 15b, 16, 16b, 16c, 17, 17b; 18, 21, 24, 24c and a new 25i. Until then the Requirements (1.54) and Styling Guidelines (0.41) win over these pictures.

**Decisions of December 15 (to be redrawn).** Until the pictures are redrawn they show the old behavior:
- **03 Documents - first launch** and **07 Documents - Drafts**: one miniature page on the card, not two (LIST-11).
- **31d**: becomes "31d New version draft - paid invoice", the INV-0041 v2 draft in the editor with the banner New version of INV-0041. INV-0041 stays Paid until you finalize this one. and Discard. The file keeps its old name, "31d Replace with new version - paid invoice", until it is redrawn and renamed in every device and mode. There is no Replace question any more (LIFE-05).
- **35 Settings - full scroll** (and its folded form): About has no View Sample Document row (SAMPLE-01).
- **New 07b Documents - draft deleted**: Documents with the message Draft deleted and Undo at the bottom. No screen showed the old Delete this draft? question, so this is a new picture (LIFE-07).

**Choose an Estimate, option F (December 15, to be drawn).** Every device and mode; 11c is unchanged. Until then the pictures show one list with every estimate.
- **11 Invoice from an estimate:** redraw with the main list (including EST-0012 Tom Alvarez, $640.00, fence repair, "Open · Invoice draft") and the closed Already Invoiced button.
- **11b Choose an estimate - already invoiced:** redraw with the Already Invoiced group open and the existing sheet over it.
- **New 11d Choose an estimate - already invoiced open:** the group open, with EST-0017 Rosa Kettering and EST-0013 Priya Nair ($1,980.00, gutter replacement, INV-0039).
- **New 11e Choose an estimate - nothing to invoice:** No estimates without invoices, New Estimate, New Blank Invoice, and the Already Invoiced button below the card.
- **New 11f Choose an estimate - no estimates:** No estimates yet, New Estimate and New Blank Invoice.
- Tom Alvarez and Priya Nair are invented sample names for these pictures; check them against real businesses before drawing. INV-0039 is Pat Lindqvist's in screen 01 and the test fixture, so 11d needs a different number (INV-0038 is free) unless 01 changes too.

**Screen 03b.** Since December 14 the recovery screen shows Try Again only; Share Diagnostics is in a ••• menu in the navigation bar (ERR-06). The picture still shows it as a second button until it is redrawn.

## iPhone Duo poses

| File name | Pose | Size drawn |
| --- | --- | --- |
| Same name as the iPhone screen (16 files) | Open, held wide | 890 by 626 points |
| Name ends ` - folded` (6 files) | Folded, outer display | 466 by 678 points |
| Name ends ` - open tall` (2 files) | Open, held tall | 626 by 890 points |

The sizes are estimates from the published pixel sizes at 3x. Do not build to them: layout follows size classes and safe areas only (Requirements ADAPT-05).

## Rules for iPad and iPhone Duo

Any screen without a wide-screen picture follows the iPhone picture plus these rules (Requirements ADAPT-01 to ADAPT-05):

- **Wide (iPad, open iPhone Duo):** the Documents list sits at the left and the open document, editor or Preview at the right. The line sheet is a side panel beside the page; on iPhone Duo the panel takes the list's place. Describe the job, the New sheet, the estimate picker, Settings and first-run setup are centered form sheets.
- **Folded iPhone Duo:** the iPhone layout, but shorter, with the status bar and icon toolbar buttons in a bar down the side. Buttons with text labels stay in horizontal bars.
- **Open iPhone Duo, held wide:** the list keeps its bar across the top; the document's toolbar is in the bar down the side. Held tall, bars stay across the top.
- **Half folded:** the two panes take equal halves and nothing sits in the fold. Not drawn.
- **Split View beside another app:** whichever layout fits the width. Not drawn.
- Confirmations and menus use the standard iOS presentation for the device; they are not drawn here.

**The system wins.** The side bar, the fold and the pane widths are placed by iOS when the app uses standard split views, toolbars, inspectors and sheets. Never draw them by hand to match a picture. If a picture here and the standard behavior of the current iOS disagree, follow iOS and redraw the picture.

## States with no picture

Not every state is drawn. These follow the nearest golden screen and the native control, with the wording in the Requirements:

- **Describe the job:** Pick up where you left off, the words card when no charges were found, Lines updated, the spoken-total note, the plus-tax note, language not supported, microphone not allowed, draft changed elsewhere, Having trouble, and the quick-change menu (Requirements VOICE-15, VOICE-40, VOICE-44, VOICE-57, VOICE-63, VOICE-64, VOICE-68, VOICE-78).
- **Elsewhere:** delete confirmations, the declined-estimate question, expired and declined estimates, the Downloading row, save, storage and logo errors, the sync-mode switch, custom days entry, export failure, the due-date calendar (same as screen 14b), and the Taxable switch in the line sheets.

Confirmations are drawn here as bottom action sheets. Build them with the standard confirmation dialog and accept however the current iOS presents it, on iPhone as well as iPad (Requirements ADAPT-05).

## Known rough spots in the first pass

- Decided December 14 in testing, pictures not yet redrawn: the first-launch card (**03**) reads **View sample invoice**, not View sample estimate, and opens the sample invoice; the empty Drafts card does the same. Only the empty Estimates card keeps View sample estimate (LIST-11, SAMPLE-01). Screen 04 still shows the sample estimate as opened from Estimates.

- Decided December 14 in testing, pictures not yet redrawn: a paid invoice's row reads **Paid** with no date (LIST-04). List screens that show Paid · Dec 1, Paid · Nov 24 or Paid · Today (05, 05b to 05f, 06, 06b, 09, 43, 46, 46b and their dark, iPad and iPhone Duo copies) are out of date on that one point; the invoice's own screen (31) keeps its date.

- Decided December 14 in testing, pictures not yet redrawn: **05b** (Documents, scrolled, total in the bar) is waiting to be redrawn with the **Top** button at the left of the bar, in iPhone light and dark and wherever a scrolled list appears in the iPad and iPhone Duo folders (canvas boards `S05bListScrolled` and `DarkS05bListScrolled`). Until then the requirement (LIST-13) wins over the picture. The same day the Settings gear moved out of the bar to sit beside Owed to you (SET-05), which the list screens also do not show yet.

- Decided December 13 after milestone M4, pictures not yet redrawn: on the page, the customer and job print as two labelled columns, Billed to (or Prepared for) and Job, as on **35c**. Screens that show the older single line under the name (24, 24c, 28 and the other finished-document screens, with their copies) are out of date in that block; build 35c's.
- Decided December 13 after milestone M3, pictures not yet redrawn: an open estimate's status reads **Open · Valid until Dec 31**. Screens that still show Open · Until Dec 31 (05, 05c, 05d, 06, 09, 11 and their dark, iPad and iPhone Duo copies) are out of date on that one line; build Valid until. Screen 09's Paid · Today is right.
- The iPhone Duo pictures were drawn from Apple's written guidance (Designing for iPhone Duo; Preparing your app for iPhone Duo), without Apple's diagrams or a device. The width of the side bar, the order of its buttons, where the screen title goes and the exact pane widths are a best reading. Redraw them from a real build.
- Wide-screen pictures were composed from the iPhone designs, so spacing is looser than a hand-drawn layout, and centered sheets still show iPhone back buttons (for example Settings shows a back arrow where a Done button belongs).
- Open and held tall, the two panes are tight: customer names in the list shorten early. The system may choose to show one pane at a time there; follow it.
- `05 Documents` on iPad and iPhone Duo shows the list with invoice INV-0042 open beside it.
- Redrawn December 13 after the review: 25b and 25c lost the Mark accepted and Mark declined buttons; 12b has the full-width Add line item button; untaxed PDFs no longer show a Subtotal row; the provisional number note sits on its own line under the date; materials quantities carry their unit (4 ea); the sample job's line names follow Styling Guidelines 9.1 outside Describe the job (those screens keep the speaker's words, VOICE-42); 38 has the TAX-06 sentence; 35 has Help and support, Share diagnostics and Acknowledgements, and its iPhone picture is now 780 × 3414.
- 19b and 20b changed December 13: the spoken description no longer starts "this is for Rosa Kettering". Describe the job does not fill the customer, address or notes (Requirements 12.13), so example descriptions on the screens name only the work, never the customer or the address.
- Dark keyboards fixed December 13: the first-pass color swap had left the keyboard tray and its gray keys light while turning the letter keys navy. 08, 08b, 15b, 22 and 22b in iPhone/Dark mode now draw the keyboard as iOS draws it in dark mode (Styling Guidelines section 4). The keyboard colors are approximations; check them against a real device in M11.
- New screens added December 13, iPhone light and dark: 01d, 01e and 01f (setup in two steps when there is no iCloud account), 02b (the iCloud question asked later, as a sheet over Documents), 03b (Couldn't open your documents, ERR-06), 05h (PDFs still downloading, ERR-03), 17b (line sheet with the Taxable switch), 21b (no charges found: the words pinned as a card), 21c (Pick up where you left off), 22b (microphone not allowed) and 24c (Preview with sales tax). Where the requirements give no wording, the wording on these screens is a first draft: the two card texts on 21b and 21c, the microphone line on 22b, and Paid · Downloading on 05h.
- Pictures are drawn with stand-in fonts: Inter for San Francisco, and a Helvetica look-alike on documents, which ship in Arimo (Requirements PDF-01).
