# Out Loud Invoicing Technical Design

_Out Loud Invoicing 2.0 · iPhone, iPad and iPhone Duo_

- **Document version:** 1.75 (draft)
- **Date:** December 18, 2026
- **Status:** Draft for review
- **Implements:** [Out Loud Invoicing Requirements v2](../Requirements/Out%20Loud%20Invoicing%20Requirements%20v2.md)
- **Source of truth:** This Markdown file. The .docx next to it is a review copy.
- **Change history:** 1.1: TD-07 iCloud choice and in-place switching; Coastal Deep tokens. 1.2: StatusLine, AmountText and ChambrayRule components; sample estimate; template and milestone updates. 1.3: LineUnit.choices(for:) and days; NewLineSheet and LineFields (TD-11); VoiceModel with live parser view, QuestionPicker and Undo (TD-12); thumbnail drawing (TD-09). 1.4: dark tokens match the golden screens; LineCategory.materials. Overdue fill #F7E8E2; no row Mark Paid button. Undo toast after Mark paid. Owed to you header collapse. Date buttons with popover picker. QuestionPicker and ClarifyingQuestion removed. Line sheet action is Delete. 1.5: calendar footer Reset label (section 9.5); endDatePickedByUser and date recompute at finalize (sections 4.6, 5.3, 5.8); What you said card capped at five lines with Show all (section 9.8); drafts display today's date and default-following dates from today (sections 4.6, 9.5); listening text capped at six lines with Show all (section 9.8); in-memory UndoSnapshot for voice Undo (sections 7.5, 9.8); Describe the job status rows (section 9.9); one revision draft per document and Previous versions (sections 5.8, 9.7); logo prints at 36 pt height for both shapes (section 7.6); centered header arrangement dropped (section 7.1); cropper fit, accessibility, transparent fill and PDF import (section 7.6); templates are Classic, Compact and Statement (section 7.1); TemplatePickerView and TemplatePreviewView (section 9.9); layout omits Subtotal and Tax rows when tax does not apply (section 7.1); currency set from region at first launch, no Automatic (section 5.3); paper size likewise, with a fixed Letter country list (section 11); PaymentTerms.days replaces net (section 4.6); void is terminal in conflicts (section 6.4); export saves a folder to Files, zip only for sharing; selection, naming, progress and cleanup rules (section 7.8); highestXNumberUsed and prefix validation (sections 4.8, 5.3, 6.4); superseded versions read-only, chain delete and restore (sections 5.8, 9.7); per-document currency fixed at creation, zero-decimal entry, ISO code on foreign-currency PDFs (sections 4.1, 5.3, 7.1); Owed to you grouped by currency (section 9.3); DocumentRow uses ViewThatFits to move the amount under the name when it does not fit (section 9.3). 1.6: rebrand to Out Loud Invoicing: packages OutLoudDomain, OutLoudPersistence, OutLoudServices; bundle ID com.<company>.outloud; display name Out Loud (sections 2, 3); finalize and share split: FinalizePrompt, FinalizedSheet, share card, navigation reset after finalize, remindMissingCustomer setting (section 9.6); finalized revisions always start Open or Unpaid (section 4.7); Expired is computed only for open estimates; finalizing an invoice marks its source estimate accepted in the same transaction; Undo for Mark Accepted and Declined (section 4.7); unit short labels, amount limit and amountTooLarge (sections 4.2, 4.5); line Undo, Add + another template and duplicateLine (section 9.5); AddressCompleter lists the user's earlier addresses first and degrades silently offline (section 7.7); Document.siteAddress renamed address; customer name suggestions with Choose from Contacts, Check the lines inclusion, Check all, amber Needs hints and Talk more segments (section 9.8); FileNamer drops the kind and keeps accented letters (section 7.8); tappable vn on replaced versions (section 9.7); document rows as separate cards with 6 pt gaps (section 9.3); revision renamed version in code and UI: version (Int), versions, newVersion, replace and replaced state; display INV-0042 v2 (sections 4.7, 4.8, 5.3, 5.8, 9.7); LineCategory.labor renamed .time (no shipped data, no migration) and parser outputs Time (sections 4.2, 4.9, 5.3, 7.5), phone formatting and the Check this email hint (section 9.5). 1.7: CompanyProfile replaces licenseNumber with idLabel1, idNumber1, idLabel2 and idNumber2 (SchemaV1 is unreleased, so no migration) and the layout prints filled ID numbers after the phone and email (sections 5.3, 7.1); convertToInvoice links only finalized estimates, and EstimatePickerView shows an existing invoice and asks first (sections 5.8, 9.4); drafts always take the tax rate from current settings, so turning tax off removes it from drafts (section 4.3); FinalizePrompt adds missingBusiness and DocumentPageView shows the Add your business name placeholder (section 9.5); ExportService records lastExportDate in UserDefaults, shown in Settings › iCloud when the mode is deviceOnly (sections 7.8, 9.9). 1.8: searchText also folds line descriptions and notes, and a new primarySearchText sorts primary matches first and drives the match hint (TD-06, sections 5.3, 5.7); Owed to you narrows the list (section 9.3); duplicate starts fresh dates and shows an Undo toast (section 5.8); new Document.taxFromOriginal keeps a version draft on its original's tax (sections 4.3, 5.3, 5.8); CompanyProfile.website (sections 5.3, 7.1); voice listening stops at 3 minutes and on interruptions, and VoiceOver announces new lines only (sections 7.5, 9.8); iPad presentation and keyboard commands (section 9.3); share preparation failure alert (section 9.6); performance tests for long documents (section 14.1). 1.9: DuplicateNumberDetector skips reissued and deleted documents, and new DocumentStore.reissue (sections 5.3, 5.8, 6.4); remindMissingCustomer confirmed as synced (section 9.6). Check the lines: lines with validator issues start unchecked with a red detail (section 9.8). 1.10: convertToInvoice finalizes and accepts a draft source in the same transaction, and new undoDraftConversion (section 5.8); picker action sheet and Undo toast (section 9.4). 1.11: IssuedDocumentView puts Mark Accepted and Mark Declined in the More menu for estimates; Start Invoice is the only button (section 9.7). 1.12: Estimate or Quote: DocumentTerm and the synced documentTerm setting, Document.issuedTerm, estimatePrefixIsDefault, and DocumentTerm-driven strings (sections 4.8, 5.3, 9); setup gains a first step (section 9.9). 1.13: NumberWords and the parser handle halves, quarters and minutes, with a heardMinutes note on StagedLine (section 7.5); QuantityFormatter drops trailing zeros (section 4.2); keypad-bar quick amounts in LineFields (section 9.5). 1.14: VoidStamper becomes StatusStamper, drawing VOID or PAID (section 7.4). 1.15: markUnpaid needs no confirmation, clears paidAt and keeps it for Undo; Undo messages announced; paid status settles by later save. 1.16: The newVersion transition is labelled Replace with new version; confirmation strings for LIFE-05 (screen 31d). 1.17: New lastActivityAt is the list sort key (LIST-09); set by user actions only, restored by Undo; ties by number then version; synced reorders deferred while the list is touched. 1.18: TemplateSpec values for the three templates (Inter embedded, sizes, colors); three-line company block; thin continuation header; Due on receipt placement; no overdue stamp (sections 7.1, 7.4). 1.19: IssuedDocumentView action pair: the main action filled with Share outlined beside it (SEND-04). 1.20: sample identity renamed to Brindle Falls Woodworks and Rosa Kettering in examples and accessibility labels. 1.21: TemplateSpec values for the plain document look: Helvetica Neue, ink #111111, Stone band #ECEAE6, no rule above the totals, header rule, vertical-bar separators (sections 7.1, 7.4); Inter no longer bundled for documents; the editor page uses the same DocumentStyle. 1.22: display name and every user-facing string use Out Loud Invoicing; code names (OutLoudDomain and the like) are unchanged. 1.23: iPhone Duo follows Apple's published guidance: base SDK iOS 27 or later (3.2), orientation list note (3.3), TD-10 additions for side bars, the fold, Split View and toolbar items (9.2), test matrix, M10 and the risk table (PLAT-02, ADAPT-01 to ADAPT-05). 1.24: Describe the job redesigned from the standalone Describe the job technical design and the ten decisions of December 13. Sections 4.9 (tidy step, trained basic reader, yardstick labeller, line builder), 4.10 (verification), 7.5 (device tiers, two speech engines, Apple model as a checked second opinion, device-only TranscriptStore, failure handling), 9.8 (voice sheet and Check the lines) and 14.3 (test sets, quality bars, training pipeline) rewritten; new 15.6 (build variants and rollout). Document.transcript removed; StoredLine.needsNumberCheck added. TD-12 replaced by TD-12 to TD-16; M7 split into M7a to M7c; risks and traceability updated (VOICE-01 to VOICE-91). 1.25: Labor or Time (TERM-10 to TERM-15): LineCategory.time renamed .labor; CompanySettings.laborWord; display name from the setting; PDFs take the word at finalize (4, 5, 9.9; TD-17). 1.26: PDF page view rule (SEND-11): one PageView wrapper with paper proportions, fit-width up to actual size; editor page width cap (9.6, 9.7). 1.27: Clean-up after the December 13 review of gaps and inconsistencies (Requirements 1.27). TD-08 rewritten: one measured layout for the preview and the PDF, and a native SwiftUI editor page that shares DocumentStyle, labels and totals (7.1, 9.5, 12, 18, 19). SchemaV1 gains subtotalAmount, taxAmount and totalAmount on Document and remindMissingCustomer on CompanyProfile; CompanySettings references now say CompanyProfile (5.3, 5.4, 5.8, 9.3, 9.6, 9.9). Finalizing wins in sync (SYNC-06) and duplicate detection ignores the prefix (6.4, 14.4). The delivery plan is reordered around the two TestFlight waves, with a schema review gate in M2, the production CloudKit deploy before wave 1 (M12) and a release milestone M13 (15.4, 16). Release-candidate round, core-build checks and test-wave housekeeping (15.6); release checklist rewritten (15.5); new 15.7 Operations after launch. M1 spikes extended to iCloud sign-out and account change and to observing sync errors (6.2, 16, 18). Microphone text matches VOICE-24 and the export-compliance key is set (3.3). The Apple model's output schema is written out (7.5). PDF font wording, PAID stamp on export, privacy manifest wording, 52 pt primary buttons, two-tier contrast test, status refresh at midnight, and stale references fixed (4.6, 4.10, 7.2, 7.5, 7.8, 10.2, 12, 15.1, 15.3, 17). The page-on-screen rule is now SEND-12. 1.28: The owner's decisions from the December 13 review (Requirements 1.28). First launch without an iCloud account stays device-only and asks once when an account appears (6.1, 9.9). Documents use the bundled Arimo face (7.1, 7.2, 18). One window on iPad (3.3). Describe the job and Preview stay at the bottom on iPad (9.2). No swipe actions on document rows (9.3). Digits written by the speech engine are not doubtful by form (4.9, 4.10). Recovery screen and About rows tied to ERR-06 and SET-04 (6.1, 13.3). Real test set collection (14.3). 1.29: Support wording and the PLAT-07 rating prompt (15.7). 1.30: All code lives in OutLoudInvoicingCodebase/ inside the repository, now named OutLoudInvoicing (3.1). 1.31: Milestone M0 as built: Config/ (identity, variant and shared build settings, Info.plist), Scripts/ (lint, format, ci) and ci_scripts/ added to the layout (3.1); placeholder bundle ID, and the iCloud capability held back until the owner names the container (3.2, 3.3); zero warnings enforced in the packages in every configuration (3.2); package tests run through each package, and Scripts/ci.sh stands in until Xcode Cloud exists (15.1). 1.32: Milestone M1. Domain as built: DisplayStatus gains deleted and optional dates, LineValidator takes the currency, DocumentIssues is a struct, NumberAllocator takes highestUsed, LaborWord, PrefixValidator, StatusInput (4.2 to 4.8); the DecimalInput example uses Spain, because Mexico writes decimals with a point (4.4). Spike findings recorded in new section 18.3, with notes at 5.3, 6.1, 6.2 and 7.5: what was run on the Mac and what still needs a signed build and an iCloud account. 1.33: Milestone M2. Persistence as built: finalize is two calls, a plan and a commit (5.8); StoreFactory takes the container name (6.1); as-built notes on typed access, the profile, queries and the operations added (5.4, 5.6, 5.7, 5.8); schema review result in new section 18.4. 1.34: Milestone M3. The Documents list as built (9.2 to 9.4): DetailRoute and SheetRoute, a List with selection for the rows, search and New in the system bottom bar, the folded header as the navigation subtitle, AppModel methods for every write, fixtures by launch argument (14), and what waits for M4 to M8. 1.35: Milestone M4. The layout engine, PDF renderer, thumbnails and stamps as built (7.1 to 7.4): PageModel and its block roles, the three TemplateSpecs, RenderSource, the document's own String Catalog and fonts in OutLoudServices, DocumentStore.read, draft thumbnails kept in memory, page snapshots (18.6), and what waits for the Arimo files and for M6. 1.36: The Arimo files (version 1.33) are in the Services package. Their licence is the SIL Open Font License 1.1, not Apache 2.0 as written before (7.1); lint fails when the files or the licence text are missing. 1.37: Milestone M5. The editor as built (2.3, 5.9, 7.7, 9.2, 9.5): EditorModel holds plain values and writes through DocumentStore.saveDraft, a new document has its id from the start, Preview is one pushed step instead of a bound path, the page is a List, the phone field is a UIKit field, the sheets' buttons sit under the keyboard, and what waits for M6, M8 and M10. 1.38: Milestone M6. The lifecycle as built (5.8, 7.9, 9.2, 9.6, 9.7, 9.9): saveDraft answers noLongerDraft, FinalizePrompt and FileNamer are in OutLoudDomain, the Router gains Previous versions, the Finalized sheet and the share card, finished documents and Preview are scrolling screens with the page inline, document questions are asked from the root, one share presenter, a first Settings screen that holds only Recently deleted, DeviceWords for the device's name in messages, and what waits for M8, M9 and M10. 1.39: Milestone M8. Settings and the company profile as built (7.6, 9.9, 13.3): ProfileEditing in OutLoudPersistence, LogoProcessor and DiagnosticsReport in OutLoudServices, Settings is pushed from the list on a path the Router owns (the owner's decision, replacing the sheet) and the company profile is a sheet only over a document, the screens that save when a field is left, a tax change refreshes drafts' stored amounts, the term question is counted in the store, and what waits for M9, M7 and the owner. 1.40: testing remediation. About has one Privacy row that opens the website; PrivacyView and its route are removed (9.9, 13.3). 1.41: the note under the Drafts list is removed (LIST-07); no design change. 1.42: empty states on the Estimates and Invoices filters (LIST-11); the words come from DocumentTerm, no design change. 1.43: the sample job can be an invoice (SampleJob.kind, SampleDocumentView, SheetRoute.sample) (9.x, SAMPLE-01). 1.44: the pages pictured on Paper size are buttons (SET-03); no design change. 1.45: the Settings gear is a button in the list's header row, not a toolbar item (9.9, SET-05). 1.46: the Top button on the document list (9.x, LIST-13). 1.47: every empty card but Estimates opens the sample invoice (9.x, SAMPLE-01). `DocumentQueries.list` no longer leaves drafts out of the Estimates and Invoices filters (LIST-07). `EditorModel` clears its new-line tint three seconds after both line sheets are closed, and the row background animates the change unless Reduce Motion is on (EDIT-10). Unfinished lines are noted in ochre before Preview (VAL-04). 1.48: capitalization follows Apple's convention (Styling Guidelines 3.3): DocumentTerm strings have a title-style and a lowercase form (4.7), the String Catalog marks labels with a Title-style comment, and `TitleStyleTests` checks them and the labels written in views (18.7). Quoted labels in this document are re-capitalized. The ERR-06 recovery screen keeps Share Diagnostics in its ••• menu, not as a button (6.1). The New sheet has only the medium detent until the picker is pushed (9.9, NEW-01). The Settings gear is back in the navigation bar, shown only while the list is at its top (9.9, SET-05). `AppModel.duplicate` keeps the router's selection from before the copy and restores it on Undo (NEW-07). `SampleDocumentView` is one ScrollView with the page as an `InlinePDFPage`, so its note and amount scroll away with the page, as on a finished document (SAMPLE-01). 1.49: the missing-name finalize question (SEND-10): `MissingNames` and `nameActions` in FinalizePrompt, `MissingNameSheet` over Preview, Router `askForBusinessName`, `askForCustomerName` and `customerNameFocus`; `DocumentStore.setRemindMissingCustomer` and the don't-mention action removed; remindMissingCustomer stays and the schema does not change (9.6). 1.50: the owner's decisions of December 15 (Requirements 1.52): no question before Replace with New Version, with `VersionBanner`, `DraftSnapshot.original`, `OriginalUntilFinalized` and `AppModel.discardVersion`; Delete Draft at once with an Undo toast, and the deleteDraft and replace DocumentQuestions removed (6.4 table, 9.7); the sample's Settings row and `canStart` removed (9.x, 9.9); one miniature page on every empty card. 1.51: Choose an Estimate, option F (Requirements 1.53): `PickerPlacement` in OutLoudDomain and `Document.pickerPlacement` decide each estimate's group and tap; Already Invoiced over `Section(isExpanded:)`; `PickerEmptyCard`; no schema change. 1.52: the owner's editor decisions, December 16 (Requirements 1.54). 1.53: a line field's whole box takes the tap; a line set as the panel rises is an open, not a switch; UI test note on typed text and the first tap after it; the iPad line panel is built only in the regular width. One line sheet (TD-11 revised): `EditorModel.startNewLine`, `anotherLine` and a new row held outside `content` until it has something in it; NewLineSheet removed; the keyboard bar is `LineKeyboardBar`, the sheet's own bottom inset, not a keyboard toolbar (9.5). `ValidationIssue.blocks`, `DocumentIssues.unfinishedLines`, and `LineValues.isCompletelyEmpty`, `hasAmount` and `detailParts` in OutLoudDomain; DocumentStore's finalize plan refuses only blocking issues (4.5, 5.8). `FinalizePrompt` gains `unfinishedLineCount`, `unfinishedActions` and `fixUnfinishedLines`; `MissingNameSheet` becomes `FinalizeAskSheet` with two steps; Preview's unfinished strip and `Router.showUnfinishedLines` (9.6). The layout engine prints unfinished lines with blanks and the category word (7.1). `NewLineTint` in OutLoudDomain times the tint, drawn inside the row (9.5). No schema change. 1.54: Undo or ask first (Requirements 1.55; no TD decision or schema change). `ExistingInvoice` carries the invoice's state, dates and stored total for the already-invoiced question; the Domain's `NewVersionQuestion` and `InvoiceAgainQuestion` decide which message a question shows, and `LifecycleWords` words both the document menu's and the picker's; `restore(id, keepingPlace:)` leaves lastActivityAt alone for Undo right after a delete (LIST-09); `logo(profileDefaults:)` reads the logo kept for Remove Logo's Undo, in memory only. The toast moves from an overlay on RootView to `ToastLayer`: one window per scene just above the app's (windowLevel .normal + 1, never key), so it shows over sheets; it takes touches only on the toast's own frame. 1.55: Print (Requirements 1.58; no TD decision or schema change). `ShownPDF` in OutLoudServices is the one source of the PDF that Share and Print hand over (stored bytes, PAID or VOID by state, earlier versions unstamped) and makes the on-demand Print Draft page; `StatusStamp.draft` adds the gray DRAFT mark, with six new page pictures; `AppModel+Print` and `PrintPresenter` show the system print panel; `AppModel.pdfFailure` replaces `shareFailure`, so Couldn't Prepare the PDF covers Share, Print and Print Draft and Try Again repeats the one that failed; `FileNamer.printJobName`; Command-P and Shift-Command-P are scene commands fed by `FocusedValues.documentCommands` from the editor and Preview, and by the Router for a finished document. 1.56: Finalize flow (Requirements 1.59; no TD decision or schema change). FinalizedSheet, `SheetRoute.finalized` and the outlined mode of the finished document's buttons are removed; `AppModel.finalize` calls `Router.showFinalized`, which closes Preview and sets `Router.finalizedCard` (was `shareCard`); the card has no button. `PrintCommands` reads the selection's document id, so Command-P also works on a document finalized straight after New. 1.57: Back to top bubble (Requirements 1.61; no TD decision or schema change): `TopBubble` in OutLoudDomain decides when the list's Top bubble shows, with its own tests; `TopBubbleTracker` and `TopBubbleButton` in the app feed it and draw it; the bar's Top item is gone. 1.58: drafts never print (Requirements 1.63): `printDraft`, `ShownPDF.draft`, `StatusStamp.draft`, `DocumentStyle.draftStamp` and the DRAFT snapshots are removed; the editor publishes only ⇧⌘P and Preview publishes no commands. 1.59: Draft rows (Requirements 1.64; no TD decision or schema change): `DocumentRowView.Trailing` (`.share`, `.reserved`, `.none`); `previewOrEdit` goes through `Router.openPreview(of:)`, which DocumentDetailView finishes as soon as the editor is placed, in place of the 600 ms wait. 1.60: `TopBubble.scrolled(to:end:)` ignores the bounce back from the end of the list, and the bubble comes after 16 points up, not 40 (LIST-13). 1.61: Settings edge cases (Requirements 1.67; no schema change): `CompanyHeader` in OutLoudDomain builds the company block's items for both the PDF and the editor page (TD-08); `ProfileFields.merging` and `refreshed` so the Company screen writes only typed fields; `Document.fixedTerm` (its own issued word, or its original's for a version draft); `EstimateCounts` carries the finished estimates' shared word and prefix; SalesTaxView builds each change on the last one sent. 1.62: Recently Deleted groups by deletion (Requirements 1.69; no schema change): versions sharing a deletedAt are one row, and DocumentStore.restore and deleteNow act on that group only; restore throws StoreError.cannotRestore(RestoreRefusal) for a version draft whose original is deleted, void, replaced or already has a draft. 1.63: M8 questions (Requirements 1.70; no schema change): the letterhead on Company is cropped from `PageModel` (TD-08, `DocumentRenderer.letterhead`); `SettingsRoute.companyPreview` and `Router.companySheetPath`; double-tap, limits and VoiceOver zoom in `PDFPageView`; `SocialSecurityNumber` in OutLoudDomain; `SavePresenter` for Save to Files; `RowSnapshot.copyTerm`. 1.64: editor fixes (Requirements 1.71; no schema change): `LineValues.missingFields`, `LineDraft.isComplete` and `nextEmptyField(after:)` in OutLoudDomain, one test of a complete line for the Needs… note, the status line, Next and Add Another Line (4.5); the line sheet rests at a measured content-height detent; `LineKeyboardBar` without Hide Keyboard; the sheet's checkmark; the top-bar checkmark in place of the keyboard toolbar; rounded rows drawn inside the List rows; the company header's full-width layout; the `-profile long` launch argument (9, 18.5); the line sheet's status only for the first three completed lines (`LineStatusHint`); the line sheet's checkmark closes the line in one tap; phone extensions and the company's phone, email and address like the customer's (7.7). 1.65: `LineRowLook` chooses the editor line row's outline and fill, with the ochre state for an unfinished line (section 9, VAL-04). 1.66: `SenderIdentity` (OutLoudDomain) decides whether anything identifies the sender, for the finalize question and the editor placeholder; FinalizePrompt's input is `senderIsMissing` and its action `.addBusinessDetails` (SEND-10, EDIT-06). 1.67: the line sheet's header reads the same `EditorModel.totals` as the page's total band for the document total under the line amount; `showsDocumentTotalInSheet` hides it while the open line is the only line (section 2.3, LINE-02). 1.68: round of six (Requirements 1.76): `duplicate(id, for:)` with `DuplicateRecipient` and the copy rule `CopiedContent.duplicated(for:)` in OutLoudDomain (NEW-07); `TopBubble.Motion` and `waitsToHide`, so the bubble's wait runs only while the list rests (LIST-13); `Toast.actionTitle` for Show after a restore, and `Router.show(_:)` (LIFE-08). 1.69: keyboards and the line sheet (Requirements 1.77): `EmailDomains` and `RecentAddresses` (with `AddressUse` and `AddressParts`) in OutLoudDomain; `addressUses(excluding:)` and `recentEmailDomains(excluding:)` on DocumentStore; `AddressSuggestion.fills`; the shared `AddressSuggestionCard` and `EmailDomainBar` views (EDIT-05, EDIT-16, PROF-02). 1.70: the top of Documents and keyboard bars (Requirements 1.78 and 1.79): `ListFilter.title(owedOnly:)` and `checked(owedOnly:)` with `ListTitle` in OutLoudPersistence, its words in the app; the list's inline title and `toolbarTitleMenu`; the shared `KeyboardHelperStyle`, `KeyboardHelper` and `KeyboardHelperRow` for the line sheet's bar and the email domain bars. 1.71: UI modernization (owner, December 18; UI modernization; Requirements 1.80, Styling Guidelines 0.61): the editor's Describe the Job and Preview, and Preview's Finalize, are pinned with `safeAreaBar` as glass buttons with no background or divider, in place of safeAreaInset; toolbar items were tried and were too small (9.2, 9.5, 9.6); the Describe the Job sheets' pinned actions are a bar with `.glass` and `.glassProminent` and the system's cancel button (9.8); new 10.3 Bars; a device check of `.glassProminent` for New (9.3). Built the same day for the screens that exist: `BarLabel`, `barMainAction()`, `barLabelledAction()` and `pinnedBarLabel(fills:)`; the editor's `bottomBar`; Preview's `finalizeButton`; New with `.glassProminent`. The Describe the Job sheets follow when they are built. 1.72: quick amounts and Company's address keyboard (Requirements 1.81): `LineUnit.quickAmounts` gives half and one for each, feet and square feet; `quickAmountSpoken` says Add a half and Add one for them; CompanyProfileView's Address uses `.numbersAndPunctuation` while `addressOpensOnNumbers`, which is set on load and when the field loses focus, never under the cursor. 1.73: fluid editing, the Documents title and search (Requirements 1.82): `NewLineTint` has no hold and a 1.0 s fade, and decides `marker(unfinished:)`; `EditorModel.letGo` starts a line's fade when the sheet starts to close and drops an unfinished line from the tinted set at once (18.4 editor notes); `EditorModel.finishLine(focus:)` is the one close path for the sheet's checkmark and the keyboard bar's Done; Documents has `navigationTitle("Documents")` in large display mode with the same `toolbarTitleMenu`, and the subtitle is built in `foldedSummary`; the list has `.scrollEdgeEffectStyle(.hard, for: .bottom)` (9.3). 1.74: numbering (owner, December 18; Numbering; https://claude.ai/artifact/KvUH6P1naUag2AzhsAPL8T; Requirements 1.83): a soft floor in place of the highest-number rule. Domain: `NumberAllocator.firstUnused(from:used:)` replaces `next(highestUsed:configuredNext:)`, and `lowestAllowedNext` and `mergedHighestUsed` are gone; Next Number has 1 to 7 digits; `PrefixValidator.typed`, the digits-only limit, the reserved words and the other type's past prefixes; new `DigitInput`, `RetiredNumber` and `NumberingSheet`, the pure evaluation the sheet and the save share (4.8; TD-03 reworded). Persistence: SchemaV1 loses `highestEstimateNumberUsed` and `highestInvoiceNumberUsed` and gains `nextEstimateNumberEditedAt`, `nextInvoiceNumberEditedAt` and `retiredNumbersData` (5.3); `NumberingQueries.nextNumber` is the one source of the next number; `saveNumbering` replaces `setPrefix` and `setNextNumber`; `undoDraftConversion` puts Next Number back; `deleteNow` and `purgeExpired` retire numbers; `resetTestData` (5.8); Next Number merges by the later edit, retired numbers by union, and duplicates are grouped by kind, prefix and number (5.6, 6.4). App: NumberingView is read-only rows, NumberingSheetView is presented as `SheetRoute.numbering(DocumentKind)`, and Numbering is the one settings screen that does not save when a field is left (9.9); Reset Test Data under `TESTER_TOOLS` (15.6); tests and fixtures (14.2, 14.4, 18.5); the retired-numbers storage is not yet tested against CloudKit (18.4); for M9, the first finalize on a new install waits for the first fetch (section 16). 1.75: app-wide edge cases (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj; Requirements 1.84). Domain: `CalendarDay` and `DayWords`, and `EndDateResolver`, `StatusCalculator` and `DisplayStatus` in days (4.6); `RateFormatter` (4.1); tax applies only when on with a rate above 0, and `SourceTaxOffer` (4.3); `DecimalInput.parse` takes a grouping separator only before exactly three digits and reads digits of any script through `DigitInput` (4.4); the negative-price message, `TextLimit` and `TextRules` (4.5). Persistence: SchemaV1 stores six day numbers in place of six dates and gains `sourceTaxSettled`; the old date properties stay for `LegacyDates.convert` until the schema review (5.3, 5.5, 18.4); search by words, number forms, phone digits and totals, with `Search.Terms`, `Search.textVersion` and a one-time rebuild (5.7); `undo` applies only in the state the change produced, `restoreEndDate`, `setPaidDay` and `undoPaidDay`, `useSourceTax`, `newestIssued`, and the limits and clean-up in the draft and profile saves (5.8). App: `FailureKind` sorts errors in one place, the reason the store did not open is logged and kept, lack of space is named, and the diagnostics report works with no store (13); `StoreFailureView` with Try Again (6.1); `BackgroundSave` and the editor closing on `noLongerDraft` (9.5); the date note at finalize and Preview drawn again on a new day (9.6); Paid On, the missing-PDF state and the shared-PDF folder removed at launch (9.7); the Undo message's time with assistive technology (12). Recorded for later: a force-quit within a second of typing (9.5), currency decimals read from iOS (4.1), file protection (5.1), the profile merge field by field (5.6), a PDF that arrives after its document and Undo across devices (6.4), calendar days in sync and export (6.4, 7.8, 16). The rule for model changes from the first tester build (5.5, 15.4). Tests and fixtures (14.2, 18.5); 18.8 corrected to the code.

## Contents

- [1. Introduction](#1-introduction)
- [2. Architecture overview](#2-architecture-overview)
- [3. Project setup](#3-project-setup)
- [4. Domain layer](#4-domain-layer)
- [5. Persistence](#5-persistence)
- [6. Sync](#6-sync)
- [7. Services](#7-services)
- [8. Concurrency model](#8-concurrency-model)
- [9. Features layer](#9-features-layer)
- [10. Design system implementation](#10-design-system-implementation)
- [11. Localization](#11-localization)
- [12. Accessibility](#12-accessibility)
- [13. Errors, logging and diagnostics](#13-errors-logging-and-diagnostics)
- [14. Testing strategy](#14-testing-strategy)
- [15. Build, release and operations](#15-build-release-and-operations)
- [16. Delivery plan](#16-delivery-plan)
- [17. Requirements traceability](#17-requirements-traceability)
- [18. Risks and open technical questions](#18-risks-and-open-technical-questions)
- [19. Design decision record](#19-design-decision-record)

---

## 1. Introduction

### 1.1 Purpose

This document describes how Out Loud Invoicing 2.0 will be built. What the product is and why (the document is the product; Describe the job as the lead feature) is set out in Requirements section 2.1; this document only follows it. It turns the behavior specified in Out Loud Invoicing Requirements v2 into an architecture, a data model, algorithms, component designs, a test strategy and a delivery plan. A developer should be able to start the Xcode project from this document and know where every requirement lives in code.

### 1.2 Audience

The primary readers are the engineers building the app, including AI coding agents working from this document. The product owner should read sections 2, 3 and 18 to confirm that the plan matches the product.

### 1.3 Related documents

- Out Loud Invoicing Requirements v2 (Requirements/Out Loud Invoicing Requirements v2.md). Requirement IDs such as LIST-05 and VOICE-12 refer to it.
- v1 code review (Claude Doc titled “BenchSeat v1 code review”): what was wrong with v1 and what to keep.
- the design canvas: document list, editor with line sheet, voice flow, color directions.

### 1.4 Conventions

- Design decisions are numbered TD-nn and state the decision and the reason. Changing one requires updating this document.
- Code is illustrative Swift that uses APIs available from iOS 26; the app is built with the current SDK (iOS 27 or later, PLAT-02). It shows shape and intent. Exact API signatures must be checked against the SDK at implementation time, especially for frameworks that are new in iOS 26 (SpeechAnalyzer, Foundation Models).
- Names in code font are proposed type, file and module names.

### 1.5 Guiding constraints

Five constraints shape almost every decision below.

- No servers and no accounts. Everything runs on the device and in the user's private iCloud database (PRIV-01, SYNC-01).
- No third-party dependencies (PLAT-03). Every capability comes from Apple frameworks or from code in this repository.
- Finalized documents are immutable (LIFE-02). This removes most sync conflicts and makes the issued PDF the legal record.
- The CloudKit production schema can only grow (DATA-03). The model must be right before the first production deploy.
- v1 failed in specific, known ways: logic in views, string-typed data, saving on every keystroke, file I/O while drawing rows, unchecked model output. Each has a named countermeasure in this design.

---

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

## 3. Project setup

### 3.1 Repository layout

```text
OutLoudInvoicing/                 The repository (github.com/driftwoodstudiosma/OutLoudInvoicing)
  CLAUDE.md  HANDOFF.md  .gitignore
  Requirements/                   Requirements documents
  Design/                         This document, the Styling Guidelines, the test set plan
  Golden Screens/                 The screens to copy
  Go Live Plan/  Monetizations Plan/  Claude outputs/  tools/
  OutLoudInvoicingCodebase/       All code. Nothing outside this folder is built.
    OutLoud.xcodeproj
    Config/                       Identity.xcconfig (bundle ID, team), Variant.xcconfig (15.6),
                                  Shared.xcconfig (project-wide build settings), OutLoud-Info.plist
    Scripts/                      lint.sh, format.sh, ci.sh
    ci_scripts/                   Xcode Cloud hooks (15.1)
    OutLoud/                      App target (Features layer)
      App/                        OutLoudApp, AppModel, Router
      Features/
        DocumentList/  NewDocument/  Editor/  Preview/  IssuedDocument/
        Voice/  Settings/  Profile/  Export/  RecentlyDeleted/
      DesignSystem/               Palette, StatusLine, buttons, typography helpers
      Resources/
        Assets.xcassets           Colors (light/dark), app icon
        Localizable.xcstrings     String Catalog
        PrivacyInfo.xcprivacy
    Packages/
      OutLoudDomain/            Sources/, Tests/
      OutLoudPersistence/       Sources/, Tests/
      OutLoudServices/          Sources/, Tests/
    OutLoudUITests/
```

Agents and Xcode tools are started at the repository root, so `CLAUDE.md` and the documents are in reach; build and test commands name the project inside `OutLoudInvoicingCodebase/`. Code names such as OutLoud.xcodeproj and OutLoudDomain stay (PLAT-04).

### 3.2 Targets and build settings

| Setting | Value | Why |
| --- | --- | --- |
| Deployment target | iOS 26.0 (iPhone and iPad) | PLAT-02; SpeechAnalyzer and Foundation Models need iOS 26 |
| Base SDK | Latest released (iOS 27 or later; Xcode 27.1 at the time of writing) | PLAT-02; an app built with an earlier SDK runs at ordinary iPhone size on iPhone Duo and does not fill its displays |
| Devices | iPhone, iPad (universal) | PLAT-01; iPhone Duo uses the iPhone slice |
| Swift language mode | Swift 6 | ENG-01 |
| Strict concurrency | Complete | ENG-01 |
| Default actor isolation (app target) | MainActor | UI code is main-actor by default; packages stay nonisolated |
| Treat warnings as errors | Yes in Release for the app; in every configuration for the three packages (set in each Package.swift) | Keeps the build at zero warnings |
| Bundle identifier | com.<company>.outloud | PLAT-04; final value set by the owner. Set only in Config/Identity.xcconfig, which holds the placeholder com.example.outloud until then. Likely final value, not yet confirmed (owner, December 13): com.driftwoodstudios.outloudinvoicing |
| Display name (CFBundleDisplayName) | Out Loud Invoicing | PLAT-04; the same as the App Store name. iOS may shorten it with an ellipsis under the icon. No user-facing string uses Out Loud alone; package and target names (OutLoudDomain, OutLoud.xcodeproj) are code names and stay |
| iCloud container | iCloud.com.<company>.outloud | PLAT-04. Not declared in the project until the owner gives the name: a container can never be renamed or deleted, and a signed build with a placeholder would register it. Likely final value, not yet confirmed (owner, December 13): iCloud.com.driftwoodstudios.outloudinvoicing |

### 3.3 Capabilities and Info.plist

| Item | Value |
| --- | --- |
| iCloud | CloudKit, container iCloud.com.<company>.outloud. Added with the entitlements file once the container is named (M9 at the latest); the M0 project has no entitlements |
| Background Modes | Remote notifications (CloudKit pushes for sync); added with the iCloud capability |
| NSMicrophoneUsageDescription | Out Loud Invoicing listens only while you describe a job, to turn what you say into line items. Audio isn't saved or sent anywhere. (VOICE-24; left out of core test builds, section 15.6) |
| NSSpeechRecognitionUsageDescription | Included if the speech framework requires it for the chosen API; text explains on-device recognition. |
| UIApplicationSupportsMultipleScenes | NO in 2.0: one window. The app still resizes and shares the screen with other apps (ADAPT-03); a second window is deferred (Requirements 27.1) |
| ITSAppUsesNonExemptEncryption | NO (the app uses only the system's encryption, so uploads are not asked about export compliance) |
| Supported orientations | All on iPad; portrait and landscape on iPhone. The iPhone Duo inner display does not honor this list, so no layout code reads orientation (ADAPT-05) |

### 3.4 Configurations

- Debug: CloudKit development environment, development APNs, extra logging categories enabled, an in-memory store option for UI tests (launch argument -uiTestingInMemoryStore).
- Release: CloudKit production environment, production APNs, logging at default levels only.
- A launch argument -seedFixtures loads the fixture set used by acceptance scenarios A to J.

---

## 4. Domain layer

The Domain package is the heart of the app. Everything here is a value type, Sendable, deterministic and covered by unit tests. Nothing here knows about storage or screens.

### 4.1 Money

> **TD-02 · Decimal with explicit rounding, currency carried alongside**
>
> **Decision:** All amounts are Foundation Decimal. Rounding uses NSDecimalRound with .plain (half up) at the currency's minor-unit scale. A Money value pairs an amount with a currency code.
>
> **Why:** Binary floating point cannot represent cents exactly (MONEY-01). Keeping the currency with the amount prevents mixing currencies after a settings change (MONEY-03).

```swift
public struct CurrencyCode: Hashable, Codable, Sendable {
    public let identifier: String            // "USD", "MXN"
    public var minorUnits: Int {             // 2 for USD and MXN, 0 for JPY
        // Derived from Locale.Currency / NumberFormatter.maximumFractionDigits
    }
}

public struct Money: Hashable, Codable, Sendable {
    public var amount: Decimal
    public var currency: CurrencyCode

    public func rounded() -> Money {
        var value = amount, result = Decimal()
        NSDecimalRound(&result, &value, currency.minorUnits, .plain)
        return Money(amount: result, currency: currency)
    }
}
```

`RateFormatter.string(_:currency:locale:)` (`TextRules.swift`) writes a unit price that stands beside a quantity: the currency's decimals at least, and as many as were typed, up to three (`DecimalInput.maxFractionDigits`), so 100 ft × $0.125 reads beside the $12.50 it multiplies out to (EDIT-07, PDF-04; December 18). The editor's line detail and per forms (`EditorModel`) and the layout engine's (`DocumentLayoutEngine`) both call it, so the page and the PDF agree (TD-08). Amounts and totals keep the currency's decimals. Check the Lines and the CSV use it when they exist. A zero-decimal currency accepts no decimals, as before.

Known limit, recorded December 18 (App-wide edge cases, case M8): `minorUnits` is read from iOS on each run. If iOS changes the number of decimals a currency has, drafts in that currency round differently from then on; finished documents keep their stored amounts and PDF. The risk is low. Consider storing the decimals with each document at the next model change.

### 4.2 Lines

```swift
public enum LineCategory: String, Codable, CaseIterable, Sendable { case labor, materials, other }

public enum LineUnit: String, Codable, CaseIterable, Sendable {
    case hours, days, each, feet, squareFeet, flat
    public var usesQuantity: Bool { self != .flat }

    /// Charge-by choices offered for a category, in display order (LINE-11).
    public static func choices(for c: LineCategory) -> [LineUnit] {
        switch c {
        case .labor:    [.hours, .days, .flat]
        case .materials: [.each, .feet, .squareFeet, .flat]
        case .other:    [.each, .flat]
        }
    }
    public static func defaultUnit(for c: LineCategory) -> LineUnit {
        switch c { case .labor: .hours; case .materials: .each; case .other: .flat }
    }
    /// Keeps the unit when the new category offers it, otherwise the default (LINE-04).
    public func adjusted(for c: LineCategory) -> LineUnit {
        Self.choices(for: c).contains(self) ? self : Self.defaultUnit(for: c)
    }
}

public struct LineValues: Hashable, Codable, Sendable {
    public var description: String
    public var category: LineCategory
    public var unit: LineUnit
    public var quantity: Decimal?     // ignored when unit == .flat
    public var price: Decimal?
    public var isTaxable: Bool

    public func amount(in currency: CurrencyCode) -> Money {
        let q = unit.usesQuantity ? (quantity ?? 0) : 1
        return Money(amount: q * (price ?? 0), currency: currency).rounded()   // MONEY-02
    }
}
```

The UI only offers LineUnit.choices(for:) for the line's category, and changing the category calls adjusted(for:). The model itself does not reject an unusual pair (for example a material line in hours from an older draft or a voice result): it is displayed and kept until the user changes it, so no data is lost. Field labels come from the unit: hours gives Hours × Rate per Hour, days gives Days × Day Rate, each gives Qty × Price Each, feet gives Feet × Price per Ft, squareFeet gives Sq Ft × Price per Sq Ft, flat gives one Amount field (LINE-03). Short unit text for the page, PDF and thumbnails comes from LineUnit.shortLabel: hr, days, ea, ft, sq ft, with no singular forms; LineUnit.columnLabel gives hr, day(s), ea, ft, sq ft for places with no quantity, such as the export CSV (EDIT-07). These labels, and the message for each ValidationIssue, are user-facing text, so they are added with the String Catalog entries that the app and the layout engine share (M3 and M4), not in M1; Domain stays free of display strings until then.

LineValues is shared by the editor draft, the persistence model (which converts to and from it), the PDF layout engine and the voice pipeline. One type means one set of rules.

### 4.3 Totals and tax

```swift
public struct TaxSettings: Hashable, Codable, Sendable {
    public var isEnabled: Bool
    public var rate: Decimal            // percent, e.g. 6.625
    public var label: String            // "Sales tax", "IVA"
    public var taxableByDefault: Set<LineCategory>
}

public struct Totals: Equatable, Sendable {
    public let subtotal: Money
    public let taxableBase: Money
    public let tax: Money?              // nil when tax does not apply
    public let total: Money

    public static func compute(_ lines: [LineValues], currency: CurrencyCode,
                               taxRate: Decimal?) -> Totals {
        let amounts = lines.map { $0.amount(in: currency) }
        let subtotal = amounts.reduce(Decimal(0)) { $0 + $1.amount }
        let base = zip(lines, amounts).filter { $0.0.isTaxable }
                                      .reduce(Decimal(0)) { $0 + $1.1.amount }
        guard let rate = taxRate else {
            let s = Money(amount: subtotal, currency: currency)
            return Totals(subtotal: s, taxableBase: Money(amount: 0, currency: currency),
                          tax: nil, total: s)
        }
        let tax = Money(amount: base * rate / 100, currency: currency).rounded() // TAX-04
        return Totals(subtotal: Money(amount: subtotal, currency: currency),
                      taxableBase: Money(amount: base, currency: currency),
                      tax: tax, total: Money(amount: subtotal + tax.amount, currency: currency))
    }
}
```

Tax is rounded once on the taxable base, not per line. A draft passes taxRate from the current TaxSettings every time its totals are computed, or nil when tax is off, unless taxFromOriginal is true: a new version draft keeps the rate and label copied from its original until the user chooses Use current, Remove Tax or Add sales tax, which clears the flag (LIFE-04); a finalized document passes the taxRate it captured at finalize (TAX-05). Turning tax off therefore removes tax from every draft at once without rewriting them, and turning it back on restores it, because each line keeps isTaxable (TAX-01). Worked check: taxable base 500.00 at 6.625% is 33.125, which rounds half up to 33.13.

Tax applies only when it is switched on and the rate is above 0 (TAX-02; December 18). `TaxSettings.applies` is the one rule: `rateForDrafts` and `labelForDrafts` return nil without it, so a switch left on with no rate gives no tax row, never a row of 0%, and finalize captures no rate or label. `isTaxableByDefault` follows the switch alone. A real rate with no taxable line still gives Subtotal and a tax row of zero.

`SourceTaxOffer` (`SourceTax.swift`) compares an invoice draft with the finalized estimate it came from (NEW-05; December 18). It takes `SourceEstimateFacts` (the estimate's number, stored total, rate, label and lines), the draft's lines, and the rate and label the draft would use now. It is nil when the tax agrees, or when the draft's lines are no longer the estimate's (the same values in the same order), since the totals then no longer correspond. Otherwise it carries one action: `useRate`, `removeTax` or `addTax(label:rate:)`, the three forms a version draft has, in the other direction.

### 4.4 Decimal input

Text fields hold strings while the user types (so "2." survives a redraw). DecimalInput converts between field text and Decimal using the user's locale, and implements LINE-10.

```swift
public enum DecimalInput {
    /// Accepts the locale's decimal separator; takes a grouping separator only before exactly
    /// three digits; strips currency symbols and spaces; reads digits of any script. Rejects negatives.
    /// Max 9 integer digits, 3 fraction digits.
    public static func parse(_ text: String, locale: Locale) -> Decimal?
    public static func format(_ value: Decimal?, locale: Locale) -> String
}
```

- Pasting "$1,500.00" in en_US gives 1500.
- In es_ES, "2,5" gives 2.5 because the decimal separator comes from the locale. Mexico (es_MX) writes decimals with a point and groups with a comma, like the United States, so there "2,5" is not a number (until December 18 it read as 25). The app follows the device's Region setting, as iOS apps do (owner decision, December 13; LINE-10).
- `fractionDigits: 0` is passed for a price in a currency with no minor unit, where a separator is refused (MONEY-03).
- Text with a trailing separator ("2.") parses to 2 for the live amount, and the field keeps the text as typed.
- A minus sign anywhere makes the value invalid.
- A grouping separator counts only where it groups: never first, and followed by exactly three digits (LINE-10; December 18). "1,234", "1,234.5" and "12,345,678" parse; "1,5", "1,50", "1,2345", ",500", "12,34,567" and "1,234,5" return nil, which the fields already treat as text they do not take. Before this, every grouping separator was dropped, so "1,5" became 15. Where the comma is the decimal separator the roles are swapped.
- Digits in other scripts are converted first by `DigitInput.western`. It is the one helper for every number field: quantity, price, tax rate, custom days and Next Number.

### 4.5 Validation

```swift
public enum ValidationIssue: Hashable, Sendable {
    case missingDescription
    case missingPrice
    case invalidPrice
    case quantityNotPositive     // unit uses quantity and quantity <= 0 or nil
    case amountTooLarge          // line amount above Money.maximum (LINE-10)
}

public enum LineValidator {
    public static func issues(for line: LineValues, currency: CurrencyCode) -> [ValidationIssue]
    public static func documentIssues(_ lines: [LineValues], currency: CurrencyCode,
                                      taxRate: Decimal?) -> DocumentIssues
    // DocumentIssues: hasNoLines, lines [lineIndex: blocking issues], totalTooLarge, unfinishedLines [lineIndex].
    // ValidationIssue.blocks is true only for invalidPrice and amountTooLarge: only those, no lines and a total
    // too large stop Preview and Finalize (VAL-01). The rest make a line unfinished (VAL-04).
    // LineValues.isCompletelyEmpty (no description, quantity or price: a new row is dropped, LINE-08),
    // hasAmount (the amount column prints a figure) and detailParts (what the detail line can say, PDF-04).
    // The currency is needed for the amount limit and for whole-number prices.
}
```

Validation that blocks runs only when the user taps Preview (VAL-01, VAL-02). Before that, the editor reads the same `LineValidator.issues` on every draw to note a line missing its quantity or price in ochre (`EditorModel.unfinishedNote`, VAL-04); it never blocks.

One test of a complete line serves the page and the line sheet (LINE-02, VAL-04). `LineValues.missingFields(currency:)` returns the fields of the non-blocking issues as `ValidationIssue.Field` (description, quantity, price; `CaseIterable` in that order). `LineDraft.missingFields`, `isComplete` and `nextEmptyField(after:currency:locale:)` read the draft through it: complete means no missing field, and the next empty field is the first missing one after the focused field, wrapping round, never the focused field itself (nil when it is the only gap or there is none; Flat never reports a quantity, because the validator never does). The Needs… note, the sheet's status line, the bar's Next and Add Another Line all use these, so they cannot disagree; `LineCompletenessTests` checks the agreement. Missing customer or job details are never issues (VAL-03). Each issue maps to one localized message, for example quantityNotPositive with unit hours gives "Enter hours greater than 0." Money.maximum is 999,999,999.99 (999,999,999 for zero-decimal currencies); amountTooLarge applies to a line, and documentIssues also reports a total above the maximum ("This amount is too large").

A negative price is `invalidPrice`, which blocks, and its message is Prices can't be negative. Discounts aren't supported yet. (LINE-10, VAL-02; December 18). Known gap: `invalidPrice` also covers a price with more decimals than the field allows, so the same words show for that case (Steps still to do, Round 32).

Text limits and clean-up (VAL-05; December 18) are in `TextRules.swift`. `TextLimit` holds the limits as named constants, counted in characters as the user sees them: `name` 100, `address` 250, `lineDescription` 500, `notes` 4,000, `paymentInstructions` 1,000, `contact` 100, `idLabel` 16, `idNumber` 40, `taxLabel` 24. `TextRules.limited(_:to:)` cuts text to a limit, `oneLine(_:limit:)` turns line breaks and tabs into a single space, and `block(_:limit:)` drops blank lines and spaces around a field of several lines. The fields stop taking text at the limit, and the draft and profile saves apply the same functions (5.8), so text that arrives by a duplicate, Describe the Job or sync is held to the same limits. The clean-up runs at save, never while typing, so the cursor is not moved.

### 4.6 Dates, terms and derived status

```swift
public enum PaymentTerms: Hashable, Codable, Sendable {
    case dueOnReceipt
    case days(Int)                   // 7, 15, 30 or a custom number of days
}

public enum ValidityPeriod: Hashable, Codable, Sendable {
    case none
    case days(Int)                   // 15, 30, 60, custom
}

public enum DisplayStatus: Equatable, Sendable {
    case draft
    case open, expired, accepted(CalendarDay?), declined(CalendarDay?)
    case unpaid(daysSinceIssue: Int), overdue(daysPastDue: Int), paid(CalendarDay?)
    case void, replaced, deleted
}
// Days are optional because a synced record can arrive with the state but not yet the day.
// deleted is what Recently Deleted rows get; StatusCalculator.status(for:today:) takes a StatusInput
// (state, issue day, end day, accepted, declined and paid days) and today as a CalendarDay.
```

A document's own dates are calendar days, not moments (DATE-05; December 18; the reasoning is in 18.8). `CalendarDay` (`CalendarDay.swift`) holds a year, month and day in the Gregorian calendar. It is `Comparable`; `adding(days:)` and `days(to:)` work with no time zone; `init(_:calendar:)` reads the day a moment falls on in that calendar's zone and `date(in:)` gives that day's start; `rawValue` is one integer, year × 10,000 + month × 100 + day (20261218), which sorts in date order. `EndDateResolver.dueDay(issueDay:terms:)` and `validUntil(issueDay:period:)` add days to a day, and `StatusCalculator` compares days. The device's zone is read at two points only: today, and a day picked in a date picker. `DayWords.string(_:style:locale:)` writes a day in the Gregorian calendar with the locale's month names and order, whatever calendar the device is set to (DATE-06), and `DayWords.pickerCalendar(zone:)` gives the app's date pickers the same calendar. The app's `DateWords` and the layout engine both go through it.

Overdue and Expired are calculated, never stored (DATE-03, DATE-04). Expired applies only to an estimate whose stored state is open; accepted and declined estimates never become expired (LIFE-03). StatusCalculator takes the stored state, the issue day, the due or valid-until day and "today", the current moment read as a day in the user's calendar and time zone, and returns a DisplayStatus. "Today" is injected so tests can move the clock. The list and an open document work DisplayStatus out again on the system's day-change and time-zone-change notifications and when the scene becomes active (DATE-03). Comparisons are between calendar days, so an invoice due March 16 is Unpaid all of March 16 in the user's time zone and Overdue from March 17.

The due or valid-until date has two modes, recorded by `endDatePickedByUser` (DATE-02, DATE-04). While it is false, the date follows the document's terms: `EndDateResolver` computes it from the issue date and `termsData`, on the draft (from today's date) and at finalize (from the finalize date), so the editor matches the preview and a draft finalized a week late still gives the customer the full period. A draft's issue day stays nil; the editor and preview display today's date in its place (DATE-01), using the same injected "today" as StatusCalculator. Picking a date in the calendar, or choosing Due on receipt or No end date, stores that choice and sets the flag to true; finalize then keeps the stored date. Reset sets `termsData` from the current Settings default and the flag back to false. Changing the Settings default never touches existing documents, because each draft keeps its own `termsData`.

### 4.7 Document states and transitions

```swift
public enum DocumentKind: String, Codable, Sendable { case estimate, invoice }

/// The user's word for estimates (TERM-01). The kind stays .estimate internally; only display changes.
public enum DocumentTerm: String, Codable, Sendable { case estimate, quote }
// Every user-facing string that names the type (title, plural, article, total label, prefix default)
// is looked up from DocumentTerm through the String Catalog; no view hard-codes "estimate".
// Each has two forms: title-style for buttons, menu items, titles and row labels (New Quote,
// Delete Quote, Share Quote, Next Quote) and lowercase inside running text (an estimate, this quote).
// A finished estimate uses its own issuedTerm; drafts and new UI use the current setting.

public enum DocumentState: String, Codable, Sendable {
    case draft
    case open, accepted, declined          // estimates
    case unpaid, paid, void                 // invoices
    case replaced, deleted                // both
}

public enum Transition: Sendable {
    case finalize, markAccepted, markDeclined, reopen
    case markPaid, markUnpaid, void
    case newVersion                           // creates a new draft; original unchanged. UI label: "Replace with New Version" (never "New version")
    case replace                            // original, when its new version is finalized
    case delete, restore
}

public enum StateMachine {
    public static func canApply(_ t: Transition, kind: DocumentKind,
                                state: DocumentState) -> Bool
    public static func apply(_ t: Transition, kind: DocumentKind,
                             state: DocumentState) throws -> DocumentState
    public static func needsConfirmation(_ t: Transition, kind: DocumentKind,
                                         state: DocumentState) -> Bool
}
```

| From | Transition | To | Confirm | Requirement |
| --- | --- | --- | --- | --- |
| draft (including a version draft, whatever the status of the version it replaces) | finalize | open / unpaid | Yes | LIFE-01, LIFE-05, SEND-02 |
| open (including expired) | markAccepted / markDeclined | accepted / declined | No (Undo message) | LIFE-03 |
| open, declined (source estimate) | markAccepted, automatic when an invoice with this sourceEstimate is finalized; applied to the current version of the estimate's chain inside the same finalize transaction; skipped if already accepted or deleted | accepted | No | LIFE-10 |
| accepted, declined | reopen | open (shown Expired if past valid-until) | No | LIFE-03 |
| unpaid | markPaid | paid | No | LIST-05 |
| paid (current version only) | markUnpaid | unpaid, shown Overdue if past the due date | No (Undo message) | LIST-05 |
| unpaid | void | void | Yes | LIFE-06 |
| paid | void | void | Yes (stronger) | LIFE-06 |
| open, unpaid | newVersion | unchanged; new draft | No | LIFE-04 |
| accepted, declined, paid | newVersion | unchanged; new draft | No (owner, December 15): the version draft opens with a banner and Discard (screen 31d) | LIFE-05 |
| any finalized | replace | replaced | No (automatic) | LIFE-04 |
| draft, any estimate | delete | deleted | Draft: no, at once with Undo; finalized estimate: yes, pending the owner | LIFE-07 |
| deleted | restore | previous state | No | LIFE-08 |

markUnpaid clears the paid day (paidAt until December 18) and returns the previous value to the caller, which holds it for the five-second Undo; Undo reapplies markPaid with that date rather than today. Because the stamp follows state (section 7.4), a cleared paid day also means no PAID stamp. A version draft of the invoice is not touched.

Every action button in the UI asks StateMachine.canApply before it is shown, so the actions table in Requirements section 9.2 is implemented in one place. Invoices never accept delete, which is how "no Delete on finalized invoices" is guaranteed. Restoring needs the previous state, so Document stores stateBeforeDeletion.

### 4.8 Numbering

Numbering has a soft floor (owner, December 18; NUM-02 to NUM-07): a printed number, prefix and number together, is never issued twice for a DocumentKind, and apart from that Next Number is free. Nothing uses a highest number as a limit.

- **Format (NUM-01).** `PREFIX-0042`: prefix, hyphen, the number padded to four digits and growing past 9999. Versions add ` v2`.
- **Which number a document gets (NUM-02).** At finalize, a document that is not a version takes the first number at or above the Next Number setting that its kind has not already used with the current prefix. Used numbers are stepped over without a question. After the finalize, Next Number is the number taken plus one. A failed finalize takes no number. A version keeps its original's number and prefix.
- **What used means (NUM-06).** A number is used, for a kind and prefix, when a document of that kind carries that prefix and number in any state (finalized, void, replaced, accepted, declined, paid or in Recently Deleted; drafts have no number, except version drafts, which carry their original's), or when it is in the retired numbers: numbers whose last document was removed for good by Delete Now or the 30-day removal (section 5.8). The highest number used is something the sheet can mention in a note, worked out from the used set; it is never a limit.
- **Next Number (NUM-03).** Digits only, 1 to `maxNextNumberDigits` (7) of them, value at least 1. If the saved value already has more digits, `digitLimit(saved:)` is that value's length, so it can still be edited. Leading zeros are ignored, and digits in any script are converted through `DigitInput.western`, the one helper that reads digits of any script (the app-wide round will use it in the other number fields; today only Next Number does). It can be raised or lowered freely; the one value not accepted is a number used with the prefix in the Prefix field.
- **Prefix (NUM-04).** 1 to 6 characters, A to Z and 0 to 9, saved in capitals, filtered and limited as typed by `PrefixValidator.typed(_:)`. Not accepted: empty; digits only and longer than `maxDigitsOnlyLength` (4); a `reserved` word (DRAFT, VOID, PAID); the other kind's current prefix; any prefix the other kind has finalized a document with or has in the retired numbers. A prefix change leaves Next Number as it is (INV-0215, then FAC-0216), and a prefix this kind has not used can start at 0001, because uniqueness is on prefix plus number.
- **Estimate or Quote (TERM-04).** While estimatePrefixIsDefault is true, changing the term sets estimatePrefix to EST or QUO. `setEstimatePrefix` sets estimatePrefixIsDefault to whether the saved prefix equals the current word's default, so typing the default back makes the prefix follow the word again. `PrefixValidator.estimatePrefix(current:isDefault:term:invoicePrefix:invoiceUsed:)` never moves the default onto the invoice prefix or a prefix invoices have used; then it stays as it was. A switch leaves Next Number alone, so the sequence continues (EST-0019, then QUO-0020). finalize writes issuedTermRaw from the current setting; new versions copy issuedTermRaw and the number from their original (TERM-05).
- **Duplicates (NUM-05).** DuplicateNumberDetector groups by kind, prefix and value.

```swift
public struct DocumentNumber: Hashable, Codable, Sendable {
    public var prefix: String        // "EST", "INV", "FAC"
    public var value: Int            // 42
    public var version: Int          // 1 = original, shown with no label
    public var display: String {     // "INV-0042", "INV-0042 v2"
        let digits = String(format: "%04d", value)   // grows past 9999 naturally
        return version > 1 ? "\(prefix)-\(digits) v\(version)" : "\(prefix)-\(digits)"
    }
}

public enum NumberAllocator {
    /// The first number at or above `start` that is not in `used` (NUM-02).
    /// `used` holds one kind's numbers under one prefix: documents plus retired numbers.
    public static func firstUnused(from start: Int, used: Set<Int>) -> Int
    public static let maxNextNumberDigits = 7
    // Also: padded, digitLimit(saved:), typedNextNumber(_:saved:) (the digits kept and
    // whether one did not fit), parseNextNumber(_:saved:) (NUM-03).
}

/// A number whose last document was removed for good (NUM-06).
public struct RetiredNumber: Hashable, Codable, Sendable { kind, prefix, value }

public enum PrefixIssue { case empty, tooLong, invalidCharacters, digitsTooLong, reserved, sameAsOtherKind, usedByOtherKind }
public enum PrefixValidator {
    public static let reserved = ["DRAFT", "VOID", "PAID"]
    public static let maxDigitsOnlyLength = 4
    public static func typed(_ text: String) -> String              // capitals, A to Z and 0 to 9, six characters
    public static func issue(for:otherKindPrefix:otherKindUsed:) -> PrefixIssue?
    public static func estimatePrefix(current:isDefault:term:invoicePrefix:invoiceUsed:) -> String
}
```

`.tooLong` and `.invalidCharacters` stay as validator cases with their tests; typing can no longer reach them, because `typed` filters first.

**The sheet's evaluation (NUM-07).** `NumberingSheet` (OutLoudDomain, `NumberingSheet.swift`) holds every rule of the numbering sheet, so none lives in the view. It is made from the saved prefix, the saved Next Number and `NumberingFacts` (the other kind's current prefix, every prefix the other kind has used, and this kind's used numbers by prefix). `evaluate(prefixText:nextText:)` returns an `Evaluation`: `prefixIssue`; `nextIssue`, a `NextNumberIssue` (`.empty`, or `.used(number, nextFree:)`, which carries the number for the Use button); `hasChanges`; `preview` and `previewIsSaved`; `note`, a `NumberingNote` (`.lowerThan(number)` or `.skips(count)`); `accepted`; and `canSave`. `savedPreview` is the next number as saved. A field that was not changed is not checked, so an old saved value the rules would now refuse does not block saving the other field. The view calls `evaluate` on every edit; the store calls it again inside the save with fresh facts (section 5.8).

> **TD-03 · Allocate at finalize from the local store; detect, never fix, cross-device duplicates**
>
> **Decision:** The number is computed on the device that finalizes: the first unused number at or above Next Number, from that device's copy of the store (reworded December 18; earlier, one more than the highest number in the store). New versions keep the original number and increase version. If two offline devices finalize the same kind, prefix and number, DuplicateNumberDetector flags both after sync (NUM-05). Nothing renumbers automatically.
>
> **Why:** CloudKit gives no atomic counter without a server, and a server is out of scope. Once a PDF has been shared, its number is part of a business record and must not change silently. Duplicates need two devices finalizing the same document type while both are offline, which is rare for a one-person business.

Next Number is stored in the profile, with the time it last changed. One store function, `NumberingQueries.nextNumber(for:prefix:profile:in:)`, gives the true next number for a kind: the first unused number at or above the saved Next Number, with a given prefix or the saved one. The sheet's preview after a save, the Settings and Numbering rows, the Estimate or Quote screens, Preview and finalize all call it; no view computes a next number itself, and `CompanyProfile.nextNumber(for:)` was removed so the old path cannot be used by accident. After each finalize, Next Number is set to the allocated value plus one and its edit time is stamped. When profiles merge (TD-05 and section 6.4), each Next Number is the one with the later edit time, and the retired numbers are the union.

### 4.9 Describe the job: reading words into lines

The pure value code that turns a description into staged lines: the tidy step, the trained basic reader, the yardstick labeller and the line builder. Capture, the Apple model, storage and failure handling are in section 7.5; verification is in section 4.10; the screens are in section 9.8. This section replaces the fixed-pattern voice phrase parser of versions up to 1.23.

**Core types**

```swift
public struct TidyToken: Sendable {
    public var text: String            // tidied form, e.g. "225"
    public var original: Range<String.Index>   // range in the user's words
    public var kind: Kind              // .number(Decimal), .money(Decimal), .word, .unit(LineUnit), .marker(Marker)
    public var confidence: Double?     // from the recognizer, when available
}

public struct StagedLine: Sendable, Identifiable {
    public var id: UUID
    public var description: String
    public var category: LineCategory
    public var unit: LineUnit
    public var quantity: Decimal?
    public var price: Decimal?
    public var sourceRanges: [Range<String.Index>]   // words this line came from
    public var heardMinutes: Int?
    public var flags: Set<LineFlag>    // see section 4.10
    public var isChecked: Bool
    public var source: ReaderSource    // .rules, .tagger, .appleModel
}
```

`sourceRanges` is what lets Check the Lines highlight the words behind a line, and what the heard check uses.

#### The tidy step

TextTidier turns raw words into a list of TidyTokens that every reader shares. Doing this once, in plain code, means both speech engines, typed text and both readers see the same numbers.

The passes run in this order:

1. **Tokenize** on whitespace and punctuation, keeping each token's range in the original words.
2. **Profanity mask.** Words on a short list are dropped from the tidied text. They never belong in a line, and they can trip the Apple model's safety filter.
3. **Filler.** `um`, `uh`, `like`, `so`, `you know`, `basically`, `and then` at clause starts are marked as filler, not deleted, so highlights still line up.
4. **Trade words.** TradeWords maps what recognizers tend to write to the right term before numbers are read, so `two by four` becomes one item token, not two quantities.
5. **Numbers.** NumberReader converts every number form to a Decimal token (table below).
6. **Money and units.** Dollar words mark the nearest number as money. Unit words and per-unit markers (`an hour`, `a day`, `each`, `apiece`, `a foot`, `per square foot`) become unit tokens.
7. **Markers.** Correction words, total words and refer-back words become marker tokens.

**NumberReader forms**

| Said or written | Read as | Note |
| --- | --- | --- |
| `85`, `$85`, `85 dollars`, `85 bucks` | 85 |  |
| `eighty five`, `eighty-five` | 85 |  |
| `two twenty five` | 225 | Never 2.25 or 220 and 5 |
| `twelve fifty` | 1,250 | Can also mean 12.50, so always marked doubtful |
| `a hundred and fifty`, `one fifty` | 150 |  |
| `eighty five hundred` | 8,500 |  |
| `two grand`, `2k`, `1.5k` | 2,000, 2,000, 1,500 |  |
| `a buck fifty` | 1.50 |  |
| `sixty two fifty` | 62.50 | Two two-digit groups read as dollars and cents; marked doubtful |
| `half an hour`, `an hour and a half`, `a quarter hour`, `three quarters of an hour` | 0.5, 1.5, 0.25, 0.75 |  |
| `45 minutes`, `90 minutes`, `20 minutes` | 0.75, 1.5, 0.333 hr | `heardMinutes` kept for the detail |
| `a dozen`, `a pair`, `a couple`, `a few` | 12, 2, empty, empty | Vague amounts stay empty and marked |
| `two to three`, `2-3` | empty | Ranges stay empty and marked |

Ambiguous forms produce a `doubtful` mark on the token when NumberReader converts them from words, so the verifier flags the line. A price that arrives already in digits, written by the speech engine or typed ($62.50), is taken as written; it is doubtful only through low recognizer confidence or a sound-alike pair (VOICE-31, section 4.10).

**TradeWords**

A table shipped in the app, grown from tester reports. Each row has the forms a recognizer writes and the term to show.

| Recognizer writes | Term |
| --- | --- |
| two by four, 2 by 4, two by fours | 2×4 |
| sheet rock | Sheetrock |
| pecs, pex pipe | PEX |
| row mex, romex | Romex |
| g f c i, gfi | GFCI |
| so fit | soffit |

When DictationTranscriber is the engine, the terms are also passed as contextualStrings (up to about 100 phrases).

**Markers**

| Marker | Words | Effect in the reader |
| --- | --- | --- |
| correction | no wait, actually, I mean, scratch that, make that, sorry | The next value of the same kind replaces the previous one |
| computedTotal | so, that's, which is, comes to (directly after a quantity and price) | Checked against quantity times price, then dropped |
| grandTotal | total, all in, altogether, comes to, all told (not attached to one charge) | Never a line; compared with the sum |
| referBack | of them, of those, same rate, same price, each (after a pause) | Attaches to the previous charge |
| notALine | plus tax, tax, percent off, discount, deposit, paid down | Handled by section 4.9 rules |

#### The basic reader: trained word tagger

TaggedReader is the basic reader. A small trained model labels each word's role, in place of the yardstick's boundary and attachment rules. LineBuilder, the tidy step and the verifier are unchanged, so the model has one narrow job and cannot invent a number.

It runs on every tier, offline, through Apple's Natural Language framework, and ships inside the app. It is the reader from round V1, and it must beat the yardstick and meet the bars on the real test set before outside testers receive it (R7, VOICE-90, VOICE-91).

**Labels**

| Label | Meaning | Example words |
| --- | --- | --- |
| B-ITEM, ITEM | What was done or bought; B- starts a new charge | treads, labor, dumpster |
| QTY | Quantity of the charge | four, six, 35 |
| UNIT | Unit of the quantity | hours, days, sheets, feet |
| PRICE | Rate or total for the charge | 62.50, 85 |
| PER | Per-unit marker | an hour, each, a foot |
| TOTAL | The amount is a total for the charge | total, all together (within a charge) |
| WHO | Who did the work | my helper, the crew |
| BACK | Refers to the previous charge | of them, same rate |
| FIX | Correction marker | no wait, actually |
| SUM | Computed or grand total, not a charge | so 510, comes to 1,200 |
| SKIP | Not part of a line | tax, deposit, customer names, asides |
| O | Filler and connectives | um, and, was, I needed |

The tagger sees tidied tokens, so numbers arrive as one token each and trade words as single terms. That keeps the model small and its vocabulary stable.

**Training and loading**

```swift
// On a Mac, in a training script (Create ML)
let data = try MLDataTable(contentsOf: corpusURL)        // columns: tokens, labels
let (train, validation) = data.randomSplit(by: 0.9, seed: 7)
let tagger = try MLWordTagger(
    trainingData: train, tokenColumn: "tokens", labelColumn: "labels",
    parameters: .init(validationData: validation))
try tagger.write(to: outputURL, metadata: .init(version: "dj-tagger-0.1"))

// In the app
let model = try NLModel(contentsOf: bundledModelURL)
let scheme = NLTagScheme("OutLoudRole")
let nl = NLTagger(tagSchemes: [scheme])
nl.setModels([model], forTagScheme: scheme)
nl.string = tidy.joined
nl.enumerateTags(in: range, unit: .word, scheme: scheme, options: [.omitWhitespace]) { tag, r in
    roles.append((r, tag?.rawValue ?? "O")); return true
}
```

Create ML documents this path: a word tagger is trained from token and label columns, saved as a model file, loaded as an NLModel and attached to an NLTagger ([MLWordTagger](https://developer.apple.com/documentation/createml/mlwordtagger), [NLModel](https://developer.apple.com/documentation/naturallanguage/nlmodel)).

**Guard rails around the model**

- Tokenization must match between training and the app. Training data is produced by the same TextTidier code, compiled for the Mac.
- A PRICE or QTY label on a token that is not a number is ignored.
- If the tagger yields no B-ITEM or PRICE at all for text that contains money tokens, the conversion falls back to the yardstick labeller for that description.
- The model file carries a version, shown in Settings › Describe the job in TestFlight builds. It changes only with an app update.
- Expected size and speed (small file, milliseconds per description) are estimates until the first model is trained.

#### Yardstick labeller: split around the money

MoneyAnchoredReader is rules only. It is not a release candidate: it gives the trained reader a score to beat, drives round V0 while real transcripts are collected, and is the emergency fallback (VOICE-90). Every money amount anchors one charge; the nearest quantity, unit and item words attach to it wherever they were said. It replaces the 12 fixed phrase patterns of the earlier design, which got 2 of 6 natural sentences right in a hand trace.

**Algorithm**

1. **Find anchors.** Every money token is an anchor, after corrections are applied (a corrected value replaces the earlier one and is not an anchor).
2. **Remove totals.** A computedTotal that equals quantity times price of the charge before it is dropped. A grandTotal is set aside for the verifier.
3. **Draw boundaries.** A boundary falls at a sentence end, at `and`, `plus`, `then` or `also` when the words after it contain their own anchor or a quantity with a unit, and between two anchors with no connective.
4. **Attach.** Within each span, attach the unit marker nearest the anchor (rate), the number nearest a unit word or item (quantity), and referBack phrases to the previous span.
5. **Charges without money.** A span with a quantity and a unit or item but no anchor becomes a line with the price empty.
6. **Rate without quantity.** An anchor with a per-unit marker and no quantity becomes a line with the quantity empty.
7. **Leftovers.** Words that fall in no span are not turned into lines. They stay visible, un-highlighted, in What you said.
8. **Build** each span into a StagedLine with LineBuilder.

**LineBuilder rules**

| Field | Rule |
| --- | --- |
| Unit | Per-unit marker if present (hour, day, each, foot, square foot). A money amount with no marker is Flat. Other spoken units (yards, gallons, bags, miles) are Each, with the unit word kept in the description. |
| Quantity | The attached number. With a Flat total, a stated count goes into the description (35 2×4s). |
| Price | The anchor. Never computed, never divided (R4). |
| Category | A rate in hours or days is Labor. Otherwise by keyword: hours, labor, helper, crew, install time give Labor; fee, permit, rental, dump, disposal, mileage, trip, delivery give Other; everything else is Materials. A rate unit beats a keyword. |
| Description | The span's naming words (nouns and their modifiers from NLTagger lexical classes), without filler, numbers or markers, in sentence case, at most 60 characters. |
| Not a line | Tax words are ignored and raise a one-time note that tax is set in Settings. Discount and deposit phrases become a description-only line that starts unchecked. Customer, address and scope remarks are left in What you said. |

**Worked example**

Words: "Treads were 62.50, I needed four of them, and labor was six hours, call it 85 an hour."

| Span | Anchor | Attached | Line |
| --- | --- | --- | --- |
| Treads were 62.50, I needed four of them | 62.50 | four (referBack), item treads | Treads · Materials · Each · 4 × $62.50 |
| labor was six hours, call it 85 an hour | 85, per hour | six hours | Labor · Labor · Hours · 6 × $85.00 |

The reader is deterministic, has no state, and is expected to run in a few milliseconds (to be measured), which is what allows the live tray while talking (VOICE-17) and instant lines at Done Talking.

### 4.10 Describe the job: verification

LineVerifier runs on every set of staged lines, from any reader, before the user sees them. It is the single place that enforces rules R2 to R4.

**Checks, in order**

| Check | Rule | Result when it fails |
| --- | --- | --- |
| Heard | Each quantity and price must equal a number token in the line's source words, or anywhere in the description if the reader gave no source range | The value is cleared; flag `missingPrice`, `missingQuantity` or `missingHours` |
| Range | 0 or more, at most 9 integer and 3 fraction digits (Requirements LINE-10) | The value is cleared and flagged as missing |
| Used once | A number token may supply only one value across all lines, unless it was said twice | The later use is cleared |
| Doubtful hearing | The token is marked doubtful by NumberReader, has low recognizer confidence, or is one of the sound-alike pairs 13/30, 14/40, 15/50, 16/60, 17/70, 18/80, 19/90 | Flag `checkNumber` on that field |
| Reader agreement | Where two readers ran and disagree on a number for the same source words | The basic reader's value is used if it passes Heard; flag `checkNumber` |
| Computed total | A spoken "so 510" that differs from quantity times price | Flag `checkNumber` on the price |
| Grand total | A spoken grand total that differs from the sum of checked lines | A note on Check the Lines: You said the total was $1,200. These lines add to $1,150. |
| Empty | No description and no numbers | The line is removed |

**Flags and how they show**

```swift
public enum LineFlag: Sendable {
    case missingPrice, missingQuantity, missingHours   // red, line starts unchecked (VOICE-03)
    case checkNumber(Field)                             // ochre, line stays checked
    case notALine                                       // discount or deposit: starts unchecked
}
```

- Missing values keep today's behaviour: red detail, a dash for the amount, unchecked.
- `checkNumber` is new: the line stays checked and counted, the doubtful number is underlined in ochre with Check this number under it, and tapping the number opens the number pad on that field.
- Amounts are always recomputed by our code from quantity and price (R3).

**What the verifier cannot catch**

A number that was misheard confidently and is not a sound-alike pair (for example "85" heard as "95") passes every check. Check the Lines, the highlighted words and the grand-total comparison are the remaining defences, and the speech bars in section 14.3 limit how often it happens.

---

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
| setPaidDay(id, to:today:now:) | A paid invoice only. Refuses a day before the issue day or after today (`notAllowed`); writes the paid day; returns a `PaidDayReceipt` with the earlier day | LIFE-11 |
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

## 7. Services

### 7.1 Document layout engine

The preview and the PDF must be identical, and the editor page must show the same content and figures (ENG-03). v1 drew the PDF by hand with Core Text and magic numbers. Out Loud Invoicing uses one layout description for the preview and the PDF, and one DocumentStyle shared with the editor page.

> **TD-08 · One measured layout for the preview and the PDF; a native page for the editor**
>
> **Decision:** DocumentLayoutEngine takes the document content and a TemplateSpec and produces a PageModel: pages, each a list of positioned blocks (text runs, rules, fills, images) with exact frames in points. PDFRendererService draws a PageModel into a PDF with UIGraphicsPDFRenderer, and Preview and every other place a PDF is shown display those rendered bytes. The editor's DocumentPageView does not draw the PageModel. It is a native SwiftUI page that shares DocumentStyle (type, ink, the Stone band), the String Catalog labels, the content order and Domain's Totals with the layout engine, so the two always show the same content and figures. The editor keeps Dynamic Type text and one layout (Description and Amount with a detail line) whichever template is chosen (EDIT-01, golden screens 12 to 14f).
>
> **Why:** Measuring once with the same fonts and widths guarantees that wrapping, pagination and totals match between the preview and the finalized PDF. The editor is an editing surface for a phone, with real text fields and 52 pt targets, and a Letter page scaled down to it would not be usable. Alternatives were weighed: HTML rendered through WebKit gives free layout but makes page numbering, exact measurement and the interactive page hard; SwiftUI ImageRenderer cannot paginate long tables. A small custom engine is the most predictable.

#### Inputs

```swift
struct LayoutInput {
    var kind: DocumentKind
    var number: DocumentNumber?          // nil = provisional "Draft" or preview number
    var provisional: Bool
    var issueDay: CalendarDay            // a calendar day, written by DayWords (DATE-05, DATE-06)
    var dueOrValid: DueLine?             // "Due Mar 16, 2027" / "Due on receipt" / "Valid until"
    var company: CompanySnapshot
    var customer: CustomerBlock          // only non-empty fields
    var sourceEstimate: String?          // "Re: EST-0012"
    var lines: [LineValues]
    var totals: Totals
    var paymentInstructions: String?     // invoices only
    var notes: String?
    var paper: PaperSize                 // letter 612x792, a4 595x842 points
    var locale: Locale                   // labels and formatting
}
```

#### Template specification

Templates are data, not code paths. Fonts are Arimo Regular and Bold, an open-licensed face (SIL Open Font License 1.1, as of the bundled version 1.33; earlier releases were Apache 2.0) close to Helvetica. The two font files are bundled in the app, registered at launch, named in TemplateSpec, and embedded by UIGraphicsPDFRenderer through the attributed strings; the licence notice is shown in Settings › About › Acknowledgements (SET-04). This replaces Helvetica Neue, whose licence for embedding in shared PDFs could not be confirmed (owner decision, December 13). Characters the face lacks fall back to the system's fonts, and the snapshot set includes such names. The values are those in the Styling Guidelines section 10.1: margins 44 pt at the sides, 40 pt top, 36 pt bottom, company name 15 pt Bold, title 22 pt Bold, line text 10.5 pt, small text 9.5 pt, labels 9 pt Bold in normal case with no tracking, band label and total 12 pt Bold, Statement total 26 pt Bold, page number 8 pt; ink #111111, secondary #444444, row hairline #CFCFCF, a 1 pt ink rule under the header and under the table headings, band and Statement block fill #ECEAE6 (Stone) with square corners, and no rule above the totals. These document colors live in a DocumentStyle separate from the app's style tokens, and DocumentPageView (the editor page) uses the same DocumentStyle. A TemplateSpec declares fonts, sizes, colors, margins, the header arrangement (logo left with metadata right, or compact single row; no centered letterhead layout, by product decision), and whether the summary band is shown. Three templates ship: Classic, Compact and Statement (PDF-01). Statement is Classic's spec plus a summary block after the header. Adding a template means adding a TemplateSpec and its snapshot tests.

#### Algorithm

- Measure every text block with NSAttributedString.boundingRect(with:options:[.usesLineFragmentOrigin]) using the template's fonts and the block's width, rounding heights up to whole points.
- The company block prints, only when filled: the name, then up to three lines in a fixed order: the address; phone, email and website (scheme and trailing slash removed) joined by vertical bars; the ID numbers whose number is filled ("Lic. 104-2231"), joined by vertical bars. Empty lines are dropped (PROF-02, PDF-03).
- The document block prints the title in sentence case, the number, the issue date and the DueLine. DueLine.onReceipt renders the String Catalog's "Due on receipt" in the due date's place; Statement's summary block shows it under the amount in place of "by (date)".
- Lay out the header (logo, company block, document block) and the customer block on page one. The total band appends the ISO currency code when the document's currency differs from the region's default currency (MONEY-03). The totals block omits the Subtotal and Tax rows when the document has no tax (EDIT-11).
- Lay out the line table. Each row is description (wrapping in the description column) plus a detail line, with the amount beside the first description line. A row that fits on the current page is never split. A single row taller than a page is split by text lines.
- When a row does not fit, start a new page: draw the continuation header (one 10 pt line: company name at the left; document type and number | job | customer at the right, with a hairline under it; no logo) and repeat the table headings while inside the table (PDF-05).
- Lay out totals, then payment instructions, then notes, keeping the totals block together.
- After all pages are known, add "Page X of Y" footers (PDF-05); the footer holds nothing else.

Text is measured and drawn with the same attributed strings, so measurement cannot disagree with drawing. Emoji, long unbroken words and right-to-left text are part of the snapshot test set.

#### As built in M4

- The engine is `DocumentLayoutEngine().layout(_:template:)` in OutLoudServices/Layout. LayoutInput is plain values (it also carries the term, the logo, the job name, the tax label and rate, the time zone and showsCurrencyCode), so layout runs on any thread. The words come from `Labels`, backed by the package's own String Catalog (PDF-08); the app's catalog does not hold them.
- PageModel holds pages of three kinds of block: text, fill and image. A rule is a thin fill. Every block has a BlockRole (title, lineAmount(3), bandTotal, pageNumber and so on); drawing ignores it, and tests and the thumbnail use it. `PageModel.draw(page:in:)` is the only drawing code.
- The three templates are `TemplateSpec.classic`, `.compact` and `.statement`: a header arrangement (blocks or singleRow), a line table (columns or detailLine) and showsSummaryBlock, over one DocumentStyle. An unknown template ID draws as Classic.
- Header, as on screen 35c: the logo in a fixed 36 pt high area (36 pt wide, or 108 pt for a wide logo), the company name and its lines; at the right the title at 22 pt and Invoice no., Date and Due (or Valid until) as label and value pairs. Items on a company line are joined with vertical bars, and a line that is too long breaks between items, never inside one. Compact's title line reads Invoice INV-0042 at 15 pt.
- Customer and job, as on screen 35c: Billed to (Prepared for on estimates) with the name, address, phone and email, and beside it Job with the job name and Re: EST-0017. A column with nothing in it prints no label. Screens 24c and 28 show an older one-line arrangement; 35c is the one built.
- Line columns widen for long figures, so $999,999,999.99 never wraps into its neighbor. An empty description still takes a row.
- The tax row reads Sales tax (6.625%), and adds on $1,400.00 when only part of the subtotal is taxed (screen 24c, PDF-03).
- The provisional mark (Provisional number, in ochre) is drawn in the space above the header rule, so the preview and the finalized page are the same except for that one block (SEND-01). A draft that cannot be numbered yet prints Draft in the number's place.
- Text taller than a page (a description or notes) is cut at line ends with Core Text and carried over; nothing shorter than a page is ever split. The totals block moves to the next page whole.
- RenderSource(document:profile:plan:provisional:now:calendar:locale:) reads a stored document into a LayoutInput and a TemplateSpec: a draft from the current profile (or from a FinalizePlan), a finished document from what it captured. DocumentRenderer wraps layout, PDF and thumbnail in one call.
- `DocumentStore.read(_:profileDefaults:_:)` runs a closure with the document and the profile on the store's own thread and returns plain values, so pages and thumbnails are never built from models on the main thread.
- Fonts: DocumentFonts registers every font file in the package's Resources once per process. Arimo-Regular.ttf and Arimo-Bold.ttf (version 1.33, from the googlefonts/Arimo repository) are there with their licence, Arimo-OFL.txt, which Settings › About › Acknowledgements must show (SET-04, M8). `Scripts/lint.sh` fails if any of the three is missing, and a test checks that the PDF embeds Arimo and no other face. If the face ever failed to load, pages would fall back to Arial, which has the same letter widths.

### 7.2 PDF rendering

```swift
struct PDFRendererService {
    func render(_ pages: PageModel) -> Data {
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [kCGPDFContextCreator as String: "Out Loud Invoicing"]
        let renderer = UIGraphicsPDFRenderer(bounds: pages.paperRect, format: format)
        return renderer.pdfData { ctx in
            for page in pages.pages {
                ctx.beginPage()
                page.draw(in: ctx.cgContext)        // the only drawing code for document pages
            }
        }
    }
}
```

- Fonts: the template's face (Arimo, bundled; section 7.1) is embedded as a subset by the PDF renderer, so the PDF looks the same on any viewer (PDF-07).
- Colors are fixed per template and never read from the current trait collection, so dark mode cannot affect output.
- The preview renders with provisional: true and the predicted number from `NumberingQueries.nextNumber` (section 4.8); finalize re-runs layout with the real number and renders the stored bytes. The two differ only in the number area (SEND-01).

### 7.3 Thumbnails

> **TD-09 · Stored thumbnails, decoded off the main thread**
>
> **Decision:** At finalize, ThumbnailService renders page one of the PageModel at 2x the row size (116 by 152 points, for a 58 by 76 point thumbnail), so the thumbnail is a true miniature: company header, customer, one row per line, and on finished documents the total band (LIST-03). The paper shadow and the draft dashed outline are drawn by DocumentThumbnailView in SwiftUI, not baked into the image, so they stay crisp and follow the style tokens. The image is stored as a HEIC or JPEG of about 15 KB in thumbnailData. Drafts get the same thumbnail regenerated in the background two seconds after the last change and cached in a local file cache keyed by document ID and modifiedAt (not synced). Rows load thumbnails through ThumbnailCache, which decodes on a background task and keeps an NSCache of decoded images.
>
> **Why:** v1 opened each PDF with PDFKit while drawing the row, which stutters with many documents (LIST-03, PERF-02). Rendering from the PageModel is faster than parsing a PDF.

As built in M4: ThumbnailService draws page one at 116 points wide in the paper's own proportions, at 3x, and stores HEIC (about 15 KB). A draft's is drawn with a paler band. Rows ask `AppModel.thumbnail(for:key:)` in a task after they are drawn; the image is made on the store's thread and kept in an NSCache keyed by the document, its modifiedAt and whether it is a draft. A draft's thumbnail is drawn on demand (a few milliseconds) and kept in memory only: the file cache and the two-second delay above are not built, and are to be added only if profiling in M11 shows a need. PDFPageView (9.6) is built as described and is used by the sample estimate and the stand-in document screen.

### 7.4 Status stamps

StatusStamper (formerly VoidStamper) takes PDF bytes and a stamp, .void, .paid or .draft, and returns new bytes with a large, rotated, semi-transparent VOID (destructive red) or PAID (paid green, same opacity and angle, no date) drawn over each page (PDF-06, PDF-11). The stamp follows the current state: paid invoices get PAID, void ones VOID, everything else none, overdue included (there is no overdue stamp); thumbnails are never stamped. It opens the PDF with PDFKit, draws each page into a new UIGraphicsPDFRenderer context, and draws the stamp on top. The stored bytes are never modified (LIFE-02, PDF-06). Stamped output is produced at share or display time and cached in memory.

As built in M4: StatusStamper reads the pages with Core Graphics (CGPDFDocument) rather than PDFKit, draws each into a new PDF context, so text stays text, and draws the word across the middle at 30 degrees in 22% opacity. Bytes that are not a PDF come back unchanged. `AppModel.pagePDF(for:)` returns the stored bytes, stamped when the invoice is paid or void now, or a draft drawn with its predicted number; nothing is cached yet.

As built for Print (1.55): `ShownPDF.finished(_:)` in OutLoudServices is what Share, Print and the finished document's page all use: the stored bytes, with PAID or VOID by the current state, and an earlier version's bytes untouched (LIFE-09); nil for a draft. A draft never prints (SEND-07); Print Draft and its DRAFT mark were removed in 1.58.

### 7.5 Describe the job: pipeline, capture and storage

Describe the job turns what a user says or types into line items they check before anything is added. The design makes it work on every iPhone and iPad that runs iOS 26, offline, using Apple frameworks only.

The design rests on three choices:

- **Our own reader is the main reader on every device.** Most iPhones in use cannot run Apple Intelligence, so the reader we build is the product. Apple's on-device model is an optional second opinion.
- **No number nobody said.** Every quantity and price on a line must be found in the user's words, whichever reader produced it. Doubtful numbers are marked for the user.
- **Each device gets the best path it supports, with the same screens.** Two speech engines and two readers sit behind one flow, chosen at run time.

**Not verified in code.** Nothing here has been built or measured. API details marked "confirm" must be checked on a device, and every figure marked "estimate" must be measured.

#### Goals and design rules

**Goals**

- Voice works on every device that runs iOS 26, including iPhone 11 and SE 2nd generation.
- Typing always works, with the same reader and the same checks.
- Lines appear within 1 second of Done Talking on every device.
- Nothing the user said is ever lost: not by a crash, a call, a cancel by mistake or a model failure.
- Fully on-device. No audio or text leaves the phone in the App Store build.
- The same words always give the same lines.

**Non-goals for 2.0**

- Filling the customer, address or notes from voice.
- Discount and deposit lines.
- Languages other than English.
- A cloud model, custom adapters for Apple's model, or any third-party speech or language library.
- Spoken commands such as "done".

**Design rules**

| Rule | Meaning |
| --- | --- |
| R1 Our reader first | The basic reader runs on every conversion. Apple's model never runs alone. |
| R2 Numbers must be heard | A quantity or price not found in the words is cleared and the line is marked. |
| R3 Code does the arithmetic | Amounts are always quantity times price computed by our code. |
| R4 Never invent, never divide | No reader may create a price or turn a total into a rate. |
| R5 Silent fallback | When a better path is unavailable, use the next one and say nothing on the working screens. Reasons appear only in Settings. |
| R6 The user decides | Nothing reaches the document until Add n lines. |
| R7 Measured, not assumed | A path is used only where it meets the bars in section 14.3 on real descriptions. |

#### Device tiers: what every device gets

Every device gets voice, the full flow and the same screens. Only the engine behind each step differs, and the app picks it at run time from capability checks, never from a list of model names.

| Tier | Typical devices | Speech engine | Reader | Second opinion |
| --- | --- | --- | --- | --- |
| T1 Older hardware | iPhone 11, 11 Pro, 11 Pro Max, SE 2nd generation, older iPads | DictationTranscriber | Basic reader | None |
| T2 Newer speech, no Apple Intelligence | iPhone 12 to 15 (non-Pro), SE 3rd generation, many iPads | SpeechTranscriber | Basic reader | None |
| T3 Apple Intelligence capable but not usable | iPhone 15 Pro and later with it off, downloading, short of storage, or with mismatched device and Siri languages | SpeechTranscriber | Basic reader | None, silently |
| T4 Apple Intelligence ready | iPhone 15 Pro and later, recent iPads | SpeechTranscriber | Basic reader | Apple model, where it passes section 14.3 for that iOS version |
| T0 No microphone access | Any device with access denied or restricted | None | Basic reader on typed text | As its tier allows |

Device lists are indicative. Apple does not publish which devices support SpeechTranscriber and recommends a run-time check with a fallback ([Apple forum](https://developer.apple.com/forums/thread/802863)). Developers report it unavailable on the iPhone 11 family and SE 2nd generation ([Apple forum](https://developer.apple.com/forums/thread/807739)), and Apple directs older hardware to DictationTranscriber ([Apple forum](https://developer.apple.com/forums/thread/801197)).

**How each limitation is solved**

| Limitation | Affects | Solution |
| --- | --- | --- |
| SpeechTranscriber unavailable | T1 | Use DictationTranscriber, which Apple documents as compatible with older devices. Same screen, no message. |
| No Apple Intelligence | T1, T2 | The basic reader is the main reader and must meet the launch bars alone (sections 4.9 and 14.3). |
| Apple Intelligence off or not ready | T3 | Same as T2. No prompt to turn it on; the state shows in Settings › Describe the job. |
| Apple model changes with iOS | T4 | A per-iOS-version allow switch in code; the model is used only where measured better (section 7.5). |
| Speech model not yet downloaded | All | Download starts when the editor first opens; typing works meanwhile (section 7.5). |
| Offline | All | Every step runs on-device. Only the first speech model download needs a connection. |
| Low memory or thermal pressure | Mostly T1, T2 | The basic reader is small and fast; the second opinion is skipped under pressure (section 7.5). |
| Small screens and largest text | SE models | Layout rules in section 9.8. |
| Microphone denied or restricted | T0 | The sheet opens in typing mode with a link to Settings. |
| Speech the recognizer handles badly | Any | After two rounds with nothing usable, suggest Type Instead once (section 9.8). |

**Capability check**

```swift
enum SpeechEngine { case transcriber, dictation, none }
enum SecondOpinion { case appleModel, none }

struct VoiceCapabilities {
    var speech: SpeechEngine
    var secondOpinion: SecondOpinion

    static func current(locale: Locale) async -> VoiceCapabilities {
        let speech: SpeechEngine
        if AVAudioApplication.shared.recordPermission == .denied {
            speech = .none
        } else if SpeechTranscriber.isAvailable,
                  await SpeechTranscriber.supportedLocale(equivalentTo: locale) != nil {
            speech = .transcriber
        } else if await DictationTranscriber.supportedLocale(equivalentTo: locale) != nil {
            speech = .dictation
        } else {
            speech = .none
        }
        let model: SecondOpinion =
            (SystemLanguageModel.default.availability == .available
             && ModelPolicy.allowedOnThisOS) ? .appleModel : .none
        return VoiceCapabilities(speech: speech, secondOpinion: model)
    }
}
```

The check runs each time the sheet opens and again before each conversion, because availability can change while the sheet is open. Exact method names are to be confirmed against the iOS 26 and iOS 27 SDKs.

#### Architecture

A description passes through six steps. Steps 2, 4 and 5 are our code and identical on every device, which is what makes results predictable and testable.

1. **Hear.** Speech becomes words on-device (section 7.5). Typed text skips this step.
2. **Tidy.** Number forms, money words, trade words, corrections and filler are normalized, keeping a map back to the original words (section 4.9).
3. **Read.** The basic reader turns the tidied words into staged lines (section 4.9). On T4 devices the Apple model also reads them, in the background (section 7.5).
4. **Verify.** Every number is checked against the words, the readers are compared and totals are checked (section 4.10).
5. **Check the Lines.** The user sees, fixes and chooses lines (section 9.8).
6. **Add.** Checked lines are appended to the draft with Undo, as in VOICE-14 and VOICE-19.

**Modules**

| Module | Package | Responsibility |
| --- | --- | --- |
| SpeechCaptureService | OutLoudServices | Engine choice, audio session, asset download, live and final words, stop reasons |
| TranscriptStore | OutLoudServices | Device-only working file for the words; crash recovery |
| TextTidier | OutLoudDomain | NumberReader, money words, TradeWords, corrections, filler; token map |
| LineReader (protocol) | OutLoudDomain | `read(_ tidy: TidyText) -> [StagedLine]` |
| MoneyAnchoredReader | OutLoudDomain | Yardstick labeller: rules only. Used to score the trained reader, in round V0 and as an emergency fallback; not a release candidate |
| TaggedReader | OutLoudServices | The basic reader: trained word tagger plus the same LineBuilder |
| LineBuilder | OutLoudDomain | Assembles lines from labelled tokens; category and description rules |
| ModelReader | OutLoudServices | Apple model through guided generation |
| LineVerifier | OutLoudDomain | Heard check, reader comparison, total check, flags |
| VoiceModel | App | Sheet state, rounds, timers, Undo snapshot |
| VoiceSheet, CheckLinesView | App | SwiftUI screens |

Everything in OutLoudDomain is pure Swift value code with no framework imports, so it runs in unit tests on a Mac without a device.

#### Speech capture

SpeechCaptureService runs the iOS 26 SpeechAnalyzer with one of two transcriber modules, chosen by the capability check in section 7.5. Both stream words on-device from AVAudioEngine microphone buffers.

**Engines**

|  | SpeechTranscriber | DictationTranscriber |
| --- | --- | --- |
| Used on | T2, T3, T4 | T1, and any device where SpeechTranscriber reports unavailable for the locale |
| Strength | Apple's newer long-form model | Runs on older hardware; same models as system dictation |
| Vocabulary hints | Not documented; developers report no effect | Documented through AnalysisContext.contextualStrings |
| Live words | Volatile and final results | Volatile and final results (confirm options) |

Both publish the same `CaptureEvent` stream to VoiceModel (`.volatile(text)`, `.final(text, tokens)`, `.level(Float)`, `.stopped(StopReason)`), so nothing above this service knows which engine ran.

Whether newer phones should also use DictationTranscriber, to gain vocabulary hints, is decided by measurement in the first voice round: both engines transcribe the same trade-word recordings and the better one per tier is kept.

**Assets**

- The speech model is a system asset fetched through AssetInventory. The app requests it the first time an editor opens, not when the button is tapped.
- While it downloads, the sheet shows Getting voice ready with progress, and Type Instead works.
- Offline or out of storage: one line stating the reason, with Type Instead. The request is retried the next time the editor opens.
- Locale: the device's English region through `supportedLocale(equivalentTo:)`. Supported at launch: en-US, en-CA, en-GB, en-AU, en-IN. Any other language opens typing.

**Audio session**

- Category `.record`, activated when listening starts and deactivated as soon as it stops, with other audio notified to resume.
- Mode: `.measurement` and voice processing on the input node are both tested against the noise recordings; the better one per engine is kept. This is not assumed.
- Input: whatever route iOS has selected, including AirPods, wired headsets and CarPlay.
- On a route change, capture restarts on the new input and keeps every word. If it cannot restart, it stops with `.microphoneTaken`.
- A light haptic marks start and stop. No sounds.

**Stop reasons**

`done`, `timeLimit` (3 minutes per round, countdown from 2:30), `call`, `background`, `microphoneTaken`, `failed`. Every reason except `done` opens Check the Lines with the words so far and a one-line note, as VOICE-02 defines.

**Signal checks**

- **Silence:** SpeechDetector (or the level meter if unavailable) reports no speech for 10 seconds. The screen shows Didn't catch anything yet and keeps listening.
- **Too noisy or too quiet:** the input level stays outside a usable band for 5 seconds. The screen shows Hard to hear you. Move the phone closer, or type instead.
- **Nothing at Done Talking:** Didn't catch anything, with Try Again and Type Instead. Check the Lines never opens empty.

**Confidence**

The transcriber is asked for per-run confidence where the engine offers it (confirm the attribute option on each engine). Confidence is stored on each TidyToken and used only by the verifier, to mark doubtful numbers. If an engine offers none, the sound-alike rule in section 4.10 still applies.

**Saving words while listening**

Every 3 seconds, and on every final result, the words so far are written to TranscriptStore (section 7.5). Audio is never written anywhere.

#### Apple model as a checked second opinion

On T4 devices, ModelReader also reads the description with Apple's on-device model through guided generation. Its lines are shown only if they pass every check in section 4.10 and the model is allowed for the running iOS version.

**Why it is not the main reader**

- It is unavailable on most devices.
- It changes with each iOS release, and it cannot be tuned: Apple has ended custom adapters from OS 27 ([Apple forum](https://developer.apple.com/forums/thread/831314)).
- Its safety filter can refuse ordinary job descriptions.
- Whether it reads better than our reader has never been measured.

**Flow**

1. At Done Talking, the basic reader's lines open Check the Lines at once.
2. If `VoiceCapabilities.secondOpinion == .appleModel`, ModelReader starts with a 5-second limit.
3. Its lines go through LineVerifier. Lines with a number that was not heard are corrected from the basic reader or cleared.
4. If the verified model lines differ from the basic lines, and the user has not yet touched Check the Lines, the list is replaced in one step with a quiet Lines updated note.
5. On timeout, refusal, error, memory or thermal pressure, or once the user has interacted, the result is dropped silently.

**Schema and session**

The model is asked for a typed result through guided generation, never free text:

```swift
@Generable struct GenItems { var items: [GenItem] }

@Generable struct GenItem {
    var description: String
    var category: GenCategory     // labor, materials, other
    var unit: GenUnit             // hours, days, each, feet, squareFeet, flat
    var quantity: Decimal?        // a number, never text; nil when not said
    var price: Decimal?           // a number, never text; nil when not said
}
```

The M1 spike read the SDK: the macro is @Generable with @Guide, and Decimal is allowed directly (section 18.3). Around that schema:

- **Input is the tidied text**, so the model sees `225`, not `two twenty five`, and no profanity.
- **Guardrails:** use the setting intended for transforming the user's own text if the SDK offers it (confirm), and treat `guardrailViolation` as a silent drop.
- **Determinism:** the most deterministic sampling option, a fresh session per conversion, no shared history.
- **Budget:** the context limit is read from the system at run time. Reports give about 4,096 tokens on iOS 26 and more on some iOS 27 hardware ([write-up](https://deployedwork.com/writing/apple-foundation-models-primer)). Instructions and examples are held under 800 tokens (estimate). If the text will not fit, it is split at the basic reader's charge boundaries and converted in pieces.
- **Prewarm** when the sheet opens (VOICE-16).

**Per-iOS policy**

```swift
enum ModelPolicy {
    /// Set from test-set results for each iOS version. Not a user setting.
    static let allowed: [OperatingSystemVersion: Bool] = [/* 26.x: ..., 27.x: ... */]
    static var allowedOnThisOS: Bool { /* lookup; unknown versions default to false */ }
}
```

An iOS version the app has not been tested on defaults to off, so a model change in a new iOS release cannot make results worse before it is measured.

#### Data, storage and privacy

No audio is stored, and the user's words never leave the device in the App Store build. The words are kept in a device-only file, not in the synced document.

**What is stored where**

| Data | Where | Lifetime | Synced |
| --- | --- | --- | --- |
| Audio | Memory buffers only | While listening | No |
| Words (raw and tidied), staged lines and checks | TranscriptStore: one file per draft in Application Support, complete file protection, excluded from backup | Until lines are added and the Undo message ends, or the user discards | No |
| Undo snapshot | Memory | About 5 seconds after Add n lines | No |
| Added lines, with the from-description marker | The draft, as today | With the document | Yes |
| Tagger model, TradeWords, profanity list | App bundle | App version | Not applicable |

The words are never a property of Document: a synced draft could carry them to the user's other devices (PRIV-03).

**TranscriptStore**

- Written every 3 seconds while listening and on every state change in checking.
- Read when a draft opens. If a file exists, the editor offers Pick up where you left off.
- Deleted when lines are added and Undo expires, on Discard, when the draft is deleted or finalized, and for any file older than 7 days.
- If the draft is finalized or deleted on another device while the sheet is open, the staged lines stay on screen with a note, and can be added to a new document.

**Logging**

Words and line text are never logged. Logs carry counts, durations, engine, reader and error kinds only, with `OSLog` privacy set to private for anything else. A unit test fails the build if TidyText or StagedLine text reaches the logger.

**Permissions and disclosures**

- Microphone purpose text: Out Loud Invoicing listens only while you describe a job, to turn what you say into line items. Audio isn't saved or sent anywhere.
- Whether the on-device engines also trigger the speech recognition permission prompt is to be confirmed on a clean device on each tier. If they do, its text matches.
- App Store privacy label: no data collected. The microphone purpose text is in Info.plist; the privacy manifest lists required-reason APIs only (section 15.3).

**TestFlight-only sharing**

Send This Description appears at the bottom of Check the Lines in TestFlight builds only and is compiled out of the App Store build. Each tap is an explicit choice: it opens a mail composer (or the share sheet when Mail is not set up) addressed to the team's mailbox, which the owner names before round V0, with the words, the lines the reader produced, the lines after the tester's changes, the engine, the reader, its version and the device model. Nothing is sent automatically.

#### Failure handling

Every failure keeps the user's words and leaves a way forward. Messages appear only when the user must do something.

| Situation | What the app does | What the user sees |
| --- | --- | --- |
| Microphone denied or restricted | Opens in typing | Text box, with a link to Settings |
| SpeechTranscriber unavailable | Uses DictationTranscriber | Nothing |
| Both engines unavailable for the language | Opens in typing | This language isn't supported for voice yet. You can type instead. |
| Speech model downloading | Waits; typing available | Getting voice ready, with progress |
| Download failed, offline or no storage | Retries next time | One line with the reason, and Type Instead |
| Silence for 10 seconds | Keeps listening | Didn't catch anything yet |
| Level unusable for 5 seconds | Keeps listening | Hard to hear you. Move the phone closer, or type instead. |
| Done Talking with no words | Stays on the sheet | Didn't catch anything, with Try Again and Type Instead |
| Call, background, microphone taken | Stops; keeps words | Check the Lines with the VOICE-02 note and Talk more |
| Route change (AirPods removed) | Restarts capture on the new input | Nothing, unless restart fails |
| 3-minute limit | Stops at 3:00 | Countdown from 2:30, then Check the Lines |
| App killed or crashed | Words restored from TranscriptStore | Pick up where you left off |
| Tagger fails to load or returns nothing usable | Uses the yardstick labeller | Nothing |
| Basic reader finds no charges | No lines staged | The words pinned in the editor as a reference card (VOICE-15) |
| Apple model off, downloading, ineligible, not allowed for this iOS | Second opinion skipped | Nothing; the state is in Settings |
| Apple model timeout, refusal, context overflow or error | Result dropped | Nothing |
| Low memory or serious thermal state | Second opinion skipped | Nothing |
| Number not heard | Value cleared | Red missing-value detail; line unchecked |
| Doubtful number | Flagged | Check this number in ochre |
| Spoken total differs from the lines | Noted | You said the total was X. These lines add to Y. |
| Draft finalized or deleted elsewhere | Staged lines kept on screen | A note, with the option to add them to a new document |
| Cancel or swipe-down with lines staged | Asks once | Discard n lines? |

These replace the model error messages of the earlier design ("That's a lot at once", "Try rewording"), which ask the user to work around a limitation they did not cause.

### 7.6 Logo processing

LogoCropperView presents the chosen image in a fixed frame (square, or 3:1 wide), initially aspect-fitted inside it; Fit restores that state. The user pans and pinches; the view tracks a normalized crop rectangle. For VoiceOver the image is an accessibilityAdjustableAction element (increment and decrement zoom) with accessibilityActions to move it, so no gesture is required (PROF-04). Importers accept .jpeg, .png, .heic and .pdf; a PDF's first page is rendered with PDFKit to an image at 1000 px on its long side before cropping; anything else fails with ERR-04. LogoProcessor then:

- Loads the original through Core Transferable from PhotosPicker or a file importer, using CGImageSource to downsample very large images without loading full resolution into memory.
- Crops to the selected rectangle and scales so the long side is at most 1000 pixels. Areas of the frame not covered by the image are transparent; if any exist, the result is encoded as PNG.
- Encodes as PNG when the source has an alpha channel, otherwise JPEG starting at quality 0.85 and stepping down until the result is under 300 KB (PROF-04).
- Stores the bytes and shape in CompanyProfile. Templates draw the logo at a fixed height of 36 pt, so its width follows the shape (36 pt Square, 108 pt Wide); the company block is always drawn beside it (PROF-04). Finalized documents keep their own copy inside companySnapshotData, so a later logo change never affects them (PROF-05).

As built in M8: the cropper is `LogoCropView`, a full-screen cover that is dark by its own environment, not by a preferred color scheme (which would stay on Settings after it closes). It tracks a `LogoPlacement` (zoom, and the offset of the image's middle as fractions of the frame) in place of a crop rectangle; `LogoPlacement.imageRect(imageSize:in:)` is the one rule both the cropper (in points) and `LogoProcessor.cropped` (in pixels) draw with, so the saved file is what the frame showed. Zoom runs from 0.5 to 6 and a quarter of the frame always stays over the image. `LogoProcessor.load` reads JPEG, PNG and HEIC through CGImageSource at no more than 2000 pixels and draws a PDF's first page with Core Graphics (not PDFKit) at 1000 pixels; anything else throws `unreadable` (ERR-04). The file importer allows any image type and PDF, so an SVG can be chosen and gets the ERR-04 message instead of being greyed out. The result is JPEG only when the image covers the whole frame and has no alpha; if a file is still over 300 KB at the lowest quality, or as PNG, the pixel size steps down by a fifth until it fits. A picture more than twice as wide as it is tall opens in the Wide frame. Change Logo is a menu: Photos and Files under Choose New Logo, then Remove Logo. The editor page now draws the logo above the company name, 36 pt high.

### 7.7 Address completion

AddressCompleter wraps MKLocalSearchCompleter with resultTypes = .address and a region biased to the device's current region (no location permission is requested). Suggestions appear under the Address field as the user types; choosing one resolves it with MKLocalSearch and fills the formatted address (EDIT-05). Free text is always accepted. Before Apple's results, AddressCompleter lists distinct address values from non-deleted documents that contain the typed text (case- and accent-insensitive, the same matching as search), most recently modified first, at most three. If MKLocalSearchCompleter fails or there is no network, only these local matches show and the failure is not surfaced.

Company (PROF-02, December 18): `CompanyProfileView` keeps its own `AddressCompleter` and lists only Apple's suggestions, as rows in the contact section under the Address field while it has focus; choosing one fills the field and clears the list. The company phone uses the page's `PhoneField` (UIKit, reshaped on every key) with `PhoneFormatter` for the device region, and the contact section's footer shows Check this email from `EmailCheck`. `PhoneFormatter` treats up to six digits past a full North American number as the extension and writes it as ext. 12; it reads its own ext. marker back so typing can continue.

As built in M5: the user's own addresses come from `DocumentStore.addressSuggestions(matching:excluding:)`; AddressCompleter (OutLoudServices) only wraps Apple's completer and starts at three typed characters. Choosing a suggestion fills its title and subtitle as shown ("803 Sorrel Ct, Brindle Falls") and does not call MKLocalSearch, so no second request is made and nothing but what the user saw is filled in. No region is set on the completer; MapKit biases results by itself. The list shows four suggestions at most, so it stays above the keyboard. Whether to resolve the full postal address is open (Steps still to do, round 5). Before typing (1.69), `DocumentStore.addressUses(excluding:)` reads the addresses on the user's documents with their customers and dates, and `RecentAddresses.ranked(_:customer:)` (OutLoudDomain) orders them: this customer's last address first, then the others by recent use, three at most. The editor loads them when the empty field takes the cursor; nothing goes to AddressCompleter until something is typed (PRIV-01).

### 7.8 Export

```swift
struct ExportService {
    func export(range: DateInterval, kinds: Set<DocumentKind>) async throws -> URL {
        // 1. Fetch finalized, non-replaced, non-deleted documents whose issue day is in range
        //    (inclusive; the stored calendar day, no time zone), sorted by issue day then number (background context).
        // 2. Write each PDF (void ones stamped VOID and paid ones PAID, PDF-06 and PDF-11) into a temp folder using FileNamer; on a name
        //    collision append " (2)", " (3)" before the extension. Report progress; honor cancellation.
        // 3. Write "<folder name>.csv" with CSVWriter (RFC 4180 quoting, UTF-8 with BOM for Excel),
        //    one row per exported document in the same order.
        // 4. Save to Files: hand the folder to UIDocumentPickerViewController(forExporting:)
        //    (or SwiftUI fileExporter with a directory FileWrapper), so it is written unzipped.
        // 5. Share as zip: zip the folder with NSFileCoordinator(.forUploading), which produces
        //    a .zip of a directory with no third-party code, and pass the zip URL to the share sheet.
        // 6. Delete temp files afterwards, including after cancel or failure; nothing partial is
        //    handed to the picker or share sheet. An empty selection throws .nothingToExport (EXP-01).
        // 7. On completion only (the picker wrote the folder, or the share sheet reports the zip
        //    was shared), set UserDefaults "lastExportDate"; a device setting, never synced (EXP-01).
    }
}
```

CSV columns follow EXP-02 exactly. Dates are ISO 8601 (yyyy-MM-dd); amounts use a dot decimal and no grouping, regardless of the device locale, so spreadsheets read them as numbers.

Export by date range inherits calendar days (DATE-05; December 18): the range is compared with each document's stored issue day, so the same documents are exported whatever the device's time zone. The `DateInterval` in the sketch above becomes a pair of days when export is built (M9). Rates in the CSV use `RateFormatter`'s rule for decimals (4.1).

### 7.9 File naming

FileNamer builds names from the number display (with its version label) and the customer name, never the kind, and uses the number alone when there is no customer. It replaces "&" with "and", keeps Unicode letters (CharacterSet.letters, so accented names survive) and digits, spaces, dots, hyphens and underscores, removes every other character, collapses repeated spaces and trims to 80 characters (SEND-05). Example: INV-0042 v2 OBrien and Sons.pdf.

As built in M6: FileNamer is in OutLoudDomain (`FileNamer.pdfName(number:customer:)`), because it is a pure rule. The file is written to `tmp/Shared PDFs/<a new folder per share>/<name>`, so two shares of the same document never collide and the name the recipient sees is exactly FileNamer's.

---

## 8. Concurrency model

| Context | Isolation | Used for |
| --- | --- | --- |
| Views, view models, Router | @MainActor | All UI state; the main ModelContext for @Query and simple edits |
| DocumentStore | @ModelActor (background) | Finalize, convert, duplicate, newVersion, purge, duplicate detection |
| Layout, rendering, thumbnails | Nonisolated async functions on value types | CPU work off the main thread; inputs and outputs are Sendable |
| SpeechCaptureService | Own actor | Audio engine and analyzer lifetime |
| ModelReader | @MainActor class with async calls and a timeout | Session ownership; model work runs inside the framework |
| TaggedReader | Nonisolated; called off the main actor | NLTagger over a short string; milliseconds |

- Persistent models never cross actors. Code passes PersistentIdentifier between actors and re-fetches on the other side.
- Domain types are Sendable structs and enums, so they move freely between actors.
- Long work checks Task.isCancelled; leaving a screen cancels its tasks (for example, a draft thumbnail render).
- After DocumentStore saves on its background context, the main context picks up changes automatically through the shared container.

---

## 9. Features layer

### 9.1 App structure

```swift
@main
struct OutLoudApp: App {
    @State private var appModel = AppModel()          // container, services, sync monitor
    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appModel)
                .modelContainer(appModel.container)
        }
        .commands { OutLoudCommands() }               // ADAPT-04 keyboard shortcuts
    }
}
```

AppModel creates the container once, starts the purge job and the remote-change coordinator, and holds service instances. Views receive services through the environment, which keeps them replaceable in tests and previews.

### 9.2 Navigation

> **TD-10 · NavigationSplitView with a Router**
>
> **Decision:** RootView is a two-column NavigationSplitView: the document list in the sidebar column and the selected document in the detail column. On compact width it collapses to a stack automatically. A main-actor Router holds the selection and the detail path; every navigation happens by changing Router state.
>
> **Why:** This gives iPhone, iPad and both iPhone Duo postures from one structure (ADAPT-01, ADAPT-02), and one owner for navigation (ENG-04).

```swift
@Observable @MainActor
final class Router {
    var selection: PersistentIdentifier?       // selected document
    var detailPath: [DetailRoute] = []         // .preview, .previousVersions, ...
    var sheet: SheetRoute?                     // .newDocument, .estimatePicker, .settings, .voice
    func open(_ id: PersistentIdentifier) { selection = id; detailPath = [] }
}
```

As built in M5: the Router holds `pushed: DetailStep?` (today only `.preview(id)`) instead of a detail path, and the detail column presents it with `navigationDestination(item:)`. A path bound to the detail column's NavigationStack crashed inside SwiftUI when the split view was collapsed to one column on iPhone. One step is all the app needs before M6; if Previous Versions needs a second level, it is added as another case. Changing the selection clears the step.

As built in M6: `DetailStep` has `.preview(id)` and `.previousVersions(id)`. An earlier version opened from Previous Versions is a second level, `Router.earlierVersion`, presented by that screen's own `navigationDestination(item:)`; it is cleared when the step is. `SheetRoute` gains `.settings`, and `.chooseEstimate` (the picker reopened by Undo after an invoice from a draft estimate). The finalized card's document is `Router.finalizedCard`, set only by `Router.showFinalized(_:)` and cleared by the navigation that leaves the screen (a new selection or a pushed step) and by a finished share, so no view has to tidy it up when it disappears (SEND-09). Opening a document and pushing Preview in the same update does not push while one column shows, because the detail column's destination does not exist yet. So `Router.openPreview(of:)` (Finalize in a draft's row menu, SEND-01) selects the draft and keeps the Preview it wants; DocumentDetailView's onAppear takes it and pushes Preview on the next turn of the run loop. It arrives inside the same slide, with the editor beneath and no wait (December 16, replacing a 600 ms sleep). A screen recording on iPhone still shows the editor for about 0.1 s before Preview covers it; pushing with animations off in the same onAppear lost Preview's title.

Scene state (selected document, open line, scroll anchor) is saved with @SceneStorage so folding, rotating or Stage Manager resizing restores the same place (ADAPT-03).

**iPhone Duo (ADAPT-01 to ADAPT-05).** The app adds no iPhone Duo code path. It follows Apple's guides (Designing for iPhone Duo in the Human Interface Guidelines; Preparing your app for iPhone Duo), and the points below are what that means for this app. Check both guides again before M10, because they are new and may change.

- Layout reads horizontalSizeClass, verticalSizeClass, safe areas and container size only. It never reads the interface idiom, the interface orientation or screen bounds.
- Opening, closing or half folding the device arrives as a size-class and trait change in the running scene, not a scene disconnect. State therefore survives without extra work, and @SceneStorage remains the backstop.
- Vertical bars are the system's job. On the outer display, and for the detail column on the inner display held wide, iOS presents the toolbar down the side. All toolbar content is declared with .toolbar on the NavigationSplitView and NavigationStack columns, never drawn as a custom bar. Sidebar and inspector bars stay horizontal; so do centered sheets.
- Every ToolbarItem uses a Label with a title and a system image. Items are grouped with ToolbarItemGroup and semantic placements (.cancellationAction, .topBarPinnedTrailing for Done). Share has a higher visibility priority than More, so it is the last to move into the overflow menu. The system overflow menu is used; the app does not draw its own.
- Sheets whose bar holds only text buttons (Cancel, Done, Add Line) keep a horizontal bar on the outer display with .toolbarVerticalBehavior. The editor's Describe the Job and Preview buttons, and Preview's Finalize, are content pinned with `safeAreaBar` (December 18, in place of safeAreaInset with a background and divider), not toolbar items, so they keep their size, stay horizontal in every pose and sit at the bottom of the document pane on iPad as on iPhone (VOICE-01). As `ToolbarItem`s in `.bottomBar` they were built and turned down the same day: iOS drew them too small. New on Documents is a toolbar item (9.3); the search field is the system's (.searchable) and goes wherever iOS places it.
- The fold: NavigationSplitView and system sheets, alerts and menus avoid the folding region automatically. The only custom-drawn surface wide enough to cross it is the page in Preview; PreviewView reads GeometryProxy.reservedRegions and keeps the page within one side when the fold is active. ArrangementView is not needed in 2.0.
- Split View multitasking on the inner display gives the app a narrower window; it then shows the compact or regular layout by size class like any other resize, and respects the safe area on both edges.
- These APIs (toolbarVerticalBehavior, reservedRegions, visibilityPriority) are iOS 27 and are wrapped in availability checks; on iOS 26 the modifiers are skipped.

### 9.3 Document list

- List order (LIST-09): EditorView sets lastActivityAt once on disappear when the draft changed during the session (EDIT-14 change tracking), so autosave never reorders the list. Undo writes back the saved lastActivityAt. Synced changes carry the sender's lastActivityAt; when an import would reorder rows while a touch or scroll is in progress on the list, DocumentListView holds the previous order and applies the new one with a short animation once the gesture ends (no animation with Reduce Motion). The list never changes its scroll position for a reorder.
- DocumentListView uses @Query with the descriptor from section 5.7; filter and search text live in the view model; the filter is stored in @AppStorage (LIST-07).
- The Owed to you header runs a separate lightweight query for unpaid invoices and sums their stored totalAmount (LIST-06). It is the list's first scrolling section; an onScrollGeometryChange observer sets a collapsed flag once it scrolls under the bar, and a toolbar principal item then shows Documents with the small Owed to you line. No custom navigation bar is drawn. Totals are grouped by currencyCode and never converted; the main group is the profile currency if non-empty, otherwise the group with the most invoices (ties by larger total). Other groups render behind a +n currency button that expands in place; the expanded state is view-local and resets when the list reappears (LIST-06). DocumentRow wraps the name and amount in ViewThatFits: the preferred layout puts the amount at the right; the fallback stacks it under the name, so names are never truncated to make room for the amount (LIST-02).
- Document rows are separate cards: the list uses a LazyVStack(spacing: 6) inside a ScrollView (or List with .listRowSeparator(.hidden), .listRowBackground of a 12 pt rounded white shape and 3 pt vertical row insets), never the default divided style. Document rows have no swipe actions in 2.0 (LIST-10).
- DocumentRowView receives a small RowSnapshot (title, number, customer, job line, total, DisplayStatus, has PDF) computed once per row update, and a thumbnail from ThumbnailCache. It does no I/O.
- Mark Paid in an unpaid row's context menu, and Mark Unpaid in a paid row's (after Share), call DocumentStore.transition; the status line changes in place (no animated totals). There is no Mark Paid button on the row in 2.0 (LIST-05). After the transition, DocumentListView (or IssuedDocumentView) shows a five-second Undo toast (the same toast component as VOICE-19): "INV-0042 marked paid" or "INV-0041 marked unpaid". Undo applies the reverse transition and restores the previous paid date. The toast posts AccessibilityNotification.Announcement ("INV-0041 marked unpaid. Undo available") and exposes Undo as an accessibility action while visible.
- Row context menus are built from StateMachine.canApply for the row's state.
- Search uses the system .searchable modifier; the query is debounced by 150 ms for very large stores only.
- Tapping the Owed to you total or count line sets filter = .invoices and an owedOnly flag in the view model (not @AppStorage): the query adds state in [unpaid, overdue] and sorts by due date ascending, and a Showing n unpaid · Show All row heads the list. Show All, a second tap, or any filter change clears it (LIST-06).
- Keyboard commands are SwiftUI .keyboardShortcut on the matching buttons, so they appear in the hold-Command menu: ⌘N New, ⌘F search, ⌘P Print, ⇧⌘P Preview, ⇧⌘S Share, ⇧⌘D Describe the job, ⌘D Duplicate the selected row (ADAPT-04). As built for Print (1.55): ⌘P and ⇧⌘P are `PrintCommands`, a `CommandGroup(replacing: .printItem)` on the app's scene, because the Print they run lives in menus that are closed when the keys are pressed. The editor publishes a `DocumentCommands` value with `focusedSceneValue(\.documentCommands, …)` holding only its Preview action for ⇧⌘P; a draft never prints, so ⌘P is dimmed in the editor, and Preview publishes nothing. A finished document's screen publishes nothing, because a focused value there sent an earlier version opened over it (LIFE-09) back to the current version; instead `PrintCommands` asks the Router: an open earlier version, or a selected document with nothing pushed, is printed. `printDocument` ignores a draft. Elsewhere the commands are dimmed. ⌘S, Save to Files, is in the same `PrintCommands` (a `CommandGroup(replacing: .saveItem)`) and follows the same rule; unlike ⌘P it does not depend on `canPrint` (SEND-15). Only ⌘N, ⌘P, ⌘S and ⇧⌘P exist in code so far.
- At regular width, the New sheet and VoiceSheet use .presentationSizing(.form); Preview is pushed in the detail column's NavigationStack in place of the document; Settings is pushed in the list's column, not a sheet (owner's decision, December 14; section 9.9) (ADAPT-02).
- View Sample Estimate (SAMPLE-01) builds the sample job from a bundled fixture in an in-memory value, renders it through the same layout engine and shows it read-only. It never touches the store, so it cannot sync or consume a number. The same fixture feeds UI tests and App Store screenshots. As built in testing remediation (1.43): `SampleJob` takes a `kind`; as an invoice it is INV-0017, due 15 days after its date, with the same lines and total. `SampleDocumentView(kind:)` replaces SampleEstimateView and `SheetRoute.sample(DocumentKind)` replaces `.sampleEstimate`. Every empty state but Estimates opens the invoice (December 14); Settings has no sample row (December 15), so `SheetRoute.sample` takes only the kind and the sample always has its start button.

As built in M3:

- Router holds `selection: DetailRoute?` (`.document(UUID)` or `.newDocument(DocumentKind)`, by document id, not PersistentIdentifier, so a route survives the store being rebuilt) and `sheet: SheetRoute?`. The detail path arrives with the screens that push (M4 to M6).
- The rows are a `List(selection:)` bound to the router, styled as separate cards (the second option above). A plain ScrollView does not push the detail column when the split view is collapsed on iPhone; a List with selection does.
- Search is `.searchable`, and New is a prominent button, both in the system bottom bar (`DefaultToolbarItem(kind: .search, placement: .bottomBar)`, a spacer, then New). This is how iOS 26 puts a search field and an action side by side, and it matches screen 05. It replaces the safeAreaInset planned in 9.2 for New; check on iPhone Duo in M10 that New stays readable when the bar moves to the side. New uses `.glassProminent` through `barMainAction()` (10.3; December 18, in place of `.borderedProminent`). The list has `.scrollEdgeEffectStyle(.hard, for: .bottom)`, so the bar sits on a plain band and the system's search field does not read as white on the page (LIST-08, VIS-04). An app-drawn capsule in the bottom bar that set `searchable`'s `isPresented` was built first and dropped: without `DefaultToolbarItem(kind: .search, placement: .bottomBar)` iOS presents the search field in the navigation bar, not above the keyboard, and a toolbar item with a flexible width was not drawn at all, so the capsule needed a fixed width.
- The folded header is `navigationSubtitle`, set when the Owed to you header has scrolled away (onScrollGeometryChange). No principal toolbar item is needed.
- The title is `navigationTitle("Documents")` with `.navigationBarTitleDisplayMode(.large)` (LIST-06, LIST-07; December 18, second part; before that it was inline and named the filter). `ListFilter.title(owedOnly:)`, a `ListTitle` value in OutLoudPersistence next to the filter, still names each filter, so the choice is tested without a view; the words, with Estimates or Quotes from DocumentTerm, are the app's (`ListTitle.words(_:)`), because the String Catalog lives in the app. They are used for the title menu's items and for the scrolled subtitle, which `foldedSummary` builds as a `Text` (the filter's name unless it is All, then what is owed, with only the overdue count in `Palette.overdue`) and `navigationSubtitle` shows while `headerIsOffScreen`. `toolbarTitleMenu` holds a Picker over the same filter binding as the segmented control, checked by `ListFilter.checked(owedOnly:)`, so the two controls are one state. `OwedHeader` keeps the owed block; its total is `.title` semibold again. Pushed screens keep iOS's own back button, which names the title it goes back to.
- The Top bubble (LIST-13) is `TopBubbleButton`, an overlay at the bottom of the List, so it sits above the bottom bar in whatever column holds the list; it uses the system `.glass` button style. The list's scroll phase becomes `TopBubble.Motion` (idle is resting; tracking and interacting are touched; the rest is moving), and the tracker runs the `idleSeconds` wait only while `waitsToHide`, so coasting never counts and a finger holds the bubble. Whether it shows is decided by `TopBubble` in OutLoudDomain, a value type with no UI that is fed the list's offset (`onScrollGeometryChange`, points from the top) and where its last screenful starts, so the bounce back from the end is ignored and answers from the rest of the screen's state passed in when asked (list on screen, toast, search focused, VoiceOver), so every rule has a Swift Testing test. `TopBubbleTracker` holds it and publishes only revealed and folded, so the list is not redrawn on every frame of a scroll; `onScrollPhaseChange` starts the 3-second rest timer when the list goes idle. "On screen" is the list's own onAppear and onDisappear with no sheet up; the keyboard is `searchFocused`. A tap marks the rules as waiting for the top, so the scroll it starts doesn't bring the bubble back. Tapping goes through `ListScroller`, which holds the UIScrollView behind the List (found by `ScrollViewFinder`, an empty UIView behind the first row that walks up its superviews) and sets its content offset to the top, animated unless Reduce Motion is on, after first setting the offset where it is so a list still coasting from a flick stops. This UIKit step is there because SwiftUI's `ScrollViewProxy.scrollTo` is ignored while the list is decelerating (found in testing: the first tap did nothing) and `ScrollPosition.scrollTo(edge:)` has no effect on a List. If the scroll view is not found, it falls back to `scrollTo` on the first row. The large title opening as the list nears the top can end the animation a little short; 450 ms after the tap `settleAtTop()` covers whatever is left, unless the user has taken hold of the list. Its accessibility label is Scroll to top, with Top and Scroll to top as input labels for Voice Control, and it keeps the identifier list-top-button.
- Views never call the store. AppModel has `apply(_:to:message:)`, `duplicate(_:for:message:)` and `startInvoice(from:)`; each shows the Undo toast or, on failure, an alert with Try Again that repeats the same call (ERR-01).
- RowSnapshot is built from stored values per visible row. It reads lines only to name a search match (LIST-08). StatusText holds the words of a status line and its VoiceOver reading; each row is one accessibility element.
- AppModel.now is fixed only when fixtures are loaded. Refreshing statuses at midnight is still to do (M11).
- Not in M3, because the screens they need come later: the thumbnail image (a stand-in drawing until M4, TD-09), the sample estimate's page (a stand-in SwiftUI page until M4), the row share button (opens the document until M4 and M6; since December 16 drafts have none, LIST-10), the row menu's Share, Replace with New Version, Delete and Void (M4 to M6), the Settings button (M8), choosing a draft estimate in the picker (needs the page drawn, M4), and the document itself (DocumentDetailView is a stand-in until M5 and M6).

### 9.4 New document and estimate picker

NewDocumentSheet shows the three choices (NEW-01). Choosing New Estimate or New Invoice routes to an EditorView holding an uninserted Document (NEW-03). Invoice from an Estimate pushes EstimatePickerView inside the same sheet, which has its own search field and a query limited to estimates; choosing one calls DocumentStore.convertToInvoice and opens the result. Since December 15 (option F) each row's place and tap come from `PickerPlacement` in OutLoudDomain, a pure function of the estimate's state, whether it is a version draft, and the invoices linked to any of its versions; `Document.pickerPlacement` in OutLoudPersistence feeds it from stored fields and relationships only, so drawing rows never touches files. Placement is main, Already Invoiced or hidden (replaced, deleted, version drafts); the tap is start, finalize-and-accept first, the declined question, reopen the invoice draft (`router.open`, nothing created), or the already-invoiced question naming the most recent live invoice. The main list keeps the query's order; Already Invoiced is sorted by `latestInvoiceDate`. Already Invoiced is a row-styled button over a `Section(isExpanded:)`, whose state lives in EstimatePickerView so it starts closed each time; a DisclosureGroup was tried and dropped because it indents the document cards. While searching, the section is shown open under a header. The two empty states are `PickerEmptyCard`, the list's card with New Estimate and New Blank Invoice (`router.startNew`), both the card's full width (owner, December 15). Rows in Already Invoiced show their finalized invoice in the status line (Accepted · INV-0042); a main-list row whose only live invoice is a draft shows Open · Invoice draft. Choosing an Already Invoiced row, or Start Invoice on any estimate with a live invoice, first presents a confirmationDialog with Open INV-0042 (or Open Draft), Start Another Invoice and Cancel; it replaces the declined-estimate question when both apply (NEW-04, NEW-06). Choosing a draft row presents a confirmationDialog (Finalize, Accept and Start Invoice, Cancel); on confirm the editor opens with the five-second toast EST-0019 finalized and accepted · Undo, which calls undoDraftConversion and pops back to the picker. Any edit or leaving the editor dismisses the toast.

### 9.5 Editor

EditorView combines DocumentPageView (the page) and LineSheet (line editing), coordinated by EditorModel.

```swift
@Observable @MainActor
final class EditorModel {
    let document: Document                      // may be uninserted (NEW-03)
    var openLineID: UUID?                       // line in the sheet
    var lineDraft: LineDraft?                   // value copy being edited
    var sessionNewLineIDs: Set<UUID> = []       // EDIT-10 tint
    var lastDeleted: (line: LineValues, index: Int)?  // Line deleted · Undo, about 5 s (EDIT-08, LINE-09)
    var newLineID: UUID?                        // the open new row, shown on the page, not in content until committed (EDIT-09)
    var lastAddedTemplate: LineValues?          // Add Line Item starts from the last line added this session (LINE-04, LINE-07)
    // customerSuggestions(prefix): distinct customer names from non-deleted documents, latest first, max 3; choosing one fills
    //   phone and email from that customer's latest document only where empty, never the address (EDIT-03)
    // Choose from Contacts presents CNContactPickerViewController (no Contacts entitlement or permission); maps
    //   name, first mobile or other phone, first email into empty fields; nothing from Contacts is stored beyond those fields
    // phone is formatted with the region's pattern as typed (PhoneFormatter); email shows a hint when it lacks @ or a dot after it (EDIT-04)
    // duplicateLine(id): saves the draft, inserts a copy at index + 1, adds it to sessionNewLineIDs, opens it (LINE-13)
    var validation: DocumentIssues?             // set when Preview is tapped
    private let saver: SaveScheduler

    func openLine(_ id: UUID)                   // commits current draft, opens another
    var lastVoiceAdd: [UUID] = []               // for the Undo toast (VOICE-19)

    func startNewLine()                         // EDIT-09: an empty row at the end, open in the line sheet
    func anotherLine()                          // LINE-07: keeps this line, opens a new row below it
    func sheetDidClose(reduceMotion: Bool)      // EDIT-10: starts the tint's clock once the sheet is gone
    func addVoiceLines(_ lines: [LineValues])   // VOICE-14
    func undoVoiceAdd()                         // VOICE-19
    func commitDraft()                          // swipe down, checkmark, page tap, switch, Add Another Line; drops an untouched new row (LINE-08)
    func deleteLine(_ id: UUID)                 // with UndoManager registration (LINE-09)
    func moveLines(from: IndexSet, to: Int)     // EDIT-08
    func setCustomerField(_ field: CustomerField, _ value: String)  // debounced save
    func previewTapped() -> Bool                // runs validation (VAL-01, VAL-02)
}
```

#### As built in M5

- **Files.** `OutLoud/Features/Editor/`: EditorView (the List, the bottom bar, the More menu, the sheets), EditorPage (the rows), EditorModel, SaveScheduler, LineFields, LineSheet, EndDatePicker, ContactPicker, PhoneField, EditorWords (labels and the Arimo text styles). LineDraft, PhoneFormatter and EmailCheck are in OutLoudDomain; DraftContent, DraftSnapshot and saveDraft in OutLoudPersistence (2.3).
- **The page is a List.** Each part of the page is a row on a white strip, so reorder is the List's own onMove (long press on a line, no Edit mode), swipe to delete is swipeActions, and long documents draw only the rows in view. The page is always drawn light and in Arimo. The drag handle is `line.3.horizontal`; the six-dot grip on the golden screens is not an SF Symbol.
- **The line sheet** rests at the height of its own content (revised December 17; it opened at 60% before, which left blank space when dragged to .large). LineSheet measures its scroll content and its bottom row with `onGeometryChange` and reports the sum through a binding; EditorView keeps it in `lineSheetContentHeight` and presents the sheet with `.height(min(content, room))`, where room is the editor's own height plus its bottom inset, measured from the container, never the device (ADAPT-05). `.large` is offered as a second detent only when the content is taller than the room, as at the largest text sizes. The detent is a selection binding that follows the resting height unless the user has dragged to `.large`; before the first measurement it is `.fraction(0.6)`. `.presentationBackgroundInteraction(.enabled(upThrough:))` uses the resting detent, so the page stays tappable. The spacer row under the page is as tall as the resting sheet. The scroll view uses `.scrollBounceBehavior(.basedOnSize)` and keeps `.scrollDismissesKeyboard(.interactively)`. It is an inspector at regular width.
- **Keyboard (as revised December 16 and 17).** While a line field has focus, the sheet's bottom row (Delete, Duplicate, Add Another Line) gives way to `LineKeyboardBar`, drawn as the sheet's own `.safeAreaInset(edge: .bottom)` so it sits on the keyboard. It is not a `ToolbarItemGroup(placement: .keyboard)`: iOS leaves that bar off when focus is set while the sheet is still rising, which is exactly when a new row takes focus. A new row takes focus about half a second after the sheet opens, unless the user has tapped a field by then; Add Another Line always moves it to the description. Only a change from one line to another counts as a switch: the line set as the panel rises is an open, so a field tapped meanwhile keeps the cursor. The bar's buttons have 44 by 44 targets. Every bordered field (`FieldBox`, in the line sheet and on the page) takes a tap anywhere in its 52 pt box and focuses its field, by a simultaneous tap so a tap in the text still places the cursor; a text field alone answers only on its line of text. The iPad's line panel (`.inspector`) holds its LineSheet only while the width is regular: SwiftUI builds an inspector's content even while it is closed, so on iPhone a hidden second sheet would otherwise redraw with every keystroke.
- **The sheets never unwrap their draft.** `EditorModel.binding(_:)` reads a blank line once the draft is gone, because a sheet is still on screen for a moment after it closes. A force-unwrapped binding crashed there.
- **Phone.** PhoneField wraps UITextField: the text is reshaped on every key, and a SwiftUI TextField rewritten while it is typed in dropped digits. PhoneFormatter shapes North American numbers only; any other region is kept as typed. It has no input accessory bar (revised December 17): its editing state is lifted to EditorView (`phoneIsEditing`), which shows the top-bar checkmark for it as for the SwiftUI fields.
- **Ending editing on the page (December 17).** There is no `ToolbarItemGroup(placement: .keyboard)` for the page's fields. While `focus != nil || phoneIsEditing`, EditorView adds a `ToolbarItem(placement: .topBarTrailing)` after More with `Button("Done", systemImage: "checkmark", role: .confirm)` (identifier `keyboard-done`), which clears focus and calls `Keyboard.dismiss()`. The customer name and Job Details fields use `.submitLabel(.done)`, so return ends editing; Notes is a vertical TextField, where return inserts a line. EditorPage's rows without a field (header, dates, table header, empty state, totals, tax offer) take `row(endsEditing: true)`, a simultaneous tap that ends editing; rows holding a field never do, because the tap would leave the field it just focused. Tapping a line still clears focus before opening it.
- **Describe the job** is shown only in builds with the VOICE flag (15.6) and has no action until M7a. The core build shows Preview alone.
- **Preview** flushes the save, then pushes DraftPreviewView, a stand-in that shows the draft's PDF. The real Preview with Finalize is M6.
- **Not built yet:** the tuned inspector (M10); @SceneStorage for the open line.

#### The page

- DocumentPageView is a native SwiftUI page laid out for the available width with Dynamic Type text. It is not the PageModel and does not scale. It shows the company header, document block, customer, Job Details, dates, the Description and Amount list with a detail line per line, Add Line Item, totals and notes, styled from DocumentStyle; each of these is its own control.
- When nothing identifies the sender (`SenderIdentity`: no name, logo, address, phone or email), DocumentPageView overlays an Add Your Business Name button in action blue where the company block would be; it opens ProfileView. It exists only in the editor page and never in LayoutInput, so the preview and PDF never contain it (EDIT-06).
- The valid-until date (estimates) and due date (invoices) are Buttons styled as action-blue text over their region. Tapping presents a popover (a sheet at compact width when space is short) with a graphical DatePicker and a footer: the default from settings, as secondary text while the date equals the default ("30 days (your default)" or "15 days (your default)") and as an action-blue Button once the user has picked another date ("Reset to 30 days" or "Reset to 15 days"), which restores the default date, and one special choice (No end date, or Due on receipt). The chosen value is stored on the document only and sets endDatePickedByUser; Reset clears it (DATE-02, DATE-04, section 4.6). The document date in the header is not a control; on a draft it shows today's date (DATE-01).
- Customer name, job detail fields and notes are real SwiftUI text fields in the page, so typing works with all keyboard features.
- Lines are not editable inline. Tapping a line calls openLine.
- Reordering: a long press on a line's handle starts a drag implemented with .draggable and .dropDestination on line regions; dropping calls moveLines. Swipe-to-delete is a horizontal drag gesture on the line region showing a Delete button.
- The company header (revised December 17): `companyBlock` is one Button whose label is a VStack: a first HStack with the logo (or, with no logo, the name or Add Your Business Name) at the left and a clear frame the size of the document block at the right; then the name (when there is a logo) and the contact lines at the full width. The document block is an overlay at the top trailing corner, measured with `onGeometryChange`, with hit testing off, so a tap anywhere in the header opens the profile and VoiceOver reads the document block on its own. The contact lines are `CompanyHeader.items` joined with a no-break space before each bar (`"\u{00A0}| "`), so a line never starts with a bar (EDIT-06). PageModel is untouched.
- Each line is a rounded row (revised December 17, EDIT-07): the row's HStack has 10 pt vertical and 12 pt horizontal padding and a background of `lineShape`, a 12 pt RoundedRectangle whose fill and stroke come from `LineRowLook` (OutLoudDomain, December 18, VAL-04): white (`Palette.paper`), the pale ochre `Palette.dueFill` for a line with an ochre note, or the overdue fill; the stroke 1 pt `Palette.paperRule`, 1.5 pt `Palette.accent` while open, 1.5 pt `Palette.due` with an ochre note, 1.5 pt `Palette.danger` for a blocking problem. Too large wins, then open, then the note; `noted` is the one input for ochre, whichever note it is (Check this number, VOICE-49, will pass it too). The tint is an animated overlay on the same shape, so it draws over the ochre fill. The page sets `.colorScheme(.light)`, so these resolve to their light values on the white page in dark mode. 3 pt of padding above and below gives the 6 pt gap; the list row background is the plain paper strip. Reorder stays the List's `onMove`: SwiftUI's reorderable containers in the iOS 27 SDK were not needed, and the app's minimum is iOS 26.
- Lines with a blocking problem get a red outline and reason once Preview has been tapped; unfinished lines get the ochre note at all times, except a new row still open in the sheet (VAL-02, VAL-04). Rows always drag and swipe.
- The tint on a new or open line is drawn inside the row content, behind it, not with listRowBackground: a List swaps a row's background without animating it, which is why the old 0.8 s fade never played and the tint vanished at once. Its opacity animates (EDIT-10). `NewLineTint` (OutLoudDomain) holds the timing and the choice (December 18, second part): no hold and a 1.0 s fade (tested to stay between 0.8 and 1.2), and `marker(unfinished:)`, which is `.unfinished` for a line that closes with a gap or a reason and `.new` otherwise. `EditorModel.letGo(_:)` runs when the sheet starts to close (`closeLine`) and when Add Another Line leaves a line: an unfinished line leaves `sessionNewLineIDs` at once, so it is never tinted and its row's fill does not animate; a complete one joins `fadingLineIDs`, which takes the tint off with the 1.0 s ease-out, and leaves both sets when the fade ends. Under Reduce Motion it stays tinted for the same second and goes with no animation. A row not on screen (the page reports each row with `onScrollVisibilityChange`) waits in `waitingToFade` and starts when it is seen, or 0.7 s after `sheetDidClose` has scrolled to it. `sheetDidClose` still runs from the compact sheet's onDismiss, or 0.35 s after the inspector closes, but now only scrolls and announces. The row reads Just added to VoiceOver until its fade ends; closing on a new line posts Line 4 added, $170.00 (or Line 4 added, needs hours and a price), scrolls it into view and plays `.sensoryFeedback(.impact(weight: .light))`. `EditorModel.finishLine(focus:)` is the one close path: the sheet's checkmark and the keyboard bar's Done (LINE-14, `bar-done`, a `KeyboardHelper` with a symbol and a hint) both call it.
- The customer name is `PaperFont.bold(16, relativeTo: .headline)` with a 44 pt frame. While it has focus, a 44 by 44 `person.crop.circle` button at its end opens the contact picker; suggestions are past customers only, up to three, one truncating line each (EDIT-03).
- Job Details is one button row: closed, the filled fields in page ink with a tint capsule; empty, the Add Job Details capsule; open, the fields in one box on the `background` token with a hairline, headed Job details · optional with a Hide capsule (EDIT-04).

#### The line sheet

- One sheet for new and existing lines (TD-11, revised December 16 and 17). Compact width: a .sheet at its content height (see As built above), with .large only when the content needs it, .presentationBackgroundInteraction(.enabled(upThrough:)) so the page above stays tappable (LINE-06), and the draft committed in the binding's setter on dismiss. A tap on the page's other rows closes it too (a simultaneous TapGesture on each row, off for Add Line Item). Regular width: the same LineSheet in an .inspector beside the page (ADAPT-02).
- Add Line Item calls `startNewLine()`: it commits any open line, makes a new id and a LineDraft from `lastAddedTemplate` or the default (first category, hours, its taxable default), and opens it. The row is not in `content.lines` yet; `lines` inserts it at `newLineIndex` and lays the live draft over it, so the page shows it at once and follows the typing without a save. `commitDraft()` inserts it into `content` only if `!isCompletelyEmpty`, adds it to `sessionNewLineIDs` and saves once; an untouched row simply goes. Moving rows while an untouched row is open moves the row with them. Duplicate is disabled on an untouched row.
- `anotherLine()` takes the template from the current draft (`nextLineTemplate`), commits, and opens a new row right below the line it kept. It is the bottom row's Add Another Line, the keyboard bar's once the line is complete, and Return in the price field (ADAPT-04).
- Header, the first thing in the scrolling content (not pinned: a pinned header in a `.safeAreaInset(edge: .top)` stopped a swipe that starts on it from closing the sheet): the label, the live amount and the checkmark (`line-done`, drawn 46 by 46 because iOS draws the resting sheet at about 96 percent, where 44 measured 42; the bottom row's filled Add Another Line is 52 tall for the same reason, filled `Palette.accent` with a `Palette.card` glyph when `EditorModel.openLineIsComplete`, `Palette.tint` with an accent glyph otherwise), then the status line (`line-status`) at the full width: `LineStatusWords.typing` or `onDocument` for the kind and `DocumentTerm`, the second with a checkmark in `Palette.paid`, semibold. The checkmark clears focus, calls `Keyboard.dismiss()` and then `closeLine()`: one tap closes the line (owner, December 17). When `openLineIsComplete` turns true for a line not yet announced, the sheet posts a low-priority announcement of the status once. The status shows only for the first `LineStatusHint.lines` (3) lines completed with it showing: an `@AppStorage` count (`lineStatusLinesSeen`, device-only, not synced) rises when a line it shows on becomes complete, and whether it shows is decided when a line opens (`statusLineID`), so it never vanishes mid-line. Fixture runs clear the count.
- Keyboard bar (`LineKeyboardBar`): Next goes to `LineDraft.nextEmptyField(after:)` and is absent when that is nil; once the draft is complete, Add Another Line (`keyboard-another-line`, `FilledCapsuleStyle`) takes its place in every field, inside a `ViewThatFits` that drops the plus symbol on a narrow bar. There is no Hide Keyboard (`keyboard-hide` is gone). The bottom row's Add Another Line (`another-line`) is the filled capsule when complete and a plain text button otherwise. `LineField` is a typealias of `ValidationIssue.Field`, so the focus values and the Domain rule are the same type. Quick amounts +¼, +½, +1 (hours) or +½, +1 (days) appear only with the quantity focused; each adds a Decimal to the LineDraft quantity (LINE-03). Since December 18 every helper (quick amounts `quick-quarter`, `quick-half`, `quick-one`, from `LineUnit.quickAmounts`: quarter, half and one for hours, half and one for days, each, feet and square feet, none for flat (December 18); Next `bar-next`; email domains `domain-<domain>`) is a `KeyboardHelper` in `KeyboardHelperStyle` (Palette.card capsule, Palette.separator hairline, Palette.ink semibold, 44 pt), with a light `sensoryFeedback` impact on each tap; the helpers sit in `KeyboardHelperRow`, a horizontal ScrollView with hidden indicators whose trailing edge is masked by a fade while there is more to scroll (onScrollGeometryChange). The action stays outside the row. The system's `.glass` and `.glassProminent` styles, which the handover offered first, have not been tried; the owner set them aside for a wider UI discussion (December 18), and the custom style stands until then. Quantities display through QuantityFormatter (EDIT-07).
- Fields: a multi-line TextField for the description; a segmented Picker for category; a Charge By segmented Picker built from LineUnit.choices(for:); quantity and price TextFields with the decimal keypad and DecimalInput binding, labeled per unit; a Toggle for taxable shown only when tax is enabled.
- When the sheet opens, the page scrolls the open line to the top of the list (`scrollTo(id, anchor: .top)`, after a short wait so the clear spacer row under the page, as tall as the resting sheet while the compact sheet is up, is in place). A List places `.top` reliably and a point anchor such as 25% it does not; its content margins give it nothing more to scroll, hence the spacer row (LINE-01).

#### Saving

```swift
@MainActor
final class SaveScheduler {
    private var pending: Task<Void, Never>?
    func schedule(_ context: ModelContext, delay: Duration = .seconds(1)) {
        pending?.cancel()
        pending = Task { [weak context] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled, let context, context.hasChanges else { return }
            try? context.save()                // errors surfaced via ErrorCenter (ERR-01)
        }
    }
    func flush(_ context: ModelContext) { pending?.cancel(); if context.hasChanges { try? context.save() } }
}
```

flush runs when the editor disappears and when the scene phase becomes background. modifiedAt is updated only when content actually changes (EDIT-14): field setters compare old and new values before touching the model.

The save that starts as the app leaves the screen runs inside a background task (`BackgroundSave.run`: `UIApplication.beginBackgroundTask`, ended when the write ends), so iOS does not suspend the app in the middle of it. The editor's save and Company's both use it (EDIT-13; December 18).

Accepted limit (December 18; App-wide edge cases, case E9): a force-quit within a second of the last keystroke loses that second of typing, because the save is scheduled, not immediate. Saving on every keystroke is the v1 failure this design removes (2.4).

When `saveDraft` answers `noLongerDraft`, the editor stops scheduling saves, ends editing and closes: to the document's screen with (number) was finalized., or to the list with This draft was deleted. when the document is gone (SYNC-06; December 18). Before, it carried on, and later typing was written nowhere. A Debug launch argument, `-loseDraft`, deletes the draft behind the open editor for the UI test.

Notes on an invoice draft and a version draft (December 18). None is part of PageModel, so none is printed: a line above the page when the source estimate has a newer finalized version (`newerSourceNote`, NEW-05); a line under the total when the draft's currency is not the setting's (`currencyNote(settings:)`, MONEY-03); the tax line under the totals, which serves a version draft's original (`currentTaxOffer`, LIFE-04) and an invoice draft's estimate (`sourceTaxOffer` with `sourceTaxWords`, NEW-05); and the version banner's extra sentence when `businessDetailsChanged` (LIFE-05).

### 9.6 Preview and finalize

- PreviewView shows the provisional PDF in a PDFView (UIViewRepresentable) with zoom. One wrapper, PDFPageView, is used everywhere a PDF is shown (Preview, IssuedDocumentView, previous versions, the sample, the template preview, the full page from Company) so the rule in SEND-12 lives in one place: single-page continuous display; autoScales off; the starting and minimum scale are min(1, (available width − 40) ÷ page width), so the page fits the width but never opens larger than actual size; maximum scale 4; the app background behind the page and the standard page shadow; the page centered horizontally. The scale is recomputed on size changes (rotation, fold, Split View) unless the user has zoomed. `FittingPDFView` also holds the double-tap (its own recognizer, which PDFKit's word-selecting double-tap has to wait for): from fit to scale 1 with the tapped point kept in place by moving the inner scroll view, from any zoom back to fit, and to scale 2 where fit is already 1 (iPad). Its custom accessibility actions Zoom In and Zoom Out step by 1.5 within the same limits, and its accessibility value is the scale as a percentage, which the UI tests read. With Reduce Motion the change is not animated. No view draws a document as SwiftUI text for display. The editor's DocumentPageView is native text, not a PDF: at regular width it sets a maximum width equal to the paper's width in points (612 or 595) and centres itself (EDIT-01). Preview's toolbar menu holds only Delete Draft (SEND-01); the editor's holds Preview, which calls the same `EditorModel.preview()` as the bottom button, and Delete Draft (EDIT-02). The editor's bottom bar is not drawn while a page field has focus, so the keyboard never covers it. The row menu's Finalize pushes PreviewView; nothing else calls DocumentStore.finalize.
- Finalize shows a confirmationDialog built by FinalizePrompt, a pure function of the draft, today, the terms and settings that returns the title, message, optional notes and buttons (SEND-02, SEND-10): `missing`, a `MissingNames` value (none, business, customer or both) with its two `nameActions`, where the customer counts only when its name is empty and remindMissingCustomer is true; pastEndDate when endDatePickedByUser is true and the end date is before today's issue date; new-version wording when version > 1, with the Paid and Unpaid sentence when the current version is a paid invoice, and the Accepted or Declined and Open sentence when it is an accepted or declined estimate. A missing name is asked first and the date after its Finalize (`asksAboutDate`). Before the name question comes the unfinished-lines question: `unfinishedLineCount` in the input (from `DocumentIssues.unfinishedLines`), with `unfinishedActions` [finalize, fixUnfinishedLines]; it suppresses the zero-total note (SEND-10). FinalizePrompt is unit-tested for every combination.
- On confirm: apply the chosen date action (resetEndDateToDefault or keep), render the final PDF and thumbnail (background), call DocumentStore.finalize, then replace the navigation path so the stack is Documents → IssuedDocumentView with the finalized card (SEND-09, SEND-11). No sheet or toast follows, and the share sheet is never presented automatically. Writing the temporary file for any share (the document's buttons, the top bar, the row's Share) goes through one SharePreparer; if it throws, the view shows an alert, Couldn't Prepare the PDF, with Cancel and Try Again, and nothing is changed (ERR-05).
- The finalized card is navigation state, never stored or synced: it goes when a share sheet for the document closes or the view is left, and printing leaves it (SEND-09).
- FinalizePrompt also returns zeroTotal when the document total is 0 (SEND-10).
- `FinalizePrompt.Input.newestFinalized` (a number and an issue day, read by `DocumentStore.newestIssued`) adds the note `deviceDateBefore` when today is earlier than that day. The buttons do not change. It is not passed for a new version, which keeps its original's place in time (SEND-10; December 18).
- Preview draws the page again when the day changes, so the provisional page never shows yesterday's date (DATE-03; December 18).
- Use the default date and finalize: when the finalize throws, the picked date is put back (`restoreEndDate`, 5.8).
- The unfinished-lines and missing-name questions (SEND-10, screens 25i, 25d, 25g, 25h) are one view, `FinalizeAskSheet`, with a step (unfinishedLines or names); each question's Finalize leads to the next that applies, and Fix Them First is `Router.showUnfinishedLines(of:)`, which pops the preview and has the editor open the first unfinished line. The same router call serves the ochre strip's Show above the page in PreviewView (app chrome only, `due` on `dueFill`, never in LayoutInput). The missing-name step was `MissingNameSheet`, presented by PreviewView with `.sheet(item:onDismiss:)` and sized to its content: the title from `FinalizeQuestion.nameTitle`, a message only for a new version or a zero total (`nameMessage`), Finalize filled and the second button under it, no Cancel. A button records its answer and closes the sheet; the onDismiss acts on it, so a swipe down (no answer) finalizes nothing and the date question or the company profile never meets a sheet still on screen. Add Business Details is `Router.askForBusinessDetails()`; Add Customer is `Router.askForCustomerName(of:)`, which pops the preview and sets `customerNameFocus`, which the editor takes once it is on screen; Add Them First is `askForBusinessName(thenCustomerOf:)`, and RootView's sheet onDismiss calls `Router.sheetClosed()` to go on to the customer name. The sheet is the owner's decision (December 15); every other finalize note stays in the confirmationDialog (ADAPT-05).
- PreviewView observes the draft's modifiedAt; a change re-renders the provisional PDF and dismisses an open confirmationDialog (SEND-01). Finalize re-reads the draft inside DocumentStore and refuses if modifiedAt differs from the value the preview rendered, so a race cannot finalize unseen content.
- If DocumentStore.finalize throws, PreviewView shows the Couldn't Finalize alert with Try Again; no state has changed (SEND-02, ERR-01).
- On iPad (horizontalSizeClass regular), the activity controller's popoverPresentationController is anchored to the tapped Share button.
- The sample estimate's PreviewView is created with canFinalize: false (SAMPLE-01).
- VoiceOver focus: the finalized card uses @AccessibilityFocusState, set a moment after it appears because Preview is still sliding away, so VoiceOver starts there; the card is one element (A11Y-02).
- remindMissingCustomer is a synced Bool on CompanyProfile, default true, shown as the Remind If No Customer switch at the end of Settings › Documents (SET-03).

### 9.7 Issued document view

IssuedDocumentView shows the stored PDF (stamped if void or paid) and the actions allowed by StateMachine for its state; for estimates the buttons are Start Invoice (filled) with Share (outlined) beside it, and Mark Accepted and Mark Declined lead the More menu (LIFE-03); unpaid and overdue invoices show Mark Paid with Share beside it; for a paid invoice, Share is the only button and Mark Unpaid leads the More menu (LIST-05). The pair is an ActionPair view: two equal-width 52 pt buttons in an HStack that switches to a VStack (ViewThatFits) at accessibility sizes; the pair is the same while the finalized card (SEND-09) shows. The top bar keeps its ShareLink on every finished document (SEND-04). The actions are: Share, Start Invoice, Mark Accepted or Declined, Mark Paid or Mark Unpaid, Replace with New Version, Void, Duplicate, Previous Versions. Destructive or confirmable transitions use confirmationDialog with the wording from the String Catalog. Previous Versions appears in the More menu only when previousVersion is set (LIFE-09). PreviousVersionsView walks the previousVersion chain newest first and reuses DocumentRow; share hands over each version's stored pdfData unchanged, with no stamp. Replaced documents are excluded from list queries, search and the Owed to you sum. Opening a replaced version shows IssuedDocumentView in read-only mode: a Replaced · by vn on (date) line (the label in action blue; the whole line is a Button that pops the navigation path back to the current version, which is always the screen beneath Previous Versions), Share, and Duplicate only; Replace with New Version is offered only on the newest version. softDelete and restore act on the whole previousVersion chain of an estimate together; void sets voidedAt on the current version only.

#### As built in M6

- **Scrolling screens with the page inline.** Preview and the finished-document screen are a ScrollView: the heading (or the finalized card, amount, status line and buttons) and then the page at its full height (`InlinePDFPage`, a PDFPageView whose own scrolling is off so the screen scrolls as one; zooming still works). A PDFView filling the screen under a fixed header left too little of the page showing on iPhone.
- **Finalize.** `AppModel.finalizeQuestion(for:)` makes the FinalizePlan and the FinalizePrompt (OutLoudDomain, a pure function of plain values with its own tests); `LifecycleWords.swift` turns its notes and actions into the wording. The confirmationDialog is attached to the Finalize button, so iOS 26 points its popover at the button; there is no Cancel button, and tapping away cancels (ADAPT-05). The notes are plain text in the dialog's message: the system dialog cannot show the tinted note boxes drawn on 25c to 25f. Missing business details or a missing customer are asked first in its own sheet (December 15, see above). The input `senderIsMissing` is `!SenderIdentity.isIdentified(name:hasLogo:address:phone:email:)` with the profile's values (December 18): a pure Domain function of plain strings, so the editor's placeholder and Finalize use the same rule. A website, ID numbers and payment instructions are not passed in, because they don't count. The action is `.addBusinessDetails` (it was `.addBusinessName`), routed by `Router.askForBusinessDetails`. The modifiedAt check is DocumentStore's `planOutOfDate`; Preview draws the page again when the draft changes.
- **Finalized card.** `AppModel.finalize` ends in `Router.showFinalized(id)`: if the document is still the selection, it clears `pushed` (Preview closes, and the detail column now shows IssuedDocumentView because the state is no longer draft) and sets `finalizedCard`; if the user has selected another document meanwhile, nothing moves. `AppModel.shareEnded` clears the card for the shared document whichever Share opened the sheet. The card has no button, and the screen's main button has one style (SEND-09).
- **Row trailing area.** `DocumentRowView` takes a `Trailing`: `.share(action)` on finished rows in the Documents list and Previous Versions, `.reserved` on draft rows in the Documents list (an empty, hidden, untappable 44 by 44 point frame with the share button's padding, so amounts line up), and `.none` in Choose an Estimate and Recently Deleted, which close up (LIST-10).
- **Sharing.** One hidden `SharePresenter` in RootView presents UIActivityViewController for `AppModel.shareItem`, so the row, the buttons and the top bar all share the same way. `SharePreparer` writes the file; when it throws, `AppModel.pdfFailure` (a `PDFFailure`: the document and whether it was Share, Print or Save to Files) shows Couldn't Prepare the PDF, and Try Again calls `AppModel.retry` for the same action (ERR-05). A Debug launch argument, `-failFirstShare`, makes the first Share or Print fail for the UI tests (`SharePreparer.failIfAsked`).
- **Printing** (SEND-07). `AppModel+Print` reads the PDF on the store's thread as Share does: `printDocument` takes `ShownPDF.finished`, ignores a draft, and sets `AppModel.printItem` (data and job name). One hidden `PrintPresenter` in RootView, next to `SharePresenter`, hands it to `UIPrintInteractionController.shared` with a `UIPrintInfo` of output type .general and `FileNamer.printJobName` (the share file name without .pdf). Where the width is compact it calls `present(animated:)`, a sheet; otherwise `present(from:in:)`, a popover pointed at the top bar's trailing buttons, as the share sheet is. Nothing about the document is written. Every Print item is shown only while `UIPrintInteractionController.isPrintingAvailable`. `DocumentMenu` puts Print first in its own section on the document screen, after Share in a row's menu, and before Duplicate on a replaced version; never on a draft. The sample's screen has no menu. The top bar's share is a button on this presenter, not a ShareLink, so a failure can be shown.
- **Save to Files** (SEND-15). `AppModel.saveToFiles` reads the same bytes as Share and Print and sets `AppModel.saveItem` (data and the SEND-05 name). `SavePresenter`, a modifier in RootView, hands them to SwiftUI's `fileExporter`, which is the system's own screen and, unlike the document picker, reports a save that fails; that and a PDF that cannot be prepared both set `pdfFailure` with the action `save`. `DocumentMenu` puts it under Print everywhere Print is, whether or not the device can print. On iPad iOS shows the screen as a sheet, so it needs no popover anchor.
- **Duplicate's words** (NEW-07). `LifecycleWords.duplicate` and `duplicated(from:)` are the one home for the label and the messages. The label uses `RowSnapshot.copyTerm`, the word in Settings now, not `term`, the word the document was issued with, because the copy is a new draft (TERM-05).
- **Questions about a document** (void, delete a finalized estimate, start from a declined or already invoiced estimate) are one `DocumentQuestion` on AppModel, asked by a confirmationDialog on RootView, so the row's menu and the screen's More menu ask in the same words (`DocumentMenu`). On iPhone the dialog appears centered.
- **No question for drafts or new versions (December 15).** `AppModel.deleteDraft` soft-deletes, closes the document if it is on screen and shows the Draft deleted toast, whose Undo calls `restore` and reopens nothing; `requestDelete` takes that path for a draft and asks only for a finalized estimate. `requestNewVersion` goes straight to `startNewVersion`. `DraftSnapshot.original` (a `VersionOriginal`: id, number, state) names what a version draft replaces; the editor shows `VersionBanner` as a List row above the page, never part of PageModel, so it is never printed. Its sentence comes from `OriginalUntilFinalized` in OutLoudDomain. Discard is `AppModel.discardVersion`: soft-delete, open the original, New version discarded with Undo (LIFE-05, LIFE-07).
- **Empty cards** show one miniature page on every filter (LIST-11, December 15).
- **A draft that cannot be finalized yet** (no lines, for example) opens in the editor, which shows what to fix, when the user chose Finalize from the row or picked it in the estimate picker (SEND-13).
- **The device's name in a message** comes from `DeviceWords.name` (UIDevice's localizedModel), so Couldn't Prepare the PDF says your iPhone or your iPad (ERR-05). It is used for wording only; layout never reads the device (ADAPT-05).
- **Version drafts and tax.** The editor's tax row offers Add (tax label and rate) under "No tax, as on the original." when the original had none and the setting now has tax (LIFE-04).
- **Paid On…** (LIFE-11; December 18). `DocumentMenu` shows it for a paid invoice, after Mark Unpaid, in the screen's More menu and in the row's menu. It sets `SheetRoute.paidOn(id)`. `PaidOnSheet` is a graphical DatePicker in `DayWords.pickerCalendar`, limited to the issue day through today and opening on the paid day (`AppModel.paidOnFacts`), with Cancel and no Save: choosing a day closes the sheet and calls `AppModel.setPaidDay`, whose toast is Paid date changed with Undo.
- **A finished document whose PDF is missing** (LIFE-02; December 18). `ShownPDF.finished` returns nil without bytes. The screen then shows the message in place of the page, and Share, Print and Save to Files are disabled, so Couldn't Prepare the PDF cannot be reached. The PDF is never drawn again from the fields. A Debug launch argument, `-withoutPDFs`, strips the fixture's PDFs for the UI test.
- **Shared copies left behind** (December 18). `SharePreparer` writes each shared copy to `tmp/Shared PDFs/<uuid>/` and removes it when the share sheet closes. `SharePreparer.removeLeftovers()` removes the whole folder at launch, before anything is shared: a copy left by a run that ended with the sheet open has the customer's name in its file name. Print and Save to Files write no file of their own.
- **Not built yet:** iPad placement of the share popover (M10); keeping the page on one side of the fold (M10).

### 9.8 Voice sheet and Check the Lines

The screens stay as designed in VOICE-01 to VOICE-19 and golden screens 19 to 23. This section covers the state behind them and the behaviour this design adds.

**The sheets' buttons (owner, December 18; Styling Guidelines 4.5).** The pinned actions at the bottom of each sheet are a bar, not content: Type Instead and Talk More are `.glass` buttons with accent-colored labels; Done Talking and Add (n) Lines are the one `.glassProminent` button with the accent tint; Cancel is the system's cancel button (`.cancellationAction`). The bar has no background, divider or shadow of its own (10.3).

**VoiceModel states**

| State | Entered from | Leaves to |
| --- | --- | --- |
| preparing | Sheet opens; assets or permission not ready | listening, typing |
| listening | preparing, checking (Talk more) | checking (any stop reason), typing, closed |
| typing | Type Instead, T0, speech unavailable | checking, listening, closed |
| checking | listening, typing, recovery after a crash | listening (Talk more), typing (Edit), added, closed |
| added | Add n lines | closed; back to checking through Undo |

One conversion runs at a time. Talk more and Edit wait for a running conversion to finish.

**Rounds**

- Each Talk more round is a separate description with its own tidied text and lines (VOICE-03).
- 3 minutes per round, no fixed number of rounds, at most 100 staged lines. At the limit Talk more is disabled with Add these lines first.
- Undo and reopening Check the Lines show the stored lines. They never convert again, so results cannot change.

**Behaviour added by this design**

| Behaviour | Detail |
| --- | --- |
| Words to line | Tapping a line highlights its `sourceRanges` in What you said; tapping highlighted words selects the line. Words that made no line are plain text. |
| Check this number | section 4.10. Tapping the underlined number opens the number pad on that field. |
| Lines updated | Shown once, only when a verified second opinion replaced the list before any interaction (section 7.5). |
| Cancel with lines staged | Cancel and swipe-down ask once: Discard 4 lines? with Discard and Keep Editing. With nothing staged they close at once. Implemented with `interactiveDismissDisabled` while lines are staged. |
| Quick changes | Tapping a line's detail offers category and unit in a menu. Swipe to delete a line. |
| Many lines | With 20 or more lines the list scrolls; the amount and Add n lines stay pinned. |
| Label on added lines | FROM YOUR DESCRIPTION · CHECK IT, for spoken and typed descriptions alike. |
| Pick up where you left off | After a crash or force-quit, opening the draft offers to reopen Check the Lines from the saved words (section 7.5). |
| No reader notices | Check the Lines never mentions Apple Intelligence or which reader ran (R5). |

**Live tray while talking**

The tray (VOICE-17) uses the same basic reader on the words so far, re-run on each final result. Because Check the Lines now opens with that same reader's lines, the tray and the first lines shown always match.

#### Accessibility, small screens and iPad

Typing is a full path, not a fallback: it uses the same tidy step, reader, verifier and Check the Lines, so anyone who cannot or prefers not to speak gets the same result.

- **Speech the recognizer handles badly:** after two rounds in which no line was staged, the listening screen shows Having trouble? You can type instead. once per sheet.
- **VoiceOver:** as A11Y-02. Each new tray line is announced once at low priority; live words are not read. A `checkNumber` line reads "Check this number: price 62 dollars 50".
- **Voice Control and Switch Control:** every action has a unique spoken name. Done Talking, Type Instead and Cancel are reachable without touch.
- **Largest text sizes and small screens (SE):** the live words scroll, the tray collapses to a count with the running amount, and Done Talking stays pinned. On Check the Lines the amount and Add n lines stay pinned.
- **Haptics:** a light tap on start and stop, and a warning haptic when listening stops for a reason other than Done Talking.
- **iPad:** a centered form sheet (ADAPT-02, screen 46b). Shift-Command-D opens it, Return means Done Talking while listening, Escape means Cancel with the same discard question.
- **Not in 2.0:** a spoken "done" command and an Action button or Shortcut that starts listening.

### 9.9 Settings, profile and data screens

SettingsView is a native Form with the groups in Requirements section 14. Documents starts with Estimate or Quote, a choice list (TERM-02); choosing the other term runs TermSwitchPrompt, which counts estimate drafts and finished estimates and returns the Call them quotes? or Call them estimates? sheet, or nil when both counts are 0 (TERM-03). Setup gains a first step, TermSetupView, with no Skip and Continue disabled until a term is chosen (TERM-01). ICloudSettingsView shows a Your copy section only when SyncMode is deviceOnly: Last export from UserDefaults "lastExportDate" (Never when absent) and an Export documents row that pushes ExportView (SYNC-05). The tax switch only sets TaxSettings.enabled; no document is rewritten (section 4.3). Each group edits CompanyProfile through ProfileStore, saving on each committed change. Recently Deleted lists soft-deleted documents with swipe actions for Restore and Delete Now. Export presents range and type pickers, then Save to Files (the folder, through the document picker) or Share as zip (the share sheet) (EXP-01).

TemplatePickerView (PDF-01) lists the TemplateSpecs with thumbnails from ThumbnailRenderer, laid out from the first that exists of: the most recently finalized non-deleted, non-replaced invoice; the most recently finalized such estimate; the sample job (drafts are never used, and the screens do not name the source); it never renders the stored PDF bytes of a finalized document, so the preview always shows the candidate template. Tapping anywhere on a row pushes TemplatePreviewView, which renders the full page at the Settings paper size and screen scale in a zoomable view; only Use writes CompanyProfile.templateID, then pops back to the list. The template is a Settings row only; CompanyProfileView has no template row, and the Preview screen's template label is static text.

Labor or Time (TERM-10 to TERM-15) is a display word, not data. The stored category is LineCategory.labor whichever word is chosen. CompanyProfile.laborWord (.labor or .time, default .labor, synced with the other company settings) is read through the environment, and every view and message gets the category's name from LineCategory.displayName(for: laborWord), backed by String Catalog entries for both words in their capitalized and lowercase forms; no view hard-codes either word. The choice screen is a plain list with a checkmark and switches at once. Nothing in the app observes or suggests the setting: there is no onboarding step, tip or prompt for it. The layout engine receives the word as part of its input when a document is finalized, so a stored PDF keeps the word it was finalized with and is never redrawn (TERM-14). The reader's category rules and the training corpus use the stored category, not the word (TERM-15). A later language adds its own pair of catalog entries and nothing else.

The Describe the Job group (SET-02) is read-only status. Microphone state comes from AVAudioApplication.shared.recordPermission (undetermined shows the system prompt via AVAudioApplication.requestRecordPermission); denied and restricted rows open UIApplication.openSettingsURLString. The Voice row comes from SpeechCaptureService (speech assets installed is Ready; downloading is Getting ready; no supported locale is Not available in this language). Apple Intelligence state comes from SystemLanguageModel.default.availability: available is On; unavailable(.appleIntelligenceNotEnabled) is Off; unavailable(.modelNotReady) is Getting ready; unavailable(.deviceNotEligible) is Not on this device. One footer shows in every state (SET-02); no text asks the user to turn Apple Intelligence on. Both are re-read when the scene becomes active, so changes made in the Settings app show on return. No copy names a path inside the Settings app; footer strings live in the String Catalog.

---

As built in M3: NewDocumentSheet is a medium sheet that grows to large when the picker is pushed; on its own it has only the medium detent, so it cannot be dragged taller (December 14). The already-invoiced and declined questions are confirmationDialogs attached to the row, so iOS can point at the estimate; iOS 26 shows them as a popover without a Cancel button, and tapping away cancels (ADAPT-05). `Document.existingInvoice` in OutLoudPersistence serves DocumentStore; the picker uses `Document.pickerPlacement` (December 15).

As built in M6: SettingsView exists so Recently Deleted can be reached: a gear button on the document list opens a sheet with one group, Data, and one row. The rest of Settings is M8. RecentlyDeletedView lists one item per document chain with the days left, and offers Restore and Delete Now by swipe and by long press; Delete Now asks first. Documents past 30 days are purged at launch (`purgeExpired`, LIFE-08). The picker's third question, for a draft estimate (screen 11c), asks for the number the estimate will take before it is shown.

As built in M8: Settings is pushed from the document list, as on screen 35, not presented as a sheet (owner's decision, December 14; more sheets may become pushes later). The list's column holds `NavigationStack(path: $router.settingsPath)`, a `[SettingsRoute]` whose first element is `.root` (Settings itself) with the screens inside it after; `Router.openSettings()` sets it and an empty path is the list. Every route is drawn by `SettingsDestination`, which reads the one profile. A screen that saves and goes back (Custom, Use template) removes the last element of the path. `SheetRoute.settings` is gone. The gear is a `ToolbarItem(placement: .topBarTrailing)` that exists only while `headerIsOffScreen` is false: at the top of the list it sits in the bar, and once the header folds into the bar it goes and the bar's leading side stays empty (the Top bubble is at the bottom of the list, LIST-13) (owner, December 14; an earlier try put it beside OwedHeader in the list, which sat too low). It keeps the identifier settings-button. From a document, the company profile cannot be a push in the list's column, because the user must come back to the editor or the preview: the editor's company header (EDIT-06) and Add Business Name in the finalize question (SEND-10) present `SheetRoute.companyProfile`, the same CompanyProfileView in a sheet with Done. On iPad and iPhone Duo, Settings therefore appears in the list's column beside the document; that is checked in M10.

The first group is one row, `IdentityRow` (the logo in a 56 pt white tile, the name, SET-05), with Template in the next; neither has a heading. The other groups shown are Documents, Data (Recently Deleted only), Numbering, Tax and About. The iCloud and Export rows (M9) and the Describe the job group (M7) are left out, not shown disabled. First-run setup (TermSetupView and the other setup screens) is M9.

All writes go through `ProfileEditing.swift` in OutLoudPersistence: `DocumentStore.updateProfile(_ change: ProfileChange, ...)` for one committed change, `saveNumbering` for the numbering sheet (section 5.8, in `NumberingStore.swift`; until December 18, `setPrefix` and `setNextNumber`), `estimateCounts()` for the term question, `templatePreviewSource()` and `countsByState()`. There is no TermSwitchPrompt type: the store counts, and the view words the question, with singular and zero forms ("New quotes and your draft will say Quote...", and no second sentence when nothing is finished). A tax change also calls `refreshDerived(settings:)` on every draft, because list rows read the stored amounts (TAX-01, TAX-05); no line is rewritten, and drafts on their original's rate are untouched.

How each screen saves (SET-01): switches and choice rows save at once. The company profile edits a local `ProfileFields` copy and writes through a `SaveScheduler`, one second after typing stops and when the screen is left or the app goes to the background. The tax rate and label save when their field is left. Numbering is the exception among the screens that save when a field is left: it is edited in a sheet and written once, on Save (NUM-07; below). The rate field shows the percent sign as part of its text while it is not being edited (6.625%), and takes at most 2 digits before the decimal separator and 3 after. Custom takes 1 to 365 days. A prefix or next number that is not accepted is not an alert: it stays in its field and the line under the fields says why, in the danger color.

Numbering (December 18; NUM-03, NUM-04, NUM-07). `Features/Settings/NumberingView.swift` is read-only: two rows, the user's plural for estimates and then Invoices, each with the true next number and a chevron, and the footer Numbers are given when you finalize, never to drafts. A number is never used twice. It holds no fields, so Back loses nothing. A row sets `Router.sheet` to `SheetRoute.numbering(DocumentKind)`, which presents `Features/Settings/NumberingSheetView.swift`; its wording is in `NumberingWords.swift`. `App/AppModel+Numbering.swift` holds `nextNumbers()`, `nextEstimateNumber(ifTerm:)`, `numberingSheet(for:)` and `saveNumbering(...)`, and under `#if TESTER_TOOLS` `documentCount()` and `resetTestData()`. The sheet reads its `NumberingSheet` once when it opens and calls `evaluate` on every edit, in memory; the fields filter typed text after input (`PrefixValidator.typed`, `NumberAllocator.typedNextNumber`); nothing is written until Save, and the store is never saved on a keystroke. Save calls `saveNumbering`: on `.saved` the sheet closes and the rows show the number the save returned; on `.refused` the sheet takes the fresh facts and stays open with the typed values. This removes three faults of the earlier screen: a field refilled from a stale copy of the profile after a good save, a message that stayed after the value was retyped (prefix and number shared one message per kind), and a too-low number replaced with another and saved. The Settings rows, the Numbering rows and the Estimate or Quote screens load their numbers with a task keyed on the profile's prefixes, Next Numbers and `settingsStamp`. Identifiers: `settings-next-estimate`, `settings-next-invoice`, `prefix-<kind>`, `next-<kind>`, `numbering-row-<kind>`, `numbering-preview-<kind>`, `numbering-note-<kind>`, `numbering-problem-prefix-<kind>`, `numbering-problem-next-<kind>`, `numbering-use-<kind>`, `numbering-save`, `numbering-cancel`.

Currency lists `Locale.commonISOCurrencyCodes`, the currencies in use today, A to Z by their name in the user's language, with the system's name lower-cased after the first word (US dollar); the title bar stays while searching. Template thumbnails and the full-size preview are laid out afresh by `AppModel.templateSource` on the paper size in Settings; Use pops back to the list.

The letterhead on Company (PROF-07) is drawn from `PageModel`, not as a second native header. `DocumentRenderer.letterhead` lays out a page of the sample job with the profile's details, keeps only the company's blocks and the header rule, and draws the part of page one from the top margin to the rule and from the side margin to the edge of the company column (`TemplateSpec.Header.documentWidth`), as a picture at 3x, off the main thread. The company block does not depend on the document beside it, so no document is read; a Services test compares the blocks with the full page's in every template. `CompanyLetterhead` reads only the saved `CompanyProfile`, through `CompanyDetails` (an Equatable value that is its task's id), so typing redraws it after `SaveScheduler` has written and never on a keystroke. Tapping it flushes the scheduler, then `Router.openCompanyPreview()` pushes `SettingsRoute.companyPreview` on the settings path or, when Company is a sheet over a document, on `Router.companySheetPath`, which is emptied when the sheet closes. `AppModel.companyPreview` uses the Template screens' source (`templatePreviewSource`) with the company block and logo replaced by today's; the labor word stays the document's own, since Company does not set it. Nothing stored is read as a PDF or changed.

`SocialSecurityNumber.hasItsShape` (OutLoudDomain) decides the note under ID Numbers (PROF-02). It looks at the typed text only and is never logged.

Drafts' list miniatures are drawn from the settings, so their rows also wait on `AppModel.settingsStamp`, which counts settings changes in this run.

About: Help and Support and Privacy (both open `SupportPage` addresses in the browser; the privacy policy's is the owner's page on the Driftwood Studios site, the support one is a placeholder until the owner sets it), Share Diagnostics, Acknowledgements (the text of Arimo-OFL.txt through `DocumentFonts.licenceText`) and Version, which reads 2.0 (1) and adds Core test or Full test from the build variant (VOICE-87). The fixtures' profile now carries a small invented logo drawn in code.

## 10. Design system implementation

### 10.1 Colors

All colors live in Assets.xcassets as named color sets with Any and Dark appearances, exposed through a Palette enum. Views never use color literals (VIS-01).

| Token | Light | Dark (proposed) | Use |
| --- | --- | --- | --- |
| ink | #0B2033 | #E6EDF3 | Primary text, Done buttons, voice button background, Owed to you total |
| accent | #1B5D8C | #6FB2E3 | Tint, New button, links, open-line outline |
| tint | #E0EAF3 | #16324A | New and voice-added line tint |
| background | #EEF2F6 | #08111A | List and page background |
| card | #FFFFFF | #111D28 | Rows and grouped content |
| separator | #DEE5EC | #1F2D3B | Hairlines |
| secondary | #4A5866 | #9BAAB8 | Secondary text |
| paid | #1E6B47 (fill #DCEFE4) | #6FCB98 (fill #173A2A) | The words Paid and Accepted; fill only for emphasis |
| due | #7A5410 (fill #F5ECD6) | #E0B062 (fill #3A2D12) | The words Unpaid and Expired |
| overdue | #93391C (fill #F7E8E2) | #EF8B6B (fill #3F1E15) | The word Overdue; fill on payment-focused detail screens |
| danger | #B42318 | #FF7A6E | Delete, validation errors |
| segmentSelected | #FFFFFF on #DDE5ED | #2A3B4C (text #E6EDF3) | Selected filter segment |

Values follow the Coastal Deep palette in the Styling Guidelines, which is the source of truth for colors. Dark values must pass the contrast check in section 12. The document page and PDFs always use the light paper colors (PLAT-05, PDF-07).

### 10.2 Components

- StatusLine(DisplayStatus): the status word in its color plus a detail in secondary text ("Unpaid · Due Dec 18"); no capsule; accessibility label spells out the status (LIST-04). StatusEmphasis adds a fill only on detail screens where the status is the task.
- AmountText: right-aligned, tabular figures (.monospacedDigit()), so amounts line up in lists.
- TotalBand: the Stone (#ECEAE6) band behind the total, drawn by the PDF layout engine, thumbnails and the editor page, never in app chrome. There is no rule above the totals (PDF-09; the earlier ChambrayRule is removed).
- PrimaryActionButton, SecondaryActionButton: at least 52 points tall (Styling Guidelines 2.5); every other target at least 44 points; Dynamic Type aware.
- UnitPicker and CategoryPicker: grids that switch to vertical stacks at accessibility sizes.
- ThumbnailView: fixed aspect ratio, dashed border for drafts.
- Typography: system text styles only (.body, .headline, .caption) so Dynamic Type works everywhere (VIS-02).

### 10.3 Bars

Bars are the system's, with its glass (VIS-04; Styling Guidelines section 11; owner, December 18).

- System toolbars and toolbar items first. `safeAreaBar` only where a toolbar cannot do the job: a sheet's pinned actions, and the editor's and Preview's main buttons, which are full width and 52 pt tall.
- `.glassProminent` with the accent tint for the one main action in a bar; `.glass` with an accent-colored label for other labelled buttons. Icon-only items in the top bar get no tint from the app.
- No `.background`, `Divider` or `.shadow` on a bar. The scroll edge effect is left on automatic.
- As built (December 18), in `DesignSystem/Buttons.swift`: `BarLabel(_:systemImage:)` is a bar button's symbol and title, an HStack and not a `Label`, because a toolbar draws a `Label` as its symbol alone whatever its label style; `barMainAction()` is `.glassProminent` with the accent tint; `barLabelledAction()` gives the label the accent color and leaves the glass to the bar. New on Documents is a toolbar item with `BarLabel` and `barMainAction()`, after a flexible `ToolbarSpacer`. Preview in the editor (`bottomBar`) and Finalize in Preview (`finalizeButton`) are in a `safeAreaBar` with 16 pt side padding and no background or divider; their labels take `pinnedBarLabel(fills: true)`, which gives the headline font, the bar's width and a height that brings the glass button to 52 pt or more; Describe the Job takes `pinnedBarLabel()` and `barLabelledAction()`, which also sets `.glass`. Preview is the word alone. The dialog for Finalize stays on the button; the unfinished-lines and missing-name sheet moved to the screen.
- `PrimaryButtonStyle` and `OutlinedButtonStyle` are for buttons in the content only: empty-state cards, the action pair on a finished document, and sheets' in-content buttons.

---

## 11. Localization

- All strings, including PDF labels, live in Localizable.xcstrings with comments for translators. Plurals use the catalog's plural variations (for example "%lld unpaid invoices").
- PDF labels are looked up in the app's language when the document is finalized. The stored PDF is never redrawn, so a document stays in the language it was issued in (PDF-08).
- Formatting uses FormatStyle: Decimal.FormatStyle.Currency(code:locale:) for money, Date.FormatStyle for dates; parsing uses DecimalInput (section 4.4).
- Paper Size is set once at first launch from Locale.current.region: Letter for US, CA, MX, CO, CR, GT, SV, HN, NI, PA, DO and PH; A4 for every other region (PDF-02). There is no automatic value, and later region changes are ignored.
- Search folding is diacritic-insensitive, which matters for Spanish names (LIST-08).
- A pseudo-localization scheme in Xcode (double-length strings and accented characters) runs in UI tests to catch truncation (L10N-03).
- Spanish later (L10N-04): translations, Spanish number forms and markers for TextTidier, a Spanish TradeWords table, a Spanish training corpus and tagger model, and Spanish examples in the Apple model instructions. TextTidier is structured as per-language rule sets and the tagger is one model file per language, so Spanish is an addition, not a rewrite.

---

## 12. Accessibility

- Every interactive element has an accessibilityLabel; rows combine children into one element with label "Invoice INV-0042, Rosa Kettering, $820.00, Unpaid, 4 days" and custom actions for Mark Paid (or Mark Unpaid) and Share (A11Y-02).
- DocumentPageView exposes each line region as an accessibility element ("Line 2, Lumber, Materials, flat rate, $500.00") with an activate action that opens the sheet.
- Dynamic Type: all text uses text styles; layouts switch from HStack to VStack with ViewThatFits or dynamicTypeSize checks at accessibility sizes (A11Y-01). The editor page uses text styles like the rest of the app; a PDF on screen scales as one piece and supports zoom.
- Reduce Motion: scroll-to-line and sheet transitions use .animation(nil) or fades; the listening indicator is static (A11Y-04).
- Contrast: a unit test computes WCAG contrast from the asset catalog values and checks 7:1 for primary text and amounts (ink on background and on card) and 4.5:1 for every other text pair in section 10.1 (A11Y-03, Styling Guidelines 2.5).
- Xcode accessibility audits (performAccessibilityAudit in UI tests) run on each main screen.
- The Undo message (`ToastHost`) stays 5 seconds. While VoiceOver or Switch Control is running it stays 15, and it does not leave while it has accessibility focus (`@AccessibilityFocusState`). Reduce Motion behavior is unchanged. iOS gives an app no way to tell that Voice Control is on, so with it alone the message keeps 5 seconds: a known limit (A11Y-02; December 18).

---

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

## 14. Testing strategy

### 14.1 Test pyramid

| Level | Tool | Scope | Runs |
| --- | --- | --- | --- |
| Unit | Swift Testing | Domain (all), Persistence store operations on in-memory containers, layout engine measurements, cleaners, file naming, CSV | Every change |
| Snapshot | XCTest with custom image comparison | PDF templates (one-page, multi-page, long words, emoji, every optional field on and off, grayscale), list rows, status lines | Every change |
| UI | XCTest UI tests | Acceptance scenarios A to D, F, G, I and J with -seedFixtures and an in-memory store (E, voice, and H, sync, are run by hand on devices) | Every change on main |
| Performance | XCTest metrics | Launch, list scroll, search with 5,000 documents (lines and notes included), preview render, 200-line editor scroll, 10-page preview and finalize (PERF-08 to PERF-10) | Nightly |
| Device | Manual matrix | Sync (scenario H), voice on eligible and ineligible devices, iPhone Duo poses (folded, open held wide, open held tall, half folded, Split View), accessibility | Before each TestFlight |

### 14.2 Key unit test suites

- MoneyTests: rounding at half cents, 1 × 1.005 twice equals 2.02, zero prices, large values at the 9-digit limit, currencies with zero minor units.
- TaxTests: base 500.00 at 6.625% equals 33.13; mixed taxable lines; tax disabled; rate change on draft but not finalized.
- DecimalInputTests: en_US and es_MX inputs, pasted currency strings, negatives rejected, trailing separators.
- StateMachineTests: every row of the transition table, every disallowed transition, confirmation flags.
- NumberingTests (rewritten December 18): the first unused number (an empty set, a run of used numbers, a start inside a run, a start above everything, another prefix's numbers not counted), parsing (leading zeros, 7 and 8 digits, a longer saved value, digits in other scripts, pasted text), the prefix rules and the typed filter, the default estimate prefix, padding past 9999. NumberingSheetTests: unchanged values, the lower-than note, skips with its count and singular, a used number with its next free number, a changed prefix with an unchanged number, an unchanged invalid field that does not block the other.
- Persistence, numbering: DocumentStoreTests (finalize skips used numbers, a new prefix from 1, void, replaced and deleted numbers still used, draft-conversion undo both ways, the purge and Delete Now retiring a number, a version draft retiring nothing, resetTestData, the same number under two prefixes not a duplicate); ProfileEditingTests (the one save, a used number refused with nothing written, a number taken meanwhile, prefixes, the other type's past prefix, an old value that does not block, term and prefix, the Estimate or Quote choice numbers); ProfileAndSearchTests (merge by the later edit, the same winner from both sides); SchemaTests' field list.
- UI, numbering: SettingsTests `testNumbering`, `testNumberingCancelAndBack`, `testNumberingPrefix` and `testNumberingSaysQuotes`; LifecycleTests `testInvoiceFromADraftEstimate` expects EST-0019 again after Undo. Services: the page snapshot `classic-longest-number` (two pages, `ABCDEF-9999999 v12`) and a file-name check with the same number.
- App-wide edge cases (December 18). Domain: DateTests (the suite Calendar days (D1, D4): ordering and the stored number, adding and counting days, conversion in a named calendar, a Buddhist or Japanese calendar still giving a Gregorian day, written dates; the due day staying January 2 from New York to Los Angeles and London; today as the device's day), DecimalInputTests (misplaced grouping, grouping that groups, comma-decimal regions, digits in other scripts), TaxTests (on with no rate), FinalizePromptTests (the device-date note), SourceTaxTests, TextRulesTests (the limits, characters not bytes, one-line and block clean-up, the three-decimal rate). Persistence: EdgeCaseTests (search by words, phone digits, number forms and totals; Undo refused after another change and for a document that is gone; a failed finalize leaving the picked date; clean-up and limits on a draft and on the profile; the tax label; tax on with no rate; the store written before December 18; the owed sort by day; a status dated by the device's day; Paid On with Undo; the newest issued document; an invoice's tax against its estimate's; a newer estimate version; changed business details) and ScaleTests (search and customer suggestions at 5,000 documents). Services: RoundCTests (other scripts, unbroken runs, the stamps on both pages on Letter and A4, the largest peso total), the diagnostics report with no store (LogoAndDiagnosticsTests), and the page snapshots `classic-three-decimal-rate`, `compact-three-decimal-rate`, `classic-buddhist-calendar`, `classic-other-scripts`, `classic-largest-pesos` and `compact-largest-pesos` (the Round C results are in Steps still to do, Round 32). UI: LifecycleTests `testPaidOnChangesThePaidDayWithUndo`, `testFinishedDocumentWithoutItsPDF`, `testEditorClosesWhenItsDraftIsDeleted` and `testStoreThatDidNotOpenThenTryAgain`; SettingsTests `testTaxOnWithNoRateAddsNoTax`, `testInvoiceTaxAgainstItsEstimate` and `testBackFromSalesTaxKeepsTheTypedRate`. Not automated: the editor closing after a finalize elsewhere, That Undo is no longer available. on screen, the background task, the shared-folder clean-up, the log line, the out-of-space message, and the Undo message's time with assistive technology (Steps still to do, Round 32).
- StatusCalculatorTests: due today, due yesterday, due on receipt, expired estimates, accepted and declined estimates past valid-until stay accepted or declined, time zone boundaries.
- TextTidierTests, NumberReaderTests, LineBuilderTests and LineVerifierTests: parameterized tables covering every number form, marker, correction and check in sections 4.9 and 4.10. Reader scoring on the real set is in section 14.3.
- LineVerifierTests also cover hostile reader output: NaN, negatives, out-of-range numbers, empty descriptions, flat items with quantities, and numbers not present in the words.
- ProfileMergeTests and DuplicateNumberDetectorTests on in-memory containers.

### 14.3 Describe the job: test sets, quality bars and training

A path ships only where it meets these bars on real descriptions. Generated examples are never used to grade.

**Test sets**

| Set | Contents | Used for |
| --- | --- | --- |
| Real text set | At least 200 real descriptions as the recognizer wrote them, each with the correct lines written by hand. Never used for training. Refreshed each round. | Grading every reader |
| Real audio set | The same descriptions recorded in three conditions: quiet room, vehicle, job site with tools running | Grading speech and the whole chain |
| Rule fixtures | Every row of the NumberReader, TradeWords, marker and LineBuilder tables, plus the VOICE-07 and VOICE-12 acceptance phrases | Unit tests |
| Generated set | section 14.3 | Training the tagger only |
| Synthetic audio | Generated voices mixed with recorded job-site noise | A wider, cheaper regression check; not a bar |

**Bars (proposed starting points)**

| Measure | Bar |
| --- | --- |
| Lines exactly right (description sensible, category, unit, quantity, price) | 85% or more of lines, for whichever reader ships on a tier |
| Quantities and prices right where present | 97% or more |
| Invented or divided prices | 0 |
| Wrong number shown without a mark | Fewer than 1 in 100 lines |
| Words right, quiet room / job site | 95% / 85% |
| Numbers right, quiet room / job site | 98% / 92% |
| Done Talking to lines on screen | Under 1 second on the slowest tier (iPhone 11) |
| Words lost in any failure path | 0 |

**Automated tests**

- **Unit:** TextTidier, NumberReader, MoneyAnchoredReader, LineBuilder and LineVerifier run on a Mac with no device, on every build.
- **Reader scoring:** a test target runs the yardstick labeller, the trained reader and (on a T4 device) the Apple model over the real text set and prints the bars. A build whose score drops does not go out.
- **Audio chain:** the real audio set is fed as files through each speech engine, then the tidy step and reader, and scored end to end. Run on one device per tier before each TestFlight round.
- **Determinism:** the same words converted 20 times must give identical lines.
- **Privacy:** the logging test in section 7.5.

**Device and iOS matrix**

| Tier | Test device | iOS |
| --- | --- | --- |
| T1 | iPhone 11 or SE 2nd generation | 26 and 27 |
| T2 | iPhone 13 or 14 | 26 and 27 |
| T3 | iPhone 15 Pro or later with Apple Intelligence off, and again while downloading | 26 and 27 |
| T4 | iPhone 15 Pro or later with Apple Intelligence on | 26 and 27 |
| iPad | One without and one with Apple Intelligence | 26 and 27 |

The T4 rows are re-run on each iOS release and beta, because Apple's model changes with the system; the result sets `ModelPolicy.allowed` for that version.

#### Training pipeline for the tagger

The tagger is trained on generated examples and graded only on real ones. Generation and training happen on a Mac; nothing in the shipped app calls a server.

**Loop**

1. **Collect the recognizer's style.** About 50 real transcripts from the first voice build show how each engine writes numbers, money and punctuation. Generated text must look like this, not like typed prose.
2. **Generate, answer first.** Start from correct lines (item, category, unit, quantity, price). Render each set of lines into many spoken versions. Because the lines exist first, every token's label is known and correct.
3. **Tidy with the app's own code.** The generator runs TextTidier, so training tokens match what the app will see.
4. **Train** with Create ML (section 4.9), holding out 10% of generated data for validation.
5. **Grade** on the real text and audio sets against the yardstick labeller and the Apple model (section 14.3).
6. **Ship to TestFlight and harvest misses.** Testers' Send This Description reports show what failed. Each kind of miss becomes a new cell in the grid. Repeat.

**Generation grid**

| Dimension | Values |
| --- | --- |
| Kind of business | Carpentry, electrical, plumbing, painting, landscaping, roofing, HVAC, handyman, cleaning, dog grooming, tutoring, photography, catering, auto detailing, bookkeeping |
| Charges per description | 1, 2 to 3, 4 to 7, 8 to 15 |
| Word order | Quantity-price-item, item-price-quantity, price first, item then "that was", quantity and price in separate sentences, refer-back |
| Number forms | Every row of the NumberReader table |
| Rate or total | Per hour, per day, each, per foot, per square foot, flat, count with a flat total, rate without quantity, quantity without price |
| Speech habits | Filler, restarts, corrections, computed totals, grand totals, ranges, vague amounts, asides |
| Not lines | Tax, discounts, deposits, customer and address, scope remarks, other units |
| Recognizer quirks | No punctuation, wrong sentence breaks, split trade words, sound-alike numbers, dropped small words |

First training run: about 5,000 examples spread evenly over the grid, growing toward 20,000 as misses show gaps. These sizes are starting points, not measured needs.

**File format**

```json
{ "tokens": ["treads","were","62.50","i","needed","4","of them","and","labor","was","6","hours","call it","85","an hour"],
  "labels": ["B-ITEM","O","PRICE","O","O","QTY","BACK","O","B-ITEM","O","QTY","UNIT","O","PRICE","PER"],
  "lines":  [{"description":"Treads","category":"materials","unit":"each","quantity":4,"price":62.5},
             {"description":"Labor","category":"labor","unit":"hours","quantity":6,"price":85}],
  "cell": "carpentry/2-3/item-price-qty/digits/rate/referback" }
```

`lines` is not used by Create ML; it lets the scoring test check that LineBuilder turns the labels back into the intended lines, which catches generator mistakes.

**Collecting the real sets**

The real text and audio sets come from working business owners, not the team (VOICE-83). Before outside testers have Describe the job, 10 to 20 people in different trades and services record voice memos of real jobs outside the app, with written consent; the same descriptions are then re-recorded in the vehicle and job-site conditions. From round V0 on, Send This Description reports add to the text set. The steps, consent wording, labelling and retention are in Design/Describe the job real test set plan.md.

**Known limits**

- Generated text cannot teach how microphones and recognizers fail. The real audio set and tester reports cover that.
- A model can learn the generator's habits. The defences are many phrasings per cell, real misses fed back into the grid, and grading only on real data.
- Tester reports contain real customer details. They are used to write new grid cells and test cases with the names and addresses replaced, and the originals are deleted after 90 days.

### 14.4 Sync testing

Sync is tested manually on two signed devices per Requirements scenario H, plus these cases: creating profiles on two devices before first sync (merge), offline finalize on two devices (duplicate flag), account sign-out, sign-in to the same account and sign-in to a different one, a draft edited on one device while it is finalized offline on another and the same draft finalized offline on both (SYNC-06), a third device joining with 500 documents (download and thumbnails), and deletion propagating to Recently Deleted on the other device. Numbering adds (December 18; the merge rules are built and tested in the store, the two-device runs are M9): Next Number lowered on one device while the other holds an older, higher value (the later edit wins); two devices setting different prefixes offline (the later edit wins and documents keep the prefix they were given); a device without the other's documents going lower into their numbers (duplicates flagged after sync); the same kind and number under two prefixes (not a duplicate); a number retired on one device retired on both; a new install finalizing before its first fetch (see M9 in section 16); and signing out or changing account, where each account has its own profile and retired numbers. Calendar days add one case (December 18): the same invoice on two devices in different time zones shows the same due day on both and turns Overdue by each device's own day.

---

## 15. Build, release and operations

### 15.1 Continuous integration

Until the owner's developer account exists, there is no Xcode Cloud. `Scripts/ci.sh` runs the Pull Request steps on a Mac (lint, Domain and Persistence tests on the Mac, a Release build with warnings as errors, Services tests and UI tests in the simulator) and stays as the way to reproduce a CI failure. `ci_scripts/ci_post_clone.sh` runs the lint in Xcode Cloud. Package tests run through each package's own scheme, because a local package's test target cannot be added to the app scheme from the command line; the Xcode Cloud workflows need one test action per package as well as the app scheme.

Xcode Cloud runs three workflows: Pull Request (build, unit and snapshot tests), Main (adds UI tests and archives a TestFlight build to internal testers) and Nightly (performance tests and reader scoring on the real text set, which needs no device). The audio chain and the device matrix cannot run in Xcode Cloud; they are a manual step before each voice build, with a record kept (VOICE-86).

### 15.2 Versioning

Marketing version starts at 2.0.0 to continue from the v1 project lineage; build numbers come from Xcode Cloud. The schema version (section 5.5) is independent of the marketing version.

### 15.3 Privacy deliverables

- PrivacyInfo.xcprivacy declares no tracking, no collected data types, and the required-reason APIs used (UserDefaults for device preferences; file timestamp APIs if used by the export or cache code; disk space APIs if ERR-02 reads free space).
- App Store privacy label: Data Not Collected (PRIV-01).
- Data protection: files use the default complete-until-first-user-authentication class.

### 15.4 CloudKit schema deployment checklist

- Schema reviewed against section 5.2 rules.
- Development environment schema generated by running the app with every model and every property populated at least once (initializeCloudKitSchema equivalent during development).
- Two-device sync test passed in development.
- Schema review gate passed at the end of M2: every model and property the 2.0 release needs is in SchemaV1, including the ones only Describe the job uses (addedByVoice, needsNumberCheck).
- Before deployment: the six retired date properties (issueDate, dueDate, validUntil, paidAt, acceptedAt, declinedAt) and `LegacyDates` are removed from SchemaV1, so the production schema never carries them (18.4).
- Schema deployed to production in the CloudKit Console before the first TestFlight build of any kind. TestFlight builds always use the production environment, so this happens before wave 1 (M12), not at the end.
- After deployment: record that the schema is now additive-only, and that every future model change needs a new schema version. From the first tester build the rule is already: a new schema version with a migration stage, or release notes that state the reset (5.5, ENG-07).

### 15.5 Release checklist

- All Must requirements pass; Should requirements either pass or have a recorded deferral.
- Acceptance scenarios A to J pass on iPhone, iPad and iPhone Duo.
- Accessibility audit and contrast tests pass; VoiceOver walkthrough of scenario A done by a person.
- Performance targets PERF-01 to PERF-10 met on an iPhone 13-class device (PERF-06 on the slowest supported device).
- Describe the job met VOICE-84, VOICE-85 and VOICE-16 in round V3, with a test record for each device kind and iOS version (VOICE-86, VOICE-91).
- App icon (VIS-03) in place.
- The release-candidate build ran with testers for a week with no new blocking problem, and that exact build is the one submitted (section 15.6).
- Privacy manifest validates; the App Privacy answers in App Store Connect match PRIV-01.
- App Store Connect is complete: name, subtitle, description, keywords, category, price and countries, age rating, privacy policy address, support address, screenshots for iPhone and iPad made from the sample job, App Review notes and contact, and the Accessibility Nutrition Labels the app passes.
- The support and privacy pages are live at the addresses given in the listing.

---

### 15.6 Build variants and the Describe the job rollout

One codebase produces three kinds of build. Features are compiled in or out, never hidden at run time, which keeps every build within App Review guideline 2.5.19 on hidden or dormant features.

| Build | Describe the job | Send This Description | Reader switch for testers | Version label in Settings |
| --- | --- | --- | --- | --- |
| Core test | Compiled out | No | No | 2.0 (n) · Core test |
| Full test | In | Yes | Yes: trained reader or yardstick, with or without second opinion | 2.0 (n) · Full test |
| App Store | In | Compiled out | Compiled out | 2.0 (n) |

Compilation conditions: `VOICE` (the feature), `TESTER_TOOLS` (sharing, the reader switch and Reset Test Data). Core test builds contain no microphone purpose string and never ask for the microphone. They start no speech asset download (VOICE-25), and a UI test fails any core build that shows the Describe the Job button, its Settings group or a microphone prompt. Their editor keeps Preview in its shipping position with the Describe the Job space empty (VOICE-87).

**Reset Test Data (VOICE-92; December 18).** A row in Settings › About inside `#if TESTER_TOOLS`, so it is compiled out of the App Store build. It asks first in the standard confirmation, with the count from `documentCount()` and the device's name from `DeviceWords` (Erase all 12 documents on this iPhone?), then calls `DocumentStore.resetTestData` (section 5.8) and drops the in-memory thumbnails. It is offered only while storage is Only on This Device; storage is always that until M9, so for now the row is always shown in tester builds. As built: the tester variant compiles (`VARIANT_CONDITIONS=TESTER_TOOLS`), but the row has no UI test, because UI tests run the Core test variant, and it does not yet clear the Describe the job words file (VOICE-72), which does not exist in code until the voice rounds (Steps still to do, Numbering round).

**Voice rounds in TestFlight**

| Round | In the build | Testers | Exit |
| --- | --- | --- | --- |
| V0 Collect | Both speech engines, tidy step, yardstick labeller, verifier, Check this number, TranscriptStore, Send This Description. Second opinion off. | Internal, on T1, T2 and T4 devices | No words lost in any failure path; about 50 real transcripts collected; real test set started; engine choice per tier measured |
| V1 Trained reader | TaggedReader as the reader, with the tester switch to compare it against the yardstick; automated audio chain | Internal | It meets the bars on the real text set; otherwise retrain and repeat the round |
| V2 Second opinion | Apple model behind the verifier on T4, iOS 26 and 27 | Internal with T4 devices | It beats the basic reader with no more number errors, or stays off for that iOS version |
| V3 Outside testers | The winning setup | 5 to 15 outside testers on real jobs | section 14.3 bars met on real descriptions for two weeks |
| RC Release candidate | The App Store build itself, tester tools compiled out, distributed through TestFlight | Every tester | One week with no new blocking problem; that exact build is submitted |
| App Store | Same code with tester tools compiled out | Everyone |  |

It is acceptable to launch without the second opinion if the trained reader alone meets the bars. If it does not, the launch waits (VOICE-91); the yardstick labeller ships as the reader only by an explicit decision. The App Store release always includes Describe the job.

**Running the test waves**

- The App Store build is a third variant, so it is tested as itself: the release candidate goes to every tester through TestFlight, and the build that passes is the build submitted. No new build is made for submission.
- TestFlight builds stop working 90 days after upload. Upload a build at least every two months while testing runs.
- Testers' documents carry into the released app, because test and release builds share the bundle ID and iCloud container. Every schema change after wave 1 starts is therefore a production change (section 15.4), and the tester notes say that real jobs are safe to enter.
- One notes file in the repository gets an entry per build: what changed, known problems and, for voice builds, the reader version and its scores beside the yardstick's (VOICE-90).

**Build order**

1. TextTidier and NumberReader with fixtures.
2. MoneyAnchoredReader, LineBuilder, LineVerifier with fixtures.
3. SpeechCaptureService with both engines; TranscriptStore.
4. VoiceModel and the screens, including Check this number, words-to-line and the discard question.
5. Tester tools and the scoring test target.
6. Generator, first training run, TaggedReader (the release reader).
7. ModelReader as second opinion and ModelPolicy.

### 15.7 Operations after launch

There is no server and no analytics, so these are the only ways problems are found and fixed.

- **Support.** The listing's support address and the About screen lead to one support page with a way to make contact (Apple requires one). No staffed inbox is planned: publicly it is "the support team", and no reply time is promised. Share Diagnostics (section 13.3) is what a user is asked to send.
- **Ratings.** PLAT-07: a small RatingPrompt in OutLoudServices calls StoreKit's review request when the Router returns to Documents after a finalize, if at least three documents are finalized and this app version has not asked before. The last version asked is a device preference in UserDefaults. No result is read or stored.
- **Releases.** The first release and each update use phased release, so a bad build can be paused. A point release (2.0.1) follows the same path as any build: tests, release candidate through TestFlight, submit.
- **Each new iOS version.** Re-run scenario I in Device Hub (ADAPT-05) and the T4 rows of the device matrix. The Apple model stays off on an iOS version until it has been measured there and an app update allows it (VOICE-65, ModelPolicy).
- **TestFlight stays open** for a small group after launch, so fixes can be tried on real jobs before release.

---

## 16. Delivery plan

Work is organized as vertical milestones. Each ends with something runnable and a test suite that stays green. They are listed in build order: the core app first (M0 to M6, M8 to M11), then wave 1 of TestFlight (M12), then the Describe the job rounds as wave 2 (M7a to M7c), then release (M13). Milestone numbers are kept from earlier versions of this plan, which is why M7 comes after M12. The Describe the job code in OutLoudDomain (tidy step, number reader, line builder, verifier) has no screens and can be written any time after M1.

| Milestone | Scope | Exit criteria |
| --- | --- | --- |
| M0 Project | Repository layout, packages, build settings, CI, palette, String Catalog, privacy manifest | Empty app builds with zero warnings in CI |
| M1 Domain and spikes | All Domain types and tests; spikes for Decimal through CloudKit, switching sync mode in place, what happens to the local store on iCloud sign-out and account change (section 6.2), whether sync events and errors such as a full iCloud account can be observed (SYNC-02), SpeechAnalyzer streaming, Foundation Models typed output | Domain tests pass; spike findings recorded in this document |
| M2 Persistence | SchemaV1, StoreFactory, DocumentStore operations, profile singleton, search field, purge | Store tests pass on in-memory containers; schema review gate passed (15.4) |
| M3 Document list | List, rows, status lines, thumbnails placeholder, search, filters, Owed to you, Mark Paid and Mark Unpaid, New sheet, empty states, sample estimate | Scenario rows from LIST requirements pass with fixtures |
| M4 Layout engine and PDF | TemplateSpec, layout, PDF renderer, Classic and Compact templates plus a third, total band, page-one rule, snapshots, thumbnails | Snapshot suite green including multi-page |
| M5 Editor | Page view, line sheet, validation, saving, reorder, delete with undo, Job Details, address completion | Scenario A to preview works on iPhone |
| M6 Lifecycle | Finalize, finalized card, numbering, issued view, estimate and invoice states, new version, void, Recently Deleted, conversion | Scenarios A to D and G pass |
| M8 Settings and profile | Profile, logo cropper, tax, terms, numbering settings, paper and currency | Scenario F passes |
| M9 Sync and export | CloudKit configuration, first-launch iCloud choice, mode switching, remote change coordinator, status, duplicate detection, export. On a new install with iCloud on, the first finalize waits until the first fetch has finished, so a device does not start again at 0001 before its documents arrive (recorded December 18 with the numbering change; not built yet). Recorded December 18 with the app-wide edge cases: sync inherits calendar days, so two devices in different zones agree, and export by date range uses the stored issue day (6.4, 7.8); the profile merge takes the later value field by field (5.6); a document that arrives before its PDF, and an Undo overtaken by another device, are already handled (6.4); the full recovery screen replaces the small one (ERR-06) | Scenario H passes on two devices |
| M10 Adaptive layout | Split view, inspector sheet, scene storage, keyboard shortcuts, toolbar items with titles and priorities, iPhone Duo poses in Device Hub and on a device | Scenario I passes |
| M11 Quality | Accessibility, pseudo-localization, performance work, diagnostics | Scenario J and performance targets pass |
| M12 Core beta (wave 1) | CloudKit production deploy (15.4); core test builds without Describe the job, to internal testers and then outside testers (VOICE-87); fixes | Testers complete scenarios A to D and F to J; no open problem that loses data |
| M7a Voice round V0 | TextTidier, NumberReader, LineBuilder, LineVerifier, yardstick labeller; SpeechCaptureService with both engines; TranscriptStore; voice sheet and Check the Lines; tester tools and the scoring target | No path loses words; about 50 real transcripts collected; real test set started |
| M7b Voice round V1 | Generator, training runs, TaggedReader; automated audio chain | The trained reader meets the bars on the real text set (VOICE-84) |
| M7c Voice rounds V2 and V3 | ModelReader and ModelPolicy; outside testers on full builds | Scenario E passes on every device tier; the bars hold for two weeks (VOICE-91) |
| M13 Release | Release candidate through TestFlight (15.6); App Store listing, review and release | Release checklist (15.5) complete |

---

## 17. Requirements traceability

| Requirement area | Primary components |
| --- | --- |
| PLAT | Project setup (section 3), design system (10) |
| LIST | DocumentListView, DocumentRowView, DocumentThumbnailView, ThumbnailCache, DocumentQueries, StatusCalculator |
| NEW | NewDocumentSheet, EstimatePickerView, DocumentStore.convertToInvoice and duplicate, EditorModel (uninserted document) |
| EDIT, LINE | EditorView, EditorModel, DocumentPageView, LineSheet, LineKeyboardBar, LineFields, LineStatusWords, LineDraft.isComplete and nextEmptyField(after:), LineValues.missingFields, LineUnit.choices(for:), SaveScheduler, DecimalInput, AddressCompleter |
| VAL | LineValidator, EditorModel.previewTapped, TextLimit, TextRules |
| MONEY, TAX, DATE | Money, RateFormatter, Totals, TaxSettings, SourceTaxOffer, PaymentTerms, ValidityPeriod, CalendarDay, DayWords, EndDateResolver, StatusCalculator |
| NUM | DocumentNumber, NumberAllocator, PrefixValidator, NumberingSheet, NumberingQueries, DocumentStore.finalize and saveNumbering, DuplicateNumberDetector, NumberingView, NumberingSheetView |
| LIFE | StateMachine, DocumentStore operations (setPaidDay and undoPaidDay among them), IssuedDocumentView, PaidOnSheet, RecentlyDeletedView, PurgeJob |
| SEND | PreviewView, PDFRendererService, FileNamer, share presentation |
| PDF | DocumentLayoutEngine, TemplateSpec, PDFRendererService, StatusStamper |
| VOICE | VoiceSheet, CheckLinesView, VoiceModel, SpeechCaptureService, TranscriptStore, TextTidier, NumberReader, LineBuilder, TaggedReader, MoneyAnchoredReader, ModelReader, ModelPolicy, LineVerifier; build variants (15.6) |
| PROF | ProfileStore, CompanyProfileView, CompanyLetterhead and CompanyPreviewView (DocumentRenderer.letterhead), SocialSecurityNumber, LogoCropperView, LogoProcessor, CompanySnapshot |
| SET | SettingsView, CompanyProfile settings fields, @AppStorage device settings |
| DATA, SYNC | SchemaV1, OutLoudMigrationPlan, StoreFactory, AppModel.setSyncMode, first-launch setup, SyncStatusMonitor, RemoteChangeCoordinator |
| EXP | ExportService, CSVWriter |
| ADAPT | RootView split view, Router, inspector line sheet, @SceneStorage, OutLoudCommands |
| L10N | String Catalog, FormatStyle usage, DecimalInput, Search.fold, per-language TextTidier rules and tagger models |
| A11Y, VIS | Design system components, Palette, contrast tests, accessibility audits |
| PERF | Thumbnails (TD-09), search field (TD-06), SaveScheduler, signposts, performance tests |
| PRIV | Privacy manifest, audio session handling, device-only TranscriptStore, no description text in logs |
| ERR | AppError, ErrorCenter, FailureKind and AppModel.attempt, StoreFailureView, DiagnosticsReport, DocumentStore transactions |
| ENG | Package structure (TD-01), Router (TD-10), test strategy (section 14) |

---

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

**The paid date (M4, LIFE-11).** `DocumentStore.setPaidDay(_:to:today:now:)` changes `paidDayRaw` on a paid invoice, refuses a day before the issue day or after today, and returns a `PaidDayReceipt` holding the earlier day; its Undo, `undoPaidDay`, applies only while the invoice is still paid with the new day (the same rule as L2). Paid On… is in the More menu and the row menu of a paid invoice and opens a sheet with a graphical date picker limited to the issue day through today. Choosing a day saves and closes; the sheet has Cancel and no Save. Mark Paid is unchanged.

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

## 19. Design decision record

| ID | Decision |
| --- | --- |
| TD-01 | Local Swift packages enforce the four layers |
| TD-02 | Decimal money with explicit half-up rounding; currency carried with every amount |
| TD-03 | Numbers allocated at finalize from the local store, as the first unused number at or above Next Number; cross-device duplicates detected, never auto-fixed (reworded December 18) |
| TD-04 | SwiftData with CloudKit private database mirroring |
| TD-05 | Company profile as a fixed-key singleton merged on launch and remote change |
| TD-06 | Denormalized, case- and accent-folded search field |
| TD-07 | Sync on by default; one-time iCloud choice; mode switchable in place without restart |
| TD-08 | One measured layout (PageModel) for the preview and the PDF; the editor page is native SwiftUI sharing DocumentStyle, labels and totals |
| TD-09 | Stored thumbnails decoded off the main thread with a memory cache |
| TD-10 | NavigationSplitView with a single Router for all navigation |
| TD-11 | New and existing lines use the one LineSheet over the page; Add Line Item adds an empty row (held outside the content until it has something in it) and opens the sheet on it; no Done, Cancel or Add Line (revised December 16; earlier a full-height NewLineSheet) |
| TD-12 | The app's own basic reader runs on every device and every conversion, and drives the live tray; the Apple model is only a checked second opinion (4.9, 7.5) |
| TD-13 | The basic reader is a trained word tagger (Create ML, NLModel) with our own number reader and line builder; a rule labeller is kept as yardstick and emergency fallback only (4.9, 14.3) |
| TD-14 | Every number on a line must be found in the words; our code does the arithmetic; doubtful numbers are flagged (4.10) |
| TD-15 | The words of a description live in a device-only TranscriptStore, never in the synced document (7.5) |
| TD-16 | Two speech engines behind one service: SpeechTranscriber where available, DictationTranscriber on older hardware (7.5) |
| TD-17 | Labor or Time is a synced display word over one stored category (LineCategory.labor); PDFs take the word at finalize (9.9) |
