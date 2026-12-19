# Out Loud Invoicing: requirements still undefined

December 12, 2026. A copy of the Claude Doc of the same name: https://claude.ai/artifact/FFcUUNamyLXhrQEWEUWMaF. If the two differ, the Claude Doc may have the owner's comments or edits; check it first.

## Summary

**December 13 update:** a later review of the whole folder found further gaps, mostly in sync, testing and App Store preparation. The fixes that needed no decision are in Requirements 1.27; the open ones are in `Claude outputs/Out Loud Invoicing items waiting for the owner.md`. The list below is the December 12 round and is closed.

24 behaviors in the Requirements v2 (December 12, 2026) are still undefined or only implied, and there are 8 inconsistencies between documents. Each gap comes with a suggested default, so most can be settled with a yes. All 24 gaps were decided on December 12 and are marked Decided: seven in the Requirements 1.7 round and 17 in the 1.8 round. Of the 8 inconsistencies below, 1 to 6 and 8 are fixed, and 7 is for later.

The review covered every section of the Requirements, checked against the Technical Design, the Styling Guidelines and the golden screens. It does not repeat areas worked through in detail on December 12 unless something there is still open: finalize and share, versions, Describe the job, line items, address and customer entry, and estimate acceptance.

These five were settled first, because they affect data or what the customer receives. All five are decided and written into the Requirements (version 1.7), with screens 02, 11, 11b, 12c, 25g, 36, 38, 40 and 40b:

1. **Backup for Only on this iPhone users.** Deleting the app loses every document, and an export cannot be imported back.
2. **Invoice from an Estimate edge cases.** Draft estimates and estimates that already have an invoice can be picked, and no rule covers them. **Decided** (December 15, Requirements 1.53): option F, two groups with Already Invoiced behind a button, and empty states (NEW-04).
3. **Turning tax off with drafts that have taxable lines.** The requirements don't say what happens to those drafts.
4. **No company name.** Setup can be skipped, so a PDF can go out with no business name at all.
5. **Tax ID on documents.** Many places require a tax ID on invoices (including Mexico, the planned Spanish market), and the profile has no field for it.

## Gaps by area

| # | Area | What is undefined | Suggested default |
| --- | --- | --- | --- |
| 1 | Documents list (LIST-06) | Tapping Owed to you does nothing, and there is no way to see only the invoices still owed. | **Decided:** tapping Owed to you shows only unpaid and overdue invoices, with Showing 2 unpaid · Show all; no fifth filter (LIST-06, screen 05e). |
| 2 | Documents list (LIST-08) | Search does not look at line descriptions or notes, so "deck screws" finds nothing. | **Decided:** search also matches line descriptions and notes, and the row says what matched (LIST-08, screen 08b). |
| 3 | Creating (NEW-04) | Invoice from an Estimate lists draft estimates, which have no number and cannot be accepted. | **Decided (revised in 1.10):** draft estimates stay in the picker; choosing one asks once, then finalizes and accepts it, links the invoice with Re:, and offers Undo (NEW-04, screens 11c and 14e). |
| 4 | Creating (NEW-04) | An estimate that already has an invoice (not voided) can be picked again with no warning. | **Decided:** the picker shows Accepted · INV-0042, and choosing it asks with Open INV-0042 or Start another invoice (NEW-04, NEW-06, screens 11 and 11b). Revised December 15 (option F): such estimates sit behind an Already Invoiced button; one whose only invoice is a draft stays in the main list and reopens that draft (screens 11 to 11f). |
| 5 | Creating (NEW-07) | Duplicate does not say which date, terms, currency and version a copy gets. | **Decided:** a fresh draft with today's date and the default end date, same currency, no version or link, and a Copied from · Undo message (NEW-07). |
| 6 | Editor (EDIT-02) | The editor's More (…) menu on screen 14 has no defined contents. | **Decided:** Delete draft only, matching Preview's menu (EDIT-02, screen 14c). |
| 7 | Editor (EDIT-06) | With no company name (setup skipped), the page header and the PDF show no business at all. | **Decided:** with no name and no logo, the editor shows Add your business name (never printed) and the finalize confirmation adds a note with Add business name (EDIT-06, SEND-10, screens 12c and 25g). |
| 8 | Tax (TAX-05) | Turning tax off does not say what happens to drafts with taxable lines. | **Decided:** drafts drop tax at once with no alert, finished documents keep theirs, and lines keep their Taxable setting; tax stays off by default (TAX-01, screen 38). |
| 9 | Tax (TAX-03) | No rule for a tax-exempt customer. | **Decided:** per line; no exemption switch in 2.0 (TAX-03). |
| 10 | Tax (LIFE-04) | A new version of an older document does not say whether it uses its captured rate or today's setting. | **Decided:** a new version keeps its original's rate and label, with Use 7% or Remove tax under the totals (LIFE-04, screen 14d). |
| 11 | Payments | Partial payments are not covered: Mark Paid is all or nothing. | **Decided:** not in 2.0; Mark Paid means paid in full; deferred list (27.1). |
| 12 | Company profile (PROF-02) | No tax ID field, which many places require on invoices (RFC in Mexico, VAT, ABN). | **Decided:** two ID number rows with editable labels, Lic. and Tax ID by default, printed with the contact details (PROF-02, screen 36). |
| 13 | Company profile (PROF-02) | "Contractor license number" is trade wording for a wider audience. | **Decided with gap 12:** the ID number rows replace License number. |
| 14 | Company profile (PROF-02) | No website field. | **Decided:** an optional Website field, printed after the email (PROF-02, screen 36). |
| 15 | Data (SYNC-05, EXP-01) | Only on this iPhone has no backup: deleting the app loses everything, and an export cannot be imported. | **Decided:** a plain warning on screens 02 and 40, plus Last export, Export documents and a device-backup note in Settings › iCloud (screen 40b); a restorable backup is deferred (SYNC-05, EXP-01). |
| 16 | Describe the job (VOICE-02) | Interruptions while listening are not covered: a phone call, the app going to the background, or another app taking the microphone. | **Decided:** stop, keep the words and open Check the lines with a note and Talk more (VOICE-02, screen 20e). |
| 17 | Describe the job (VOICE-13) | No longest-recording limit. | **Decided:** stop at 3 minutes with a 30-second countdown (VOICE-02, screen 19c). |

## Cross-cutting gaps

| # | Area | What is undefined | Suggested default |
| --- | --- | --- | --- |
| 18 | Privacy (PRIV) | No app lock, though the app holds customer names, addresses and amounts. | **Decided:** no app lock in 2.0; the footer under Settings › About points to iOS Require Face ID (PRIV-05). |
| 19 | iPad (ADAPT-02) | How Describe the job, Preview and Settings sheets appear on iPad is not stated. | **Decided:** centered form sheets for Describe the job and the New sheet; Preview replaces the document pane; Settings was a form sheet; changed December 14 to pushed in the list's column (SET-05, ADAPT-02). |
| 20 | Keyboard (ADAPT-04) | No shortcuts for Preview, Share or Describe the job. | **Decided:** ⌘P Preview, ⇧⌘S Share, ⇧⌘D Describe the job, ⌘D Duplicate (ADAPT-04). |
| 21 | Performance (section 20) | No targets for large documents. | **Decided:** PERF-08 200-line editor at 60 fps, PERF-09 10-page preview under 2 s, PERF-10 10-page finalize under 3 s; no line limit. |
| 22 | Accessibility (A11Y-02) | What VoiceOver says while listening is not defined; reading every word aloud would talk over the user. | **Decided:** each new line announced once at low priority, no live words, and a summary when listening stops (A11Y-02). |
| 23 | Language (section 17) | Right-to-left languages are neither supported nor ruled out. | **Decided:** not supported in 2.0; layouts use leading and trailing (L10N-03). |
| 24 | Errors (section 22) | No message for a share that cannot be prepared, for example a temporary file that fails to write. | **Decided:** Couldn't prepare the PDF with Try again and Cancel; nothing changes (ERR-05, screen 28b). |
| 25 | Lifecycle (LIFE-07) | Deleting a finalized estimate: keep the question or delete with Undo? Drafts now go at once with Undo (December 15); a finalized estimate still asks Delete EST-0018? first. | **Decided December 16: delete at once with Undo.** Delete Estimate goes straight to Recently Deleted with its version chain and shows EST-0018 deleted · Undo; only Delete Now and Void still ask (LIFE-07, Requirements 1.55). |

## Inconsistencies to fix

1. **Total labels disagree.** PDF-03 says Estimated total and Total due; PDF-09 and the golden screens say Estimate total and Amount due. **Fixed:** PDF-03 now says Estimate total and Amount due. Later on December 12 the owner made Estimate or Quote a user choice in 2.0 (TERM-01 to TERM-09), so the label becomes Quote total when Quote is chosen.
2. **Autocomplete is listed as deferred (27.1)**, but customer name and address suggestions are now in 2.0 (EDIT-03, EDIT-05). The deferred item should cover autocomplete for lines only. **Fixed:** only line autocomplete is deferred.
3. **The Settings table in section 14** does not list the new Remind if no customer switch in the Documents row. **Fixed:** kept at the end of Settings › Documents, and it syncs (section 14, SET-01).
4. **VIS-01 status colors** do not list Replaced. It should use secondary text, like Draft and Void. **Fixed:** Replaced uses secondary text (VIS-01, Styling Guidelines).
5. **NUM-05 now reads "New version with next number"** after the revision rename. That action gives a document a new number, but versions always keep theirs, so it needs its own name, for example Renumber. **Fixed:** the action is Reissue with a new number, which voids the duplicate and finalizes a copy (NUM-05, screen 39c).
6. **Change history numbering.** The December 12 changes were appended to the 1.5 entry in both the Requirements and the Technical Design. They should be a new 1.6 entry. **Fixed:** the earlier December 12 work is now 1.6, and the two gap rounds are 1.7 and 1.8.
7. **The Word copies are stale.** Every .docx is behind its Markdown file and needs rebuilding. **Later:** rebuild at the end of the round.
8. **Screen 23 contradicts VOICE-03.** (Since December 13, Describe the job is specified in Requirements 1.24 section 12, and screen 23 is redrawn as `23 Describe the job - missing value`.) Screen 23 (basic reader) shows a line with no price unticked, but VOICE-03 now says every line starts checked, with Needs a price in amber. This one was found after the Claude Doc was written. **Fixed:** VOICE-03 now matches screen 23: a line with a missing value starts unchecked, with the problem in red.

## December 18 update: Numbering

The numbering change (owner, December 18; Numbering; https://claude.ai/artifact/KvUH6P1naUag2AzhsAPL8T; Requirements 1.83) closes no gap or inconsistency in this list. Three points in it were not drawn or said in so many words; they are built as written and wait for the owner's confirmation (`Claude outputs/Out Loud Invoicing items waiting for the owner.md`, section 5):

1. **The sheet's title.** Invoice Numbering, Estimate Numbering and Quote Numbering, where the page drew "Invoices" (NUM-07).
2. **Note color.** The going-lower and skips notes in ochre; refusals in the error color (NUM-07).
3. **Reset Test Data's place and words.** A row in Settings › About in tester builds, with its confirmation (VOICE-92).

## December 18 update: App-wide edge cases

The app-wide edge cases round (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj; Requirements 1.84) closes no gap or inconsistency in the December 12 list, which was already closed. It settles these behaviors, which were undefined until now: a document's dates when the time zone changes (DATE-05); the calendar dates are written in (DATE-06); how long each text field can be (VAL-05); what happens when an action can no longer be done (ERR-01); what a finished document shows when its PDF is not on the device (LIFE-02); what tax switched on with no rate does (TAX-02); and how model changes are handled between tester builds (ENG-07).

One behavior is still undefined:

| # | Area | What is undefined | Suggested default |
| --- | --- | --- | --- |
| 26 | Describe the job (VOICE-24, VOICE-27, VOICE-15) | The microphone switched off in iOS Settings in the middle of a description. A refused microphone is covered: the sheet opens in typing with a link to Settings. An interruption by a call, by leaving the app or by another app taking the microphone is covered: listening stops, the words are kept and Check the Lines opens. Access taken away while the sheet is open is not named. | The sheet falls back to Type Instead with one line of explanation, and the words so far are kept (the handover's suggestion; not decided). |

Four points from the round were built as recommended and wait for the owner's confirmation, with file protection (`Claude outputs/Out Loud Invoicing items waiting for the owner.md`, section 6): the name and place of Paid On…, a new version printing today's business details, the text limits' numbers, and a Not saved yet mark on the editor page, which is not built.
