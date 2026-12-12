# Out Loud Invoicing: requirements still undefined

December 12, 2026. A copy of the Claude Doc of the same name: https://claude.ai/artifact/FFcUUNamyLXhrQEWEUWMaF. If the two differ, the Claude Doc may have the owner's comments or edits; check it first.

## Summary

24 behaviors in the Requirements v2 (December 12, 2026) are still undefined or only implied, and there are 8 inconsistencies between documents. Each gap comes with a suggested default, so most can be settled with a yes. Seven gaps (3, 4, 7, 8, 12, 13 and 15) were decided on December 12 and are marked Decided; 17 remain open.

The review covered every section of the Requirements, checked against the Technical Design, the Styling Guidelines and the golden screens. It does not repeat areas worked through in detail on December 12 unless something there is still open: finalize and share, versions, Describe the job, line items, address and customer entry, and estimate acceptance.

These five were settled first, because they affect data or what the customer receives. All five are decided and written into the Requirements (version 1.6), with screens 02, 11, 11b, 12c, 25g, 36, 38, 40 and 40b:

1. **Backup for Only on this iPhone users.** Deleting the app loses every document, and an export cannot be imported back.
2. **Invoice from an Estimate edge cases.** Draft estimates and estimates that already have an invoice can be picked, and no rule covers them.
3. **Turning tax off with drafts that have taxable lines.** The requirements don't say what happens to those drafts.
4. **No company name.** Setup can be skipped, so a PDF can go out with no business name at all.
5. **Tax ID on documents.** Many places require a tax ID on invoices (including Mexico, the planned Spanish market), and the profile has no field for it.

## Gaps by area

| # | Area | What is undefined | Suggested default |
| --- | --- | --- | --- |
| 1 | Documents list (LIST-06) | Tapping Owed to you does nothing, and there is no way to see only the invoices still owed. | Tapping Owed to you filters the list to unpaid and overdue invoices, with a clear Showing unpaid · Show all line. |
| 2 | Documents list (LIST-08) | Search does not look at line descriptions or notes, so "deck screws" finds nothing. | Also search line descriptions and notes. |
| 3 | Creating (NEW-04) | Invoice from an Estimate lists draft estimates, which have no number and cannot be accepted. | **Decided:** draft estimates stay in the picker; the invoice copies them but is not linked, so no Re: line and no automatic Accepted (NEW-04). |
| 4 | Creating (NEW-04) | An estimate that already has an invoice (not voided) can be picked again with no warning. | **Decided:** the picker shows Accepted · INV-0042, and choosing it asks with Open INV-0042 or Start another invoice (NEW-04, NEW-06, screens 11 and 11b). |
| 5 | Creating (NEW-07) | Duplicate does not say which date, terms, currency and version a copy gets. | A new draft: today's date, default terms, current currency, no version label, not linked to the original. |
| 6 | Editor (EDIT-02) | The editor's More (…) menu on screen 14 has no defined contents. | Duplicate and Delete draft. |
| 7 | Editor (EDIT-06) | With no company name (setup skipped), the page header and the PDF show no business at all. | **Decided:** with no name and no logo, the editor shows Add your business name (never printed) and the finalize confirmation adds a note with Add business name (EDIT-06, SEND-10, screens 12c and 25g). |
| 8 | Tax (TAX-05) | Turning tax off does not say what happens to drafts with taxable lines. | **Decided:** drafts drop tax at once with no alert, finished documents keep theirs, and lines keep their Taxable setting; tax stays off by default (TAX-01, screen 38). |
| 9 | Tax (TAX-03) | No rule for a tax-exempt customer. | No per-document switch in 2.0: turn off Taxable on that document's lines. Confirm and log it. |
| 10 | Tax (LIFE-04) | A new version of an older document does not say whether it uses its captured rate or today's setting. | Keep the document's captured rate and label. |
| 11 | Payments | Partial payments are not covered: Mark Paid is all or nothing. | Not in 2.0. Mark Paid means paid in full, and part payments go in Notes. Add to the deferred list. |
| 12 | Company profile (PROF-02) | No tax ID field, which many places require on invoices (RFC in Mexico, VAT, ABN). | **Decided:** two ID number rows with editable labels, Lic. and Tax ID by default, printed with the contact details (PROF-02, screen 36). |
| 13 | Company profile (PROF-02) | "Contractor license number" is trade wording for a wider audience. | **Decided with gap 12:** the ID number rows replace License number. |
| 14 | Company profile (PROF-02) | No website field. | An optional website on the profile and the PDF header. |
| 15 | Data (SYNC-05, EXP-01) | Only on this iPhone has no backup: deleting the app loses everything, and an export cannot be imported. | **Decided:** a plain warning on screens 02 and 40, plus Last export, Export documents and a device-backup note in Settings › iCloud (screen 40b); a restorable backup is deferred (SYNC-05, EXP-01). |
| 16 | Describe the job (VOICE-02) | Interruptions while listening are not covered: a phone call, the app going to the background, or another app taking the microphone. | Stop listening, keep the words so far and open Check the lines. |
| 17 | Describe the job (VOICE-13) | No longest-recording limit. | Stop at 3 minutes with a note and go to Check the lines; the existing text-too-long message covers the rest. |

## Cross-cutting gaps

| # | Area | What is undefined | Suggested default |
| --- | --- | --- | --- |
| 18 | Privacy (PRIV) | No app lock, though the app holds customer names, addresses and amounts. | Not in 2.0: rely on the phone's own passcode. Confirm and log it. |
| 19 | iPad (ADAPT-02) | How Describe the job, Preview and Settings sheets appear on iPad is not stated. | Centered form sheets, like the Finalized sheet (SEND-08). |
| 20 | Keyboard (ADAPT-04) | No shortcuts for Preview, Share or Describe the job. | Command-P Preview, Command-Shift-S Share, Command-D Describe the job. |
| 21 | Performance (section 20) | No targets for large documents. | Smooth editor scrolling at 200 lines; a 10-page preview in under 2 seconds. |
| 22 | Accessibility (A11Y-02) | What VoiceOver says while listening is not defined; reading every word aloud would talk over the user. | Announce each new line in the tray once, quietly, and nothing for live words. |
| 23 | Language (section 17) | Right-to-left languages are neither supported nor ruled out. | Not supported in 2.0; say so in section 17. |
| 24 | Errors (section 22) | No message for a share that cannot be prepared, for example a temporary file that fails to write. | Couldn't prepare the PDF. Try again., with nothing changed. |

## Inconsistencies to fix

1. **Total labels disagree.** PDF-03 says Estimated total and Total due; PDF-09 and the golden screens say Estimate total and Amount due.
2. **Autocomplete is listed as deferred (27.1)**, but customer name and address suggestions are now in 2.0 (EDIT-03, EDIT-05). The deferred item should cover autocomplete for lines only.
3. **The Settings table in section 14** does not list the new Remind if no customer switch in the Documents row.
4. **VIS-01 status colors** do not list Replaced. It should use secondary text, like Draft and Void.
5. **NUM-05 now reads "New version with next number"** after the revision rename. That action gives a document a new number, but versions always keep theirs, so it needs its own name, for example Renumber.
6. **Change history numbering.** The December 12 changes were appended to the 1.5 entry in both the Requirements and the Technical Design. They should be a new 1.6 entry.
7. **The Word copies are stale.** Every .docx is behind its Markdown file and needs rebuilding.
8. **Screen 23 contradicts VOICE-03.** Screen 23 (basic reader) shows a line with no price unticked, but VOICE-03 now says every line starts checked, with Needs a price in amber. This one was found after the Claude Doc was written.
