## 5. Creating documents

#### NEW-01 · New button

**Priority:** Must

A prominent New button on the document list opens a sheet with three choices: New Estimate, New Invoice and Invoice from an Estimate, plus Cancel. The sheet opens at half height and cannot be dragged taller, since the choices fit; it grows to full height only for the list of estimates (NEW-04). (Owner, December 14.)

**Acceptance**

- [ ] Tapping New shows the three choices, each with a one-line explanation.
- [ ] Cancel closes the sheet and creates nothing.

#### NEW-02 · Blank estimate or invoice

**Priority:** Must

New Estimate and New Invoice open the editor on a new, empty document of that type.

**Acceptance**

- [ ] The editor opens with the company header, an empty customer field and no lines.

#### NEW-03 · No empty records

**Priority:** Must

A new document is saved only once the user enters something meaningful (a customer, a job detail, a note or a line). Leaving a new document untouched creates nothing.

**Acceptance**

- [ ] Opening New Invoice and leaving immediately leaves the document count unchanged.
- [ ] Entering only a customer name and leaving creates one draft.

#### NEW-04 · Invoice from an Estimate

**Priority:** Must

Invoice from an Estimate (Invoice from a Quote when Quote is chosen, TERM-06) opens a Choose an Estimate list (Choose a Quote) with its own live search (owner, December 15, option F). Each row shows customer, job, number or Draft, total and status.

- **Two groups.** The main list holds the estimates the user can bill now, plus those whose invoice is still a draft. Estimates already invoiced sit behind an Already Invoiced button at the end of the list, styled like a list row: the label in action blue, the count and a chevron. Tapping it opens the group in place, like a folder, with its estimates under it; tapping again closes it. It starts closed every time the picker opens and is hidden when its count is 0. It uses the native collapsible section and respects Reduce Motion.
- **Which estimate goes where.** Only the current version of each estimate is considered. An invoice counts when it is linked to any version of that estimate number; a live invoice is any that is not void (and not deleted). With no live invoice, or only void ones, an estimate is in the main list with its usual status line (Open · Until Dec 31, Expired · Dec 1, Accepted · Nov 18, Declined · Nov 30, Draft · Today) and choosing it creates an invoice draft and opens it. When its only live invoice is a draft, it stays in the main list as Open · Invoice draft, and choosing it reopens that invoice draft in the editor where it was left: nothing is created, no question is asked and the picker closes. When it has a finalized invoice (Unpaid, Overdue or Paid), it is in Already Invoiced as Accepted · INV-0042 (Declined · INV-0042 for a declined estimate). An earlier version (Replaced), a new version still in draft (its current version is listed in its place), anything in Recently Deleted and the sample estimate never appear. Estimates move between the groups by themselves: finalizing an invoice draft moves its estimate to Already Invoiced, and voiding the last live invoice moves it back.
- **Order.** The main list is most recent first, draft estimates by last edit. Already Invoiced is ordered by the date of the most recent live invoice, newest first.
- **Search.** Search looks through both groups. While searching, the main list's matches come first, then an Already Invoiced heading with its matches, open whatever the button's state. When nothing matches, No documents match "text" shows (LIST-11).
- **Nothing to invoice from.** On the white card with one miniature page (LIST-11): with nothing in the main list but some estimates already invoiced, No estimates without invoices · Estimates you haven't invoiced appear here., with New Estimate (filled) and New Blank Invoice (secondary), the same width, and the Already Invoiced button below the card (screen 11e). With no estimates at all, No estimates yet · Make an estimate first, or start an invoice from scratch., with the same two buttons and no Already Invoiced button (screen 11f). New Estimate closes the picker and opens a new estimate; New Blank Invoice closes it and opens a new, empty invoice. With Quote chosen: No quotes without invoices · Quotes you haven't invoiced appear here. · New Quote · No quotes yet · Make a quote first, or start an invoice from scratch.
- **Unchanged.** The New sheet always offers Invoice from an Estimate, even when the picker will be empty. On iPad and iPhone Duo the picker is the same sheet, with the group opening in place.

An estimate whose earlier invoice was voided can be chosen again. Choosing a declined estimate, here or with Start Invoice (NEW-06), first asks EST-0018 was declined. Start an invoice anyway?, with the message When you finalize the invoice, EST-0018 is marked Accepted. (LIFE-10), and Start Invoice and Cancel. Declined estimates are never blocked.

A draft estimate can be chosen, and it is finalized and accepted on the way. Choosing it first shows an action sheet (screen 11c): Finalize and accept this estimate? Starting an invoice from a draft finalizes José Ortega's estimate as EST-0019 and marks it Accepted. You can still make a new version of it later., with Finalize, Accept and Start Invoice and Cancel. Confirming finalizes the estimate (number, issue date, stored PDF, as LIFE-01), marks it Accepted with today's date, and opens the invoice draft linked to it (Re: EST-0019). The invoice opens with a brief message, EST-0019 finalized and accepted · Undo, for about five seconds (screen 14e). Undo removes the invoice draft entirely (not to Recently Deleted), returns the estimate to a draft exactly as it was, and goes back to Choose an Estimate. The number EST-0019 is free again and Next Number goes back to where it was, so the next estimate finalized takes EST-0019 (NUM-06); if another estimate was finalized in between, the number is still free and Next Number is left alone. Undo is gone once the message disappears, the invoice is edited or the user leaves; after that the estimate stays finalized, and it can be marked Open again from its menu (LIFE-03). Cancel in the action sheet changes nothing.

An estimate in Already Invoiced shows its invoice in its status line, in place of the date: Accepted · INV-0042 (screens 11b and 11d). Choosing it, here or with Start Invoice (NEW-06), first shows an action sheet (screen 11b) titled EST-0017 already has INV-0042, with a message that names the invoice's status and amount, and Open INV-0042, Start Another Invoice and Cancel, in that order (owner, December 16):

| Existing invoice | Message |
| --- | --- |
| Finalized, unpaid | INV-0042 is Unpaid, $820.00. Another invoice would bill Rosa Kettering a second time for this job. |
| Finalized, overdue | INV-0042 is Overdue, $820.00. Another invoice would bill Rosa Kettering a second time for this job. |
| Paid | INV-0042 was paid on Dec 1. Another invoice would bill Rosa Kettering a second time for this job. |
| Still a draft | It isn't finalized yet. Open it to keep working, or start a separate invoice. |

When the most recent live invoice is a draft (a second invoice started after a finalized one), the title reads EST-0017 already has an invoice draft and the first button is Open Draft. With no customer name the message reads "would bill your customer a second time". The amount is the invoice's stored total in its own currency (MONEY-03, SYNC-06), and the date is written as status lines write it. With more than one invoice, the most recent is named. Open opens that invoice and creates nothing. When the estimate is also declined, only this sheet shows. A second invoice from the same estimate is allowed, for deposit and final invoices or a job billed in stages.

**Acceptance**

- [ ] The picker lists only estimates and searches them as the user types.
- [ ] EST-0017, invoiced as INV-0042 (Unpaid), is not in the main list; it appears after tapping Already Invoiced, and choosing it shows "EST-0017 already has INV-0042", "INV-0042 is Unpaid, $820.00. Another invoice would bill Rosa Kettering a second time for this job.", Open INV-0042, Start Another Invoice and Cancel.
- [ ] EST-0012, whose only invoice is a draft, is in the main list with "Open · Invoice draft"; choosing it opens that invoice draft and creates nothing.
- [ ] Finalizing EST-0012's invoice draft moves EST-0012 to Already Invoiced.
- [ ] The Already Invoiced button shows its count, starts closed each time the picker opens, opens and closes in place, and is hidden when the count is 0.
- [ ] Searching "rosa" shows EST-0017 under an Already Invoiced heading.
- [ ] With every estimate invoiced, the picker shows "No estimates without invoices", New Estimate, New Blank Invoice, and the Already Invoiced button.
- [ ] With no estimates at all, the picker shows "No estimates yet", New Estimate and New Blank Invoice, and no Already Invoiced button.
- [ ] An earlier version, a new version still in draft, a document in Recently Deleted and the sample estimate never appear in the picker.
- [ ] With Quote chosen, the empty state reads "No quotes without invoices" and the button reads New Quote.
- [ ] Choosing an estimate opens a new invoice draft in the editor.
- [ ] Choosing a declined estimate asks first and says it will be marked Accepted when the invoice is finalized; Cancel creates nothing.
- [ ] Choosing José Ortega's estimate draft shows the action sheet; Finalize, Accept and Start Invoice makes it EST-0019, Accepted · today, and opens an invoice draft with the same lines and Re: EST-0019.
- [ ] Undo on EST-0019 finalized and accepted removes the invoice draft, shows José Ortega's estimate as a draft again, and the next estimate finalized is EST-0020.
- [ ] After the message is gone, EST-0019 stays finalized and Accepted even if the invoice draft is deleted.
- [ ] Open INV-0042 in that action sheet opens the invoice and creates nothing.
- [ ] Start Another Invoice on EST-0017 opens a second invoice draft from it.
- [ ] After INV-0042 is voided, EST-0017 is back in the main list as "Accepted · Dec 4" and is chosen without a question.

#### NEW-05 · What converting copies

**Priority:** Must

The new invoice copies the customer name, all job details, notes, the currency (MONEY-03) and every line (description, category, unit, quantity, price, taxable flag) in order. It gets its own identity, line identities, dates and, at finalize, its own INV number. It records the source estimate. A draft source is finalized and accepted first (NEW-04).

**When the tax setting changed since the estimate** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). The invoice draft uses the current tax setting, so it can total differently from the estimate the customer accepted. When the invoice is made from a finalized estimate and the tax it would use differs from the estimate's stored rate or label, a line under the totals, never printed, shows both, with one button in action blue that switches this draft to the estimate's tax. It is the line a version draft has for its original's tax (LIFE-04), in the other direction:

| The estimate | The setting now | The line | Button |
| --- | --- | --- | --- |
| Taxed | Another rate, same label | EST-0019 was $820.00 with Sales tax (6%). This invoice uses 7%. | Use 6% |
| Taxed | Another label | EST-0019 was $820.00 with Sales tax (6%). This invoice uses IVA (7%). | Use Sales tax (6%) |
| No tax | Tax on | EST-0019 was $820.00 with no tax. This invoice uses Sales tax (7%). | Remove Tax |
| Taxed | Tax off, or on with no rate | EST-0019 was $820.00 with Sales tax (6%). This invoice has no tax. | Add Sales tax (6%) |

The amount is the estimate's stored total. The default stays the current setting. The line goes once the user chooses, and it does not show while the draft's lines differ from the estimate's (the same values in the same order), because the totals then no longer correspond. After choosing, the draft holds the estimate's tax the way a version draft holds its original's (TAX-05), and the line reads Tax rate from EST-0019, 6%. (or No tax, as on EST-0019.) with the button that goes back to the setting: Use 7%, Remove Tax or Add Sales tax (7%). Both buttons are Nothing in Undo or ask first (section 9.2): the button beside the line is the way back.

**When the estimate has a newer version** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). An invoice draft keeps the lines it was copied with. When its estimate has since been replaced by a newer finalized version, one quiet line above the page, never printed, reads EST-0019 has a newer version, v2. There is no button: the lines are the user's to change.

**Acceptance**

- [ ] Converting an estimate totaling $780.00 produces an invoice draft totaling $780.00 with the same lines in the same order.
- [ ] Changing a line on the invoice leaves the estimate and its PDF unchanged.
- [ ] The invoice PDF shows Re: EST-0012 when its source estimate has that number.
- [ ] With EST-0017 finalized with no tax and the setting now Sales tax at 7%, a new invoice draft from it shows "EST-0017 was $820.00 with no tax. This invoice uses Sales tax (7%)." and totals $841.70; Remove Tax makes the total $820.00, and the line then reads "No tax, as on EST-0017." with Add Sales tax (7%).
- [ ] With an estimate finalized at 6% and the setting now 7%, the line offers Use 6%; the draft stays at 7% until it is tapped.
- [ ] Changing a line on the invoice draft removes the line about the estimate's tax.
- [ ] After EST-0019 v2 is finalized, an invoice draft started from EST-0019 shows "EST-0019 has a newer version, v2." and keeps its lines.

#### NEW-06 · Start Invoice from a finalized estimate

**Priority:** Must

A finalized estimate's PDF view has a Start Invoice action that performs the same conversion as NEW-04 and NEW-05. It asks first for a declined estimate, or for one that already has an invoice that is not void, including an invoice still in draft: then the sheet offers Open Draft and Start Another Invoice. Both questions use the same wording as the picker's (NEW-04): the title states the case and the message says what a second invoice would do, or that a declined estimate is marked Accepted when the invoice is finalized. This is the way to start a second invoice from an estimate whose invoice is still a draft; the picker reopens that draft instead (NEW-04).

**Acceptance**

- [ ] Start Invoice and the picker produce identical drafts from the same estimate.
- [ ] Start Invoice on EST-0017 shows the same title and message as the picker; Open INV-0042 opens the invoice.
- [ ] Start Invoice on a declined EST-0016 says "When you finalize the invoice, EST-0016 is marked Accepted."

#### NEW-07 · Duplicate

**Priority:** Should

Any document can be duplicated as a new draft of the same type, copying the same fields as NEW-05, from the list row's menu (screen 06), or from the More menu of a finished document or an earlier version (LIFE-09).

The menu item names its result: Duplicate as New Invoice, Duplicate as New Estimate or Duplicate as New Quote, by the document's type and the word chosen in Settings now, because the copy is a fresh draft (TERM-05): with Quote chosen, EST-0018's menu reads Duplicate as New Quote. A void invoice's button reads the same (screen 32). This separates it from Replace with New Version, which sits beside it (owner, December 17). Duplicate in the line sheet (LINE-13) is another action and keeps its name.

It offers two choices, in a standard submenu under that title (owner, December 18, option C; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv): **For Rosa Kettering**, by the original's customer name, and **For a New Customer**. Both uses are real: repeat work for the same customer, and a priced job reused for someone new, where the old customer's phone, email and address would otherwise stay on the new customer's document. The choices are the same everywhere Duplicate appears: the row menu (screen 06), the More menu of a finished document, an earlier version's More menu (LIFE-09) and a void invoice, whose own button opens the same two choices. Long names are cut by the system with an ellipsis. When the original has no customer name there is nothing to choose: one plain Duplicate as New Invoice item, as before. Either choice acts at once, whatever the original's status, and never asks (section 9.2). Command-D duplicates for the same customer (ADAPT-04). VoiceOver reads Duplicate as New Invoice, then For Rosa Kettering or For a New Customer.

The copy is a fresh draft. For the same customer it keeps the customer, job details, notes, currency and every line with its taxable flag. For a New Customer clears the customer name, phone, email and address and keeps the rest, and the draft opens with the cursor in the customer name, suggestions ready (EDIT-03). Either takes today's date and the default due or valid-until date (DATE-02, DATE-04), never the original's picked date. It has no number, no version label, no source estimate and no link to the original. A brief New draft copied from INV-0042 · Undo message shows; Undo removes the copy and returns to what was open before: the original's screen when it was duplicated from there, or the list when it was duplicated from a row (owner, December 14). When the original is a draft with no number, the message reads Draft copied · Undo.

**Acceptance**

- [ ] INV-0042's menus read Duplicate as New Invoice; EST-0018's read Duplicate as New Estimate, or Duplicate as New Quote with Quote chosen.
- [ ] Duplicate as New Invoice on INV-0042, paid or unpaid, asks nothing and opens a new invoice draft with the same lines and no number, with New draft copied from INV-0042 and Undo.
- [ ] Duplicating a draft with no number shows Draft copied with Undo.
- [ ] Duplicate as New Estimate, the longest label, shows in full in the row menu at the largest text size.
- [ ] Duplicating INV-0042 v2, whose due date was picked as Dec 18, gives a draft dated today with the default due date, the same currency and lines, and no version label.
- [ ] Undo on New draft copied from INV-0042 removes the copy.
- [ ] Duplicating INV-0039 from its own screen and tapping Undo returns to INV-0039, not to the list.
- [ ] INV-0042's row menu shows Duplicate as New Invoice with For Rosa Kettering and For a New Customer.
- [ ] For a New Customer opens a draft with no customer name, phone, email or address, the job name Back stair repair, the same three lines and $820.00, and the cursor in the customer name.
- [ ] For Rosa Kettering opens a draft with the customer, phone, email and address kept.
- [ ] Undo after either removes the copy and returns to where it was duplicated from.
- [ ] Duplicating a draft with no customer shows one Duplicate as New Invoice item with no choices.
- [ ] Command-D duplicates for the same customer.

---

