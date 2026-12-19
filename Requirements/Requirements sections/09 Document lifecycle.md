## 9. Document lifecycle

Every document is in exactly one state. Some statuses (Overdue, Expired) are calculated from dates rather than stored.

### 9.1 States

| Type | State | Status line | How it is reached |
| --- | --- | --- | --- |
| Both | Draft | Draft | Creating, duplicating, converting or starting a new version |
| Estimate | Open | Open, or Expired after valid-until | Finalizing an estimate |
| Estimate | Accepted | Accepted (never Expired) | Mark Accepted on an open or expired estimate, or finalizing an invoice made from it (LIFE-10) |
| Estimate | Declined | Declined (never Expired) | Mark Declined on an open or expired estimate |
| Invoice | Unpaid | Unpaid · Due date, or Overdue · n days after the due date | Finalizing an invoice, or Mark Unpaid |
| Invoice | Paid | Paid with date | Mark Paid |
| Invoice | Void | Void | Void on an unpaid or paid invoice |
| Both | Replaced | Not shown in the list | Finalizing a new version of this document |
| Both | Deleted | Shown only in Recently Deleted | Delete on a draft or estimate |

### 9.2 Actions by state

| State | Actions available |
| --- | --- |
| Draft | Edit, Preview, Finalize (opens Preview, SEND-01; then one confirmation and the finished document, SEND-02), Duplicate as New Estimate or Invoice, Delete. No Share, Print or Save to Files (LIST-10, SEND-07, SEND-15) |
| Open or Expired estimate | Share, Print, Save to Files, Start Invoice, Mark Accepted, Mark Declined, Replace with New Version (asks first, LIFE-05), Duplicate as New Estimate, Delete (at once, with Undo; LIFE-07) |
| Accepted or Declined estimate | Share, Print, Save to Files, Start Invoice (asks first when Declined), Mark Open Again (with Undo), Replace with New Version (asks first, LIFE-05), Duplicate as New Estimate, Delete (at once, with Undo; LIFE-07) |
| Unpaid or Overdue invoice | Share, Print, Save to Files, Mark Paid, Replace with New Version (asks first, LIFE-05), Void (with confirmation), Duplicate as New Invoice |
| Paid invoice | Share, Print and Save to Files (PDF shows PAID), Mark Unpaid (first in the More menu, no confirmation; LIST-05), Paid On… (with Undo; LIFE-11), Replace with New Version (asks first, LIFE-05; v2 starts Unpaid), Void (with confirmation), Duplicate as New Invoice |
| Void Invoice | Share, Print and Save to Files (PDF shows VOID), Duplicate as New Invoice |
| Replaced (an earlier version, opened from Previous Versions) | Share, Print and Save to Files (the exact stored PDF, no stamp), Duplicate as New Estimate or Invoice. Nothing else: no Replace with New Version, Void, Mark Paid, Mark Unpaid, Mark Accepted or Delete (LIFE-09) |

**Undo or ask first** (owner, December 16; Styling Guidelines 8.1). Every action that changes something gets exactly one of four treatments, and new actions follow the same rule:

| Treatment | When | What the user sees | Actions |
| --- | --- | --- | --- |
| Undo | The result is on screen and fully reversible | The action happens at once, with a message and Undo for about five seconds (15 with VoiceOver or Switch Control, A11Y-02) | Mark Paid, Mark Unpaid, Paid On… (the message is Paid date changed; LIFE-11), Mark Accepted, Mark Declined, Mark Open Again, Duplicate, Delete Draft, Delete Estimate, Discard on a version banner, Delete Line Item, Remove Logo, lines added by Describe the Job |
| Explain | Reversible, but it makes another document or changes a status later, which the button doesn't show | A standard confirmation with a title, a message that says what will happen, buttons that name the result, and Cancel; nothing destructive in style | Restore in Recently Deleted, which asks nothing and explains with a message, EST-0017 restored, and Show (LIFE-08); Replace with New Version, Start Invoice on a declined or already invoiced estimate, invoice from a draft estimate (then Undo), Finalize and its unfinished-lines and missing-name questions, Estimate or Quote in Settings |
| Warn | No way back | A confirmation with the destructive button and the words This can't be undone. | Void Invoice, Delete Now, Reissue with a New Number (NUM-05), Discard Changes? when the numbering sheet is cancelled with changes (NUM-07) and Reset Test Data in tester builds (VOICE-92) only |
| Nothing | The next screen or the control itself is the way back | No question and no message | Print (the system print panel is where people choose; cancelling it changes nothing), Save to Files (the same, with the system save screen), Start Invoice on an estimate with no invoice, the picker reopening an invoice draft, Sales tax off, Use 7% or Remove Tax on a version draft, Use 6% or Remove Tax on an invoice draft from an estimate (NEW-05), Save in the numbering sheet (NUM-07) |

Every question says what happens in its message, never in a title alone, and its buttons name the result (Start New Version, Start Another Invoice), never Yes, OK or Continue.

**When an action can no longer be done** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). Only a failed save offers Try Again (ERR-01). An Undo that no longer applies, because the document changed again or is gone, changes nothing and shows a plain message with no button: That Undo is no longer available. Any other action whose document is gone or is now in another state ends quietly, and the screen shows the document as it now is, or Documents if it is gone. Undo after Draft deleted on something already restored or removed still does nothing and says nothing (LIFE-08).

**The summary on a finished document.** Above the page, a finished document's screen shows a label, the total in the largest type on the screen, and the status line with more detail than a list row (screens 27 to 34b):

| State | Label | Status line |
| --- | --- | --- |
| Open estimate | Estimate total (Quote total) | Open · Valid until Dec 31, 2026 |
| Accepted or declined estimate | Estimate total | Accepted · Dec 9, 2026 |
| Unpaid invoice | Amount due | Unpaid · Due Dec 18, 2026 |
| Overdue invoice | Amount due | Overdue · 17 days · Was due Nov 21 |
| Paid invoice | Invoice total | Paid · Dec 1, 2026 · Was due Dec 5 |
| Void Invoice | Invoice total | Void · Dec 8, 2026 · Not counted as owed |
| Replaced version | Invoice total or Estimate total | Replaced · by v2 on Dec 9 |

Amount due is used only while the invoice is owed. An expired estimate reads Expired · Dec 31, 2026. Only the status word is colored (LIST-04).

#### LIFE-01 · Finalize

**Priority:** Must

Finalizing assigns the number (NUM-02), sets the issue date (DATE-01), freezes the content, captures a snapshot of the company profile, template, tax rate and currency, renders the PDF, stores its exact bytes and thumbnail, and sets the state to Open or Unpaid.

**Acceptance**

- [ ] After finalizing, changing the company logo does not change the stored PDF or thumbnail.

#### LIFE-02 · Finalized documents never change

**Priority:** Must

A finalized document's content and PDF are never edited or re-rendered. Status changes (paid, accepted, void) do not alter the stored PDF, except that a void invoice's PDF is shown and shared with a VOID mark added on top.

The stored bytes are the record. When a finished document's stored PDF is not on the device, for example a document that has synced before its PDF, its screen shows This document's PDF isn't on this iPhone yet. in place of the page (this iPad on an iPad). Share, Print and Save to Files are disabled, on the screen, in the top bar and in the More menu, and no retry question is shown, because Try Again could not succeed (ERR-05). The PDF is never drawn again from the document's fields. Actions that do not need the PDF, such as Mark Paid, still work (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj).

**Acceptance**

- [ ] The bytes shared for INV-0042 are identical before and after marking it paid.
- [ ] A finished INV-0042 with no stored PDF shows "This document's PDF isn't on this iPhone yet." and no page; Share and Save to Files are disabled, Mark Paid is not, and no Couldn't Prepare the PDF question appears.

#### LIFE-03 · Estimate status

**Priority:** Must

Open or expired estimates can be marked Accepted or Declined from the list row's menu or the estimate screen's More menu, where they come first, followed by Replace with New Version, Duplicate as New Estimate and Delete Estimate (screen 27c). The estimate screen itself shows Start Invoice with an outlined Share beside it (screen 27, SEND-04). The date recorded is always today; there is no date picker, as with Mark Paid. After marking, a brief message (for example EST-0018 marked accepted · Undo) shows for about five seconds, and Undo restores the previous status with no confirmation.

An accepted or declined estimate shows Accepted · Dec 9 or Declined · Dec 9 under its total, keeps Start Invoice as its main button, and its More menu no longer offers Mark Accepted or Mark Declined (screen 27b). Mark Open Again is in its More menu and in the row menu; it restores Open, or Expired if the valid-until date has passed. It shows EST-0018 marked open · Undo (QUO-0018 with Quote), and Undo restores Accepted or Declined with the original date and puts the row back where it was (LIST-09), like the other status changes (owner, December 16).

Only open estimates expire. An accepted or declined estimate keeps its status after its valid-until date.

When the two statuses are set on different devices before they sync, the later change wins (SYNC).

**Acceptance**

- [ ] Mark Accepted shows Accepted with today's date; Mark Open Again restores Open or Expired.
- [ ] Tapping Undo on the EST-0018 marked accepted message restores Open, with no confirmation.
- [ ] An accepted estimate whose valid-until date has passed still shows Accepted, not Expired.
- [ ] An open estimate's screen shows Start Invoice and Share as its buttons; its More menu starts with Mark Accepted and Mark Declined.
- [ ] An accepted estimate's More menu has Mark Open Again and no Mark Accepted or Mark Declined.
- [ ] Mark Open Again on EST-0016, declined on Nov 30, shows "EST-0016 marked open" with Undo; Undo shows Declined · Nov 30, 2026 again.

#### LIFE-10 · Invoicing marks the estimate accepted

**Priority:** Must

Finalizing an invoice created from an estimate (NEW-04 to NEW-06) marks that estimate Accepted with the invoice's finalize date, when the estimate is Open, Expired or Declined. An estimate already Accepted keeps its original date. If the estimate has had a new version since, the current version is marked. Nothing changes while the invoice is still a draft, or if the estimate was deleted. The exception is a draft estimate chosen for an invoice: it is finalized and marked Accepted when the invoice draft is made (NEW-04). Voiding the invoice later does not change the estimate.

**Acceptance**

- [ ] Starting an invoice from open EST-0018 leaves EST-0018 Open while the invoice is a draft; finalizing the invoice shows EST-0018 Accepted with that date.
- [ ] An estimate accepted on Dec 1 and invoiced on Dec 9 still shows Accepted · Dec 1.

#### LIFE-11 · Paid On…

**Priority:** Must

Mark Paid records today (LIST-05), and the money often came earlier. A paid invoice's More menu and its row's long-press menu offer Paid On…, directly after Mark Unpaid (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). It opens a sheet titled Paid On, with a calendar of any day up to today that opens on the paid day now recorded, and Cancel. A day before the invoice's own date can be chosen, because an invoice is often written after the money came (owner, December 19; this replaces the limit to the issue day, which left an invoice dated today with one day to choose). Choosing a day saves it, closes the sheet and shows Paid date changed with Undo; Undo puts the earlier day back. Choosing the day already recorded changes nothing, and Cancel or a swipe down changes nothing. A day after today is never accepted.

The invoice's own screen shows Paid · (date) with the new day, and rows still read Paid with no date (LIST-04). Mark Paid itself is unchanged: one tap, today, with no calendar. Only an invoice that is Paid offers Paid On…: not an unpaid, void or replaced one, and not a draft. The stored PDF is not changed (LIFE-02), and the paid day is a calendar day (DATE-05). Undo is refused once the invoice is no longer paid on the day the change set (ERR-01). Paid On… is an Undo action in Undo or ask first (section 9.2). The menu's name and its place after Mark Unpaid come from the handover and wait for the owner's confirmation (Items waiting for the owner).

**Acceptance**

- [ ] On December 12, INV-0041 (Paid · Dec 1, 2026) offers Paid On… in its More menu; it opens Paid On with a calendar that offers December 5 and not December 13.
- [ ] Choosing December 5 closes the sheet, shows "Paid date changed" with Undo, and the status line reads Paid · Dec 5, 2026; Undo shows Paid · Dec 1, 2026 again.
- [ ] An unpaid invoice's menus have no Paid On….
- [ ] A day after today is refused however it arrives.
- [ ] INV-0041, dated November 20, can be set to Paid · Nov 13, 2026.
- [ ] An invoice finalized and marked paid today offers every earlier day in Paid On.
- [ ] Mark Paid still marks the invoice paid today with one tap.

#### LIFE-04 · Replace with New Version

**Priority:** Must

Replace with New Version (the menu action, shown under that name in every menu so it is not mistaken for Duplicate) creates an editable copy that keeps the same number and adds the next version label (v2, v3). The original stays viewable. When the new version is finalized it replaces the original in the list, and the original becomes Replaced and is reachable from the new document's Previous Versions (LIFE-09).

While the new version is a draft, the original stays in the list exactly as it was, with its status unchanged and still counting toward Owed to you, and the new version shows under Drafts as, for example, INV-0042 v2 · Draft. A document has at most one version draft: tapping Replace with New Version on the original while one exists opens that draft instead of making another. New versions are made only from the current version; earlier versions cannot, so versions always form a single line (v2, v3), never a branch. A version keeps its original's word as well as its number, even after a switch between Estimate and Quote (TERM-05).

A new version keeps the tax rate and label its original was finalized with, even when the rate in Settings has changed or tax is now off, because a version corrects a document the customer has already seen. It is the one kind of draft that does not follow the current tax setting (TAX-05). When the current setting differs, a line under the totals, never printed, reads Tax rate from the original, 6.625%. with Use 7% in action blue, or Remove Tax when tax is off (screen 14d). Choosing it applies the current setting to that draft only. An original finalized without tax stays without it, with Add sales tax (7%) when tax is now on.

**Acceptance**

- [ ] Starting a new version of INV-0042 and finalizing it shows one INV-0042 v2 in the list; the original opens from Previous Versions.
- [ ] Abandoning a version draft leaves the original as it was.
- [ ] While INV-0042 v2 is a draft, INV-0042 still shows Unpaid in the list and v2 shows under Drafts.
- [ ] Tapping Replace with New Version on INV-0042 again opens the existing v2 draft; no second draft is made.
- [ ] An earlier version opened from Previous Versions offers no Replace with New Version.
- [ ] Every invoice, estimate and quote menu that offers it reads Replace with New Version, never New version.
- [ ] With INV-0040 finalized at 6.625% and the setting now 7%, INV-0040 v2 shows tax at 6.625% and offers Use 7%; choosing it changes only v2.
- [ ] With tax now off, INV-0040 v2 keeps its 6.625% tax and offers Remove Tax.

#### LIFE-05 · Replacing a paid invoice with a new version

**Priority:** Must

Replace with New Version asks first whenever it would make a new version draft, whatever the original's state (owner, December 16, reversing December 15). The button does not show that the original stays as it is until the new version is finalized, or that copies already shared do not change, so a standard confirmation (ADAPT-05) says so, with Start New Version (not destructive in style) and Cancel. Start New Version creates the draft and opens it in the editor; Cancel changes nothing. When the document already has a version draft, Replace with New Version opens it with no question (LIFE-04). The question's title is Replace INV-0042 with a new version?, and its message follows the original's state (v2 is the next version label, v3 for a third version). Each message has the same order: the original and exactly when it changes, then what v2 starts as, then copies already shared. It states what happens and what stays the same, and never tells the user what to do with their own business (owner, December 18):

| Original | Message |
| --- | --- |
| Paid invoice | INV-0041 stays Paid until you finalize v2. v2 then starts as Unpaid. Any copy you've already shared stays as it was. |
| Accepted estimate | EST-0018 stays Accepted until you finalize v2. v2 then starts as Open. Any copy you've already shared stays as it was. |
| Declined estimate | EST-0018 stays Declined until you finalize v2. v2 then starts as Open. Any copy you've already shared stays as it was. |
| Unpaid or overdue invoice; open or expired estimate | INV-0042 stays as it is until you finalize v2. Any copy you've already shared stays as it was. |

There is one message per state: it never names the customer, so it reads the same with and without one. The app does not record that a document was sent (SEND-06), so the message never says it has to be sent again. The unpaid and open case has no "v2 then starts as" sentence, because v2 keeps the same status. If v2 is never finalized nothing changes, which "until you finalize v2" already says. "Until then" is no longer used in this message, and "You'll edit a copy" is dropped: Start New Version and the banner already say so. The label is the next version's (v3 for a third version). Each of the three version messages has one job (owner, December 16): this confirmation says what will change; the editor banner says where you are; the finalize note (SEND-10) says what happens now, and is the one place that says the original goes to Previous Versions, so the confirmation doesn't. "Stays as it is" is the one phrase for an original that keeps its state; "stays as sent" is retired.

Numbers come from the document, so a quote reads QUO-0018. A finalized new version of a paid invoice starts as Unpaid, and a finalized new version of an accepted or declined estimate starts as Open, because the customer has not yet agreed to the new version; the finalize confirmation says so (SEND-10, screen 25f, unchanged).

Every version draft shows a banner at the top of the editor page, above the document (screen 31d). It is never printed and never in the PDF, the preview or a thumbnail. It uses the tint background (#E0EAF3), quiet text, no icon and no shadow, and it scrolls with the page. Its wording follows the original's status:

- Paid invoice: New version of INV-0041. INV-0041 stays Paid until you finalize this one.
- Accepted or declined estimate: New version of EST-0018. EST-0018 stays Accepted until you finalize this one. (Declined when declined.)
- Any other status: New version of INV-0042. INV-0042 stays as it is until you finalize this one.

When the business details on Company differ from the ones the original printed, the banner adds one more sentence: Prints your business details as they are now. (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). A new version keeps its original's tax (LIFE-04) but prints today's business name, address and contact details, as every finalize does (LIFE-01); the sentence says so only when it makes a difference. The comparison is of the written details and ignores the logo, which is not kept with the original's details, so a changed logo alone does not add the sentence. Keeping the original's details, as its tax is kept, is the alternative and waits for the owner (Items waiting for the owner).

The banner ends with Discard in action blue. Discard deletes the version draft as Delete Draft does (LIFE-07): it goes to Recently Deleted, the original opens, and the message New version discarded shows with Undo.

**Acceptance**

- [ ] Replace with New Version on a paid INV-0041 asks "Replace INV-0041 with a new version?" with the paid message, Start New Version and Cancel; Cancel makes no draft.
- [ ] Start New Version opens INV-0041 v2 in the editor, and the banner reads "New version of INV-0041. INV-0041 stays Paid until you finalize this one."
- [ ] With INV-0041 v2 already a draft, Replace with New Version on INV-0041 opens it with no question.
- [ ] The message is the same with and without a customer name; a second new version names v3.
- [ ] With Quote chosen, an accepted quote's message names QUO-0001.
- [ ] No message tells the user to send the document.
- [ ] On an accepted EST-0018 the banner reads "New version of EST-0018. EST-0018 stays Accepted until you finalize this one."
- [ ] On an unpaid INV-0042 the banner reads "New version of INV-0042. INV-0042 stays as it is until you finalize this one."
- [ ] After the business address changes, the banner of INV-0042 v2 also reads "Prints your business details as they are now."; with the details as the original printed them, it does not.
- [ ] Discard moves the v2 draft to Recently Deleted, opens the original and shows "New version discarded" with Undo; Undo brings the v2 draft back.
- [ ] The banner never appears in the preview's PDF, a shared PDF or a thumbnail.
- [ ] After finalizing, INV-0041 v2 of a paid invoice shows Unpaid, and EST-0018 v2 of an accepted estimate shows Open; marking it Accepted again is a separate action.

#### LIFE-06 · Void

**Priority:** Must

Finalized invoices cannot be deleted. Void asks for confirmation, keeps the invoice and its number, marks it Void, removes it from Owed to you and shows it under Invoices with the status Void. Void is final: there is no Unvoid, and no other status change can replace it, including one that arrives later by sync. The confirmation for an unpaid or overdue invoice reads Void INV-0039? It stays in your records with its number, marked Void, and no longer counts as owed. This can't be undone. For a paid invoice it reads INV-0041 was marked paid on Dec 1. Void it anyway? It stays in your records with its number, marked Void. This can't be undone. If the invoice has a version draft in progress, the confirmation adds that the draft (for example INV-0042 v2) will be discarded, and voiding discards it. A void made by Reissue with a new number (NUM-05) needs no separate confirmation and shows Void · Reissued as INV-0044 once the copy is finalized. Voiding an invoice made from an estimate leaves the estimate as it was, and it can be used again in Invoice from an Estimate. Voiding an invoice with newer versions marks only the current version Void; earlier versions stay Replaced and unchanged.

**Acceptance**

- [ ] Voiding INV-0007 keeps it in the list as Void and lowers Owed to you by its total.
- [ ] There is no Delete action on any finalized invoice.
- [ ] A void invoice offers no way to unvoid it; marking it paid on another device while offline and then syncing leaves it Void.
- [ ] Voiding a paid invoice shows the paid-on wording; Cancel leaves it Paid.
- [ ] Voiding INV-0042 while INV-0042 v2 is a draft says the draft will be discarded, and afterwards no v2 draft exists.
- [ ] After voiding an invoice made from EST-0017, EST-0017 keeps its status and can start a new invoice.
- [ ] An invoice voided by Reissue with a new number (NUM-05) shows Void · Reissued as INV-0044 once the copy is finalized.

#### LIFE-07 · Delete

**Priority:** Must

Drafts and estimates in any state can be deleted, and both go to Recently Deleted. Delete Draft (the editor's and Preview's More menu, and the list row's menu) deletes at once with no question, still shown red as a destructive item: the user lands on Documents, and the message Draft deleted shows at the bottom with Undo for about five seconds or until the next action. Undo puts the draft back in the list where it was (LIST-09) and does not reopen the editor. The same holds for a version draft, and for Discard on its banner (LIFE-05), whose message is New version discarded. Delete Estimate on a finalized estimate, in any state and with or without earlier versions, works the same way (owner, December 16): it goes at once to Recently Deleted with its whole version chain, the user is back on Documents if it was open, and EST-0018 deleted shows with Undo (QUO-0018 with Quote). Undo brings back the estimate and its chain, in its earlier place, without opening it. The menu item stays red, as Delete Draft does. Confirmations stay only where there is no way back: Delete Now in Recently Deleted, and Void. Deleting an estimate does not change invoices created from it. Deleting an estimate with newer versions moves its whole version chain (the current version and every earlier one) to Recently Deleted together, and Restore brings them all back together.

**Acceptance**

- [ ] Deleting EST-0012 leaves its invoice's Re: EST-0012 reference unchanged.
- [ ] Deleting EST-0018 v2 moves it and the original EST-0018 to Recently Deleted as one item; Restore returns both, with v2 current.
- [ ] Delete Draft in the editor's More menu deletes the draft with no question, returns to Documents and shows "Draft deleted" with Undo.
- [ ] Undo puts the draft back in the list with its content.
- [ ] Without Undo, the draft is in Recently Deleted with Restore.
- [ ] Delete Estimate on a finalized EST-0018 asks nothing, returns to Documents and shows "EST-0018 deleted" with Undo; Undo puts EST-0018 back in its place in the list.
- [ ] Deleting EST-0018 v2 and tapping Undo brings back v2 and the original together.

#### LIFE-08 · Recently Deleted

**Priority:** Must

Recently Deleted, reached from Settings, keeps deleted documents for 30 days with Restore and Delete Now. After 30 days they are removed permanently on all synced devices; the app checks when it opens, when it comes back to the foreground and when Recently Deleted opens. Its explanation uses the user's word (Deleted drafts and quotes stay here…). A restored draft's total follows the current tax setting (TAX-01). Undo, Restore or Delete Now on something already restored or deleted for good does nothing and shows no error. Each deletion is one row: an estimate deleted with its versions shows its newest version, but a version draft discarded earlier is a row of its own, and Restore or Delete Now acts only on the row chosen. A discarded version draft comes back only while its original could still take a new version (LIFE-04); otherwise Restore leaves it where it is and says why, with OK: INV-0042 v2 can't be restored, then INV-0042 already has a new version in progress. Keep working on that one, or delete this one. (or INV-0042 was voided, so it can't have a new version.; INV-0042 was replaced by a newer version, so this one can't be finished.; INV-0042 is in Recently Deleted too. Restore INV-0042 first.) (owner, December 17).

**Known limit** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). The 30 days are counted by the device's date. A device whose date is set 30 days or more ahead removes what is in Recently Deleted for good the next time the app checks. This is accepted as it is; Help says so in one line (SET-04).

**Tap to open, Restore on the safe side** (owner, December 18, option D; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv). Its explanation ends with Tap one to restore it or delete it now., and Finished invoices can't be deleted, only voided. is a footer under the list; both keep the user's word (Estimates or Quotes). Before, a left swipe showed Restore and then Delete Now on the same side, so reaching Restore meant swiping toward delete, and tapping a row did nothing. People expect a swipe to reveal destructive actions and rarely find others there; iOS puts destructive actions on the trailing edge and positive ones on the leading edge (Mail); Photos' Recently Deleted works by tapping an item, then Recover.

- **Tapping a row** opens a sheet (medium height, standard presentation) with the miniature page, drawn from the document as the row's is, with the paper shadow; the number (or Estimate draft, Invoice draft), the customer (or No customer yet), the job and the amount; Deleted Nov 29 · Deletes in 19 days; a filled Restore button, 52 points tall; and a red Delete Now text button under it.
- **Restore,** from the sheet, the swipe or the menu, puts the document back, closes the sheet and shows EST-0017 restored · Show, or Draft restored · Show for a draft with no number. Show opens the document. The messages that refuse a restore are unchanged.
- **Swipe right** (leading edge): Restore alone, in action blue with the arrow.uturn.backward symbol; a full swipe restores, since restoring is safe and reversible.
- **Swipe left** (trailing edge): Delete Now alone, in red with the trash symbol; no full swipe, and the Delete now? question with Delete Now and Cancel. Delete Now in the sheet asks the same question first.
- **The long-press menu stays,** with the same two actions. Selecting several is not in 2.0.
- **VoiceOver:** each row has the actions Restore and Delete Now; double-tap opens the sheet, whose heading reads the number and customer.
- **iPad and iPhone Duo:** the same sheet, presented as iOS presents it (ADAPT-05).

**Acceptance**

- [ ] Restoring a deleted draft returns it to the list with its content.
- [ ] Delete a draft, tap Delete Now in Recently Deleted, then tap Undo on the Draft deleted message: nothing happens and no error appears.
- [ ] Discard EST-0018 v2, then delete EST-0018: Recently Deleted shows two rows, and Delete Now on EST-0018 leaves EST-0018 v2.
- [ ] Discard INV-0042 v2, start another new version, then Restore the discarded one: it stays in Recently Deleted and the message says INV-0042 already has a new version in progress.
- [ ] A document deleted 31 days ago no longer appears.
- [ ] Tapping a row opens a sheet with the page, Restore and Delete Now.
- [ ] Restore in the sheet returns the document to the list and shows "EST-0017 restored · Show".
- [ ] A full swipe right restores; a swipe left shows only Delete Now.
- [ ] Delete Now asks first, from the swipe and from the sheet.
- [ ] The refusal messages still show for a version draft that can't be restored.

#### LIFE-09 · Previous Versions

**Priority:** Must

A finalized document that has earlier versions shows Previous Versions in its More menu; documents with no earlier versions do not show it. The screen explains that each version keeps the exact PDF that was finalized and that only the current version counts toward what you're owed. It lists every version newest first, as document rows with thumbnail, number and version label, customer, amount and share button: the newest is labeled Current version with its live status, earlier versions by their label (v2, v3), and the first Original, each earlier one with Replaced · (finalize date). Tapping a row opens that version's PDF. Sharing an earlier version shares its exact stored PDF, unchanged and with no stamp; the screen's Replaced label is the only marking. Replaced versions never count toward Owed to you and never appear in the document list or search. An opened earlier version is read-only (screen 34b): the back button returns to Previous Versions; above the PDF it shows the version's total, Replaced · by v2 on (date), with the version label in action blue: tapping that line (a 44-point target) goes straight back to the current version (the label names the version that replaced this one, and the link always opens the current version), and This is an earlier version. It can be shared, printed or duplicated, but not changed.; the top bar offers Share, and its More menu offers Print, Save to Files and Duplicate as New Estimate or Invoice. Print sends the version's exact stored PDF to the printer, never stamped, as Share does (SEND-07), and Save to Files writes the same bytes (SEND-15).

**Acceptance**

- [ ] INV-0042 v2 shows Previous Versions in its More menu; an invoice with only one version does not.
- [ ] Previous Versions lists INV-0042 v2 (Current version) above INV-0042 (Original, Replaced · Dec 8).
- [ ] Sharing the Original sends a PDF byte-for-byte identical to the one first finalized.
- [ ] Owed to you includes the v2 total and not the original's.
- [ ] Tapping v2 in Replaced · by v2 on an earlier version returns to the current version.
- [ ] Opening the Original from Previous Versions shows Replaced · by v2 on its date, Share, and a More menu with Print, Save to Files and Duplicate as New Estimate or Invoice only, with Duplicate's two choices (NEW-07).
- [ ] Printing the Original prints its exact stored PDF, with no PAID or VOID.

---

