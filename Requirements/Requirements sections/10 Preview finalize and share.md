## 10. Preview, finalize and share

#### SEND-01 · Preview

**Priority:** Must

Preview shows the exact PDF that will be produced, as a page that zooms (SEND-12). Above it, alone on its line, is the template and paper size (Classic · Letter); no words explain how to zoom (owner, December 17). For a draft the number area shows the number it will receive, marked as provisional. The top bar has Edit (back to the editor), the title Preview and a More menu holding one action, Delete Draft, which deletes the draft at once with Undo as LIFE-07 describes (screen 24b).

Finalizing always happens from Preview, so nobody finalizes a document without seeing it: Finalize in a draft's row menu opens Preview rather than finalizing directly, in one slide with the editor beneath it, so Edit returns to the editor; there is no wait on the editor first (owner, December 16, Draft rows page). If the draft changes while Preview is open (for example an edit arriving by iCloud from another device), the preview redraws; if the finalize confirmation is open at that moment, it closes and nothing is finalized, so the user always finalizes exactly what they see. The sample estimate's preview has no Finalize button (SAMPLE-01).

When the draft has unfinished lines (VAL-04), an ochre strip sits above the page, in the app's chrome and never on the page or the PDF: 1 line is unfinished (2 lines are unfinished), with Show. It uses the ochre status color on its pale fill and no icon. Show goes back to the editor, with Job Details collapsed (EDIT-04), and opens the first unfinished line in the sheet (screen 24 to be redrawn).

**Acceptance**

- [ ] The preview PDF and the finalized PDF are identical apart from the provisional marking of the number.
- [ ] Preview's More menu shows only Delete Draft.
- [ ] Preview shows Classic · Letter and no Pinch to zoom.
- [ ] Choosing Finalize from a draft's row menu opens Preview without a wait on the editor, and assigns no number; Edit returns to the editor.
- [ ] Editing the draft on a second device while the confirmation is open on the first closes the confirmation and redraws the preview; no number is assigned.
- [ ] The sample estimate's preview shows no Finalize button.
- [ ] With one line missing its price, Preview shows 1 line is unfinished with Show; Show opens that line in the editor, with Job Details collapsed even if it was open before.

#### SEND-13 · A draft that cannot be previewed yet

**Priority:** Must

A draft that does not yet meet the rule for previewing (at least one line, and no line or total too large, VAL-01) cannot be finalized, so every way to finalize it from outside the editor opens it in the editor instead, where the user can see what is missing. This covers Finalize in the draft's row menu (LIST-10) and choosing a draft estimate in Choose an Estimate (NEW-04). No message is shown, no number is assigned and nothing is changed. A draft whose lines are only unfinished is not one of these: it opens Preview.

**Acceptance**

- [ ] Choosing Finalize in the row menu of a draft with no lines opens the draft in the editor; no number is assigned.
- [ ] Choosing an estimate draft with no lines in Choose an Estimate closes the list and opens that draft in the editor; no invoice is created.

#### SEND-12 · The page on screen

**Priority:** Must

Wherever the app shows a PDF (Preview, a finished estimate or invoice, a previous version, the sample, the template preview and the full page from Company), it is shown as a page: a white sheet with the proportions of the document's paper size (8.5 by 11 for US Letter, or A4; PDF-02), on the app background, with everything on it scaled together. It is never drawn as a card that ends where its content ends, and its text is never laid out again to suit the screen.

The page fits the width available, less the standard margins, up to actual size (one screen point for each point of paper: 612 points wide for US Letter, 595 for A4) and no larger until the user zooms. It is centered. The rest of a page that does not fit, and any further pages, are reached by scrolling. So on iPhone the page fills the width; on iPad it sits at actual size in the middle of the document pane; on an open iPhone Duo it fits the pane's width.

**Zoom** works the same on every page (owner, December 17). Pinch zooms between the fitted size and 4 times actual size. A double-tap on a fitted page zooms to actual size, keeping the spot that was tapped under the finger; a double-tap on a zoomed page returns it to fit. Where the fitted page is already at actual size (iPad, and iPhone on its side), a double-tap zooms to twice actual size, so the gesture never does nothing. While the page is at fit, dragging it moves the screen. With VoiceOver the page offers the actions Zoom In and Zoom Out. No screen explains any of this in words: people already know both gestures, and if testing shows they do not zoom, a one-time tip is the next thing to consider.

**Acceptance**

- [ ] On iPhone, an invoice with one line shows a full Letter-shaped page with the page number at its foot, not a short card.
- [ ] On iPad, the page in Preview is 612 points wide, centered, with white space only inside the page.
- [ ] With A4 chosen, the page on screen is A4-shaped.
- [ ] At every width, text on the page keeps the same size relative to the page as on the printed PDF.
- [ ] On iPhone, double-tapping a line zooms to actual size with that line in view; double-tapping again returns to fit.
- [ ] Pinch never zooms past 4 times actual size or smaller than fit.
- [ ] At fit, dragging the page in Preview scrolls the screen.
- [ ] With VoiceOver, the page has Zoom In and Zoom Out.

#### SEND-02 · Finalize

**Priority:** Must

The preview's primary action is Finalize, with a lock icon (screen 24). It is a full-width tinted glass button at the bottom of Preview, in a bar with no background or divider of its own (VIS-04). Tapping it shows one confirmation (screen 25), after the unfinished-lines and missing-name questions when they apply (SEND-10): the title names the number to be assigned (Finalize EST-0019?), the message reads This locks this version and gives it its number. You can make a new version of it later., and the buttons are Finalize and Cancel. Cancel returns to the preview with nothing changed. When a business name or customer is missing, one question comes first, and the confirmation adds a note when one applies (SEND-10). Confirming finalizes the document (LIFE-01), closes the editor and Preview, and opens the finished document with the Finalized card at the top (SEND-09). No sheet, pop-up or message follows. Finalizing and sharing are separate steps: the share sheet never opens on its own. If finalizing fails (ERR-01, ERR-02), the user stays on Preview with the alert Couldn't Finalize. Your draft is safe and no number was used., with Try Again and OK.

**Acceptance**

- [ ] From a draft, Finalize and one confirmation reach the finished document with its Finalized card; no sheet, message or share sheet opens.
- [ ] Cancel in the confirmation leaves the draft unchanged and creates no number.
- [ ] A simulated save failure during finalize shows Couldn't Finalize on Preview; the draft is unchanged and the next finalize gets the same number.

#### SEND-03 · Back to editing

**Priority:** Must

Leaving the preview without finalizing returns to the editor with the draft unchanged.

**Acceptance**

- [ ] Backing out of preview shows the same draft and creates no number.

#### SEND-08 · Finalized sheet

**Retired** (owner, December 16). The sheet with Share, Print and Done is removed: after Finalize the finished document opens directly, with the Finalized card (SEND-09).

#### SEND-09 · Finalized card

**Priority:** Must

Right after finalizing, the finished document shows a card above the summary (screen 25c, to be redrawn): a check mark, Finalized as EST-0019, and the line Ready to send to José Ortega. (Ready to send. without a customer). The number is the document's own, with its prefix and version label (QUO-0019, INV-0042, INV-0041 v2). (Owner, December 16; option A on the Finalize flow page, https://claude.ai/artifact/7MB1CNm4rhyNdiDv417RSr.)

- **The card has no button.** The screen's own buttons are the same with and without it: Mark Paid filled with Share outlined beside it on an unpaid invoice, Start Invoice filled with Share beside it on an estimate (SEND-04). There is one filled button, and nothing changes color, moves between styles or disappears when the card goes.
- **It goes away** when a share sheet for the document closes, whether the user sent it or cancelled, from the Share beside the main button or the one in the top bar; or when the user leaves the screen. It never comes back for that document.
- **Printing does not remove it**, because printing is not sending (SEND-06, SEND-07).
- VoiceOver starts on the card when the screen appears and reads it as one element (A11Y-02).
- On iPad and iPhone Duo the card sits at the top of the document's pane. If the user has opened another document there before finalizing finishes, they stay where they are and the card is not shown.
- An invoice started from a draft estimate (NEW-04) shows no card: it opens the invoice draft with EST-0019 finalized and accepted · Undo.

**Acceptance**

- [ ] Finalizing INV-0042 from Preview lands on the invoice with Finalized as INV-0042 and Ready to send to Rosa Kettering., with no sheet and no message; Mark Paid is filled and Share is outlined beside it.
- [ ] Finalizing an estimate shows the card with Start Invoice filled and Share beside it.
- [ ] Sharing from either Share, then closing the share sheet, removes the card and changes no button; the document stays finalized with its number.
- [ ] Printing from the More menu leaves the card.
- [ ] Leaving the screen and opening the document again shows no card.
- [ ] Finalizing a new version reads Finalized as INV-0041 v2.

#### SEND-10 · Notes in the finalize confirmation

**Priority:** Must

None of these blocks finalizing.

**Unfinished lines** (screen 25i, to be drawn; owner, December 16). When lines are unfinished (VAL-04), Finalize first asks Finalize EST-0019 with 1 unfinished line? (Finalize EST-0019 with 2 unfinished lines?), in the same sheet form as the missing-name question, with no message, Finalize as the filled button and Fix Them First. Fix Them First returns to the editor with Job Details collapsed and the first unfinished line open, and finalizes nothing; a swipe down returns to the preview. Its Finalize goes on to the missing-name question when one applies, then to the confirmation questions below; when nothing else applies, it finalizes. The zero-total note is not added after this question, because unfinished lines are usually why the total is 0. The word and number follow the document, as below.

**Missing business details or customer** (screens 25d, 25g, 25h; owner, December 15; the business rule revised December 18). When the sender or the customer is missing, Finalize first asks one question with no message under it. The title names only what is missing and keeps the number:

| Missing | Title | Buttons |
| --- | --- | --- |
| Both | Finalize EST-0019 without your business details or a customer? | Finalize, Add Them First |
| Sender only | Finalize EST-0019 without your business details? | Finalize, Add Your Business Details |
| Customer only | Finalize EST-0019 without a customer? | Finalize, Add Customer, Finalize and Don't Ask Again |

- The word and number come from the document: a quote reads Finalize QUO-0019 without a customer? (with the user's prefix), an invoice Finalize INV-0042 without a customer?. The word estimate is never hard-coded.
- The question is a sheet, by the owner's decision of December 15, not the standard confirmation (ADAPT-05 still governs the confirmation and its other notes). Finalize is its filled primary button and finalizes. There is no Cancel: swiping the sheet down returns to the preview and finalizes nothing.
- **Add Your Business Details** (your, so it is not taken for Job Details; owner, December 18) opens the company profile editor (EDIT-06); when it closes, the user is back on the preview. **Add Customer** returns to the editor with the cursor in the customer name and the keyboard up. **Add Them First** opens the company profile editor and, when it closes, the editor with the cursor in the customer name. None of them finalizes.
- The sender is identified when the company profile has a business name (not blank), a logo, an address, a phone number or an email address (owner, December 18). A website alone, ID numbers alone and payment instructions don't count: they rarely say who you are. The question about the business shows only when nothing identifies the sender, so people who bill under their own name, or no name, with a phone, email or address on the page are not asked at every finalize. EDIT-06's placeholder follows the same rule. No customer means the customer name is empty, even when an address or other customer details are filled in.
- **Finalize and Don't Ask Again** (owner, December 19, board A · Button on the sheet; https://claude.ai/artifact/Mxx12R6PNyixoFRs353vc7) is the third button, on the customer-only question alone: a plain text button in action blue under Add Customer, at least 44 points tall, with no fill or outline, so Finalize stays the one filled button. It does exactly what Finalize does, the date and confirmation questions that follow included, and turns Remind If No Customer off (SET-03) at the tap: the setting stays off even when a later question is cancelled and the document stays a draft. The question about business details and the one about both have no such button; that reminder cannot be turned off. Once the document is finalized, a message with no button shows over the finished document: Won't ask again. Change it in Settings › Documents. It has no Undo, which on a finished document could be read as undoing the finalize; the Finalized card (SEND-09) shows as usual.
- With Remind If No Customer off (SET-03), the customer is never asked about: a document missing both gets the business details question, and a document missing only the customer gets no question.
- The empty field gets no colored mark; on the editor, ochre marks only unfinished lines (VAL-04), Check this email, and Check this number in Describe the job.

Whichever question comes last, confirming it opens the finished document with the Finalized card (SEND-09).

**Other notes.** The finalize confirmation (SEND-02) adds a note under its message when one of these applies. Two sets of choice buttons never show at once.

- **Picked date already passed** (screen 25e): when the user picked the valid-until or due date (DATE-02, DATE-04) and it is earlier than the issue date. Valid until Dec 1 has already passed. Use your default of 30 days (Jan 7, 2027) instead? Buttons: Use 30 days and finalize, which resets the date to the default worked out from the issue date, and Keep Dec 1 and finalize. Invoices read Due Dec 1 has already passed. Use your default of 15 days (Dec 27) instead?; with the default No end date or Due on receipt, the first button reads Use No end date and finalize or Use Due on receipt and finalize. A date on the issue date itself is not past. Dates still following the default never trigger this note, because they are worked out again at finalize. With a missing name, the name question comes first: its Finalize leads to this question, and the document is finalized only after this answer; its second button or a swipe down finalizes nothing, and this question does not show.
- **New version** (screen 25f): the title names the version (Finalize INV-0042 v2?) and the message replaces the standard one: This replaces the current version of INV-0042. The earlier version stays under Previous Versions. When the current version is a paid invoice it reads This replaces the current version of INV-0042, which was marked Paid. v2 will be Unpaid. The earlier version stays under Previous Versions. When the current version is an accepted or declined estimate it reads This replaces the current version of EST-0018, which was marked Accepted (or Declined). v2 will be Open. The earlier version stays under Previous Versions. (LIFE-05). When a name is also missing, the name question's title and buttons are used and this text is the sheet's message.
- **Zero total**: This estimate totals $0.00. (This invoice totals $0.00.) The buttons stay Finalize and Cancel. A finalized $0.00 invoice is allowed and counts like any other unpaid invoice until marked paid. When a name is also missing, the name question's title and buttons are used and this sentence is the sheet's message.
- **The device's date looks wrong** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj): whatever date the device shows is printed for good. When today is earlier than the issue date of the newest finalized document of the same type, the confirmation adds This iPhone's date is Dec 1, 2025, which is before INV-0042 (Dec 18, 2026). (this iPad on an iPad). The buttons do not change and nothing is blocked. It is not checked for a new version. A date set too far ahead cannot be told from a real one, so nothing is said about it.

**Acceptance**

- [ ] With no business name, logo, address, phone or email and no customer, finalizing shows "Finalize EST-0019 without your business details or a customer?" with Finalize and Add Them First, and no other text.
- [ ] With only a phone number in the profile, finalizing asks no business question.
- [ ] With only a website in the profile, the business question shows.
- [ ] With a logo but no company name and no customer, the title is "Finalize EST-0019 without a customer?".
- [ ] With a customer address but no customer name, the customer counts as missing.
- [ ] With one line missing its price and no customer, Finalize asks Finalize EST-0019 with 1 unfinished line? first; its Finalize leads to Finalize EST-0019 without a customer?.
- [ ] Fix Them First opens the first unfinished line in the editor and assigns no number.
- [ ] Add Them First opens the company profile, then the editor with the cursor in the customer name field; nothing is finalized.
- [ ] Add Your Business Details opens the company profile and returns to the preview; nothing is finalized.
- [ ] Add Customer opens the editor with the cursor in the customer name field; nothing is finalized.
- [ ] Swiping the sheet down finalizes nothing.
- [ ] The customer-only question shows three buttons in this order: Finalize, Add Customer, Finalize and Don't Ask Again; the business details question and the both-missing question show two.
- [ ] Finalize and Don't Ask Again finalizes the document, shows Won't ask again. Change it in Settings › Documents. with no button, and Settings shows Remind If No Customer off.
- [ ] After it, a second document with no customer finalizes with no customer question.
- [ ] With a passed date, Finalize and Don't Ask Again leads to the date question; cancelling that leaves a draft, shows no message, and Remind If No Customer is off.
- [ ] With Remind If No Customer off, a document missing only the customer shows no question, and one missing both shows "Finalize EST-0019 without your business details?".
- [ ] With a missing customer and a passed date, Finalize on the first question leads to the date question; the document is finalized only after the date answer.
- [ ] A quote reads "Finalize QUO-0019 without a customer?" (with whatever the Quote numbering prefix is), never "estimate".
- [ ] An estimate draft whose picked valid-until date is Dec 1, finalized Dec 8, shows the passed-date note; Use 30 days and finalize issues it Valid until Jan 7, 2027; Keep Dec 1 and finalize issues it Valid until Dec 1, 2026 and it shows Expired.
- [ ] A draft whose date follows the default never shows the passed-date note.
- [ ] Finalizing INV-0042 v2 of a paid invoice shows the Paid and Unpaid wording.
- [ ] Finalizing EST-0018 v2 of an accepted estimate shows the Accepted and Open wording.
- [ ] An invoice whose lines all have a price of 0 shows This invoice totals $0.00. and can be finalized.
- [ ] With INV-0042 issued Dec 18, 2026 and the device's date at Dec 1, 2025, finalizing an invoice adds "This iPhone's date is Dec 1, 2025, which is before INV-0042 (Dec 18, 2026)." and the buttons are unchanged.

#### SEND-11 · Leaving a finished document

**Priority:** Must

Once a document is finalized, its editor and preview are closed. Back (or the back swipe) from the finished document always goes to Documents, never to the editor or the preview.

**Acceptance**

- [ ] After finalizing, Back from the finished document goes to Documents.

#### SEND-04 · Sharing later

**Priority:** Must

A finalized document's PDF view and list row offer Share at any time, using the stored PDF, with the VOID or PAID stamp when the invoice is void or paid (PDF-06, PDF-11).

On the document screen, Share also appears as an outlined button of equal width beside the main button: beside Mark Paid on unpaid and overdue invoices (screens 28, 30), and beside Start Invoice on estimates and quotes in any state that offers Start Invoice (screens 27, 27b, 27d). A paid invoice's single button is Share (screen 31); a void invoice's is Duplicate as New Invoice (screen 32). The pair is the same while the Finalized card shows (SEND-09). The share button in the top bar stays on every finished document. The button reads Share on overdue invoices too; the user's message makes it a reminder.

**Acceptance**

- [ ] Sharing a year-old invoice sends the original bytes.
- [ ] INV-0042 (Unpaid) shows Mark Paid and an outlined Share side by side; tapping Share opens the share sheet with the PDF.
- [ ] EST-0018 (Open or Accepted) shows Start Invoice and Share side by side.
- [ ] The top bar's share button is on every finished document.

#### SEND-05 · File name

**Priority:** Must

Shared PDFs are named with the number, the version label when there is one, and the customer, for example INV-0042 Rosa Kettering.pdf or INV-0042 v2 Rosa Kettering.pdf. The document type is not added; the number's prefix (INV, EST or the user's own) already says it. Without a customer the name is the number alone, for example INV-0042.pdf. Names keep letters of any language, including accented ones (José, Muñoz), digits, spaces, dots, hyphens and underscores; & becomes and, and every other symbol is dropped.

**Acceptance**

- [ ] A customer named O'Brien & Sons produces INV-0042 OBrien and Sons.pdf.
- [ ] A customer named José Muñoz produces EST-0019 José Muñoz.pdf.
- [ ] An invoice with no customer produces INV-0042.pdf.

#### SEND-06 · No send tracking

**Priority:** Must

The app does not record that a document was sent and does not pre-fill recipients. The Finalized card (SEND-09) goes away once the share sheet closes, sent or not; that is not a record of sending.

**Acceptance**

- [ ] Sharing changes no status.

#### SEND-07 · Print

**Priority:** Must

A finished document can be printed from its menus and from the share sheet (owner, December 16; option B on the Print options page, https://claude.ai/artifact/7ztkuyAMxhGRzNDwwdcaJX). There is no Print button on the document screen, which keeps its button pair (Mark Paid or Start Invoice, with an outlined Share). Print is never a filled button anywhere.

| Place | Shows |
| --- | --- |
| A finished document's More menu | Print, first, with Save to Files under it (SEND-15), in their own section above Mark Unpaid, Replace with New Version and Duplicate |
| A finished row's long-press menu | Print, right after Share, then Save to Files |
| Share sheet | Print, the system's own item |
| An earlier version opened from Previous Versions | Print in its More menu, with Save to Files and Duplicate, with its two choices (LIFE-09, NEW-07) |
| A void invoice | Print in its menus, with VOID on the page |
| A draft (its row menu, the editor, Preview), the sample, Recently Deleted | No Print. A draft never prints; it is printed once finalized (owner, December 16, retiring SEND-14) |

- **Same PDF as Share.** Print hands over exactly what Share sends: the stored PDF, with PAID or VOID over every page when that is the invoice's state now (PDF-06, PDF-11). An earlier version prints its exact stored bytes, never stamped (LIFE-09). A printed copy and an emailed copy never differ.
- **The system print panel only.** Print opens the iOS print panel with the PDF: a sheet on iPhone, a popover on iPad (ADAPT-05). Copies, page range, double-sided and color are chosen there; the app forces none of them. The panel is an iOS system screen and is never rebuilt or drawn on golden screens.
- **No question and no message.** Print is Nothing in Undo or ask first (section 9.2): no Print INV-0042? question, no Sent to printer message and no Undo. Cancelling the panel changes nothing.
- **Nothing is recorded.** Printing does not mark a document sent, does not move its row, does not change its status and does not remove the Finalized card (SEND-06, SEND-09, LIST-09).
- **Print job.** The job is general output (so the panel offers black and white) and is named like the shared file without .pdf (SEND-05), for example INV-0042 Rosa Kettering.
- **Paper.** The document prints at its own size, US Letter or A4 (PDF-02). On a printer loaded with the other size iOS scales it to fit; the app shows no warning.
- **Offline.** AirPrint works on the local network with no internet. Printers that work only through their maker's app are reached through the share sheet.
- **Where printing is not possible**, Print is left out of every menu (Apple's guidance on printing).
- **If the PDF cannot be prepared**, the app asks Couldn't Prepare the PDF, as for Share (ERR-05); Try Again prints. Printer errors are shown by iOS; the app adds nothing.

**Acceptance**

- [ ] Printing a Letter document to an AirPrint printer produces a full-scale page.
- [ ] INV-0042's More menu shows Print first, with only Save to Files in the same section; its row menu shows Print right after Share. Each opens the print panel.
- [ ] Printing a paid invoice prints PAID on every page; a void invoice, VOID; the Original of a replaced invoice, its stored PDF with no stamp.
- [ ] The print job for INV-0042 is named INV-0042 Rosa Kettering; for INV-0042 v2, INV-0042 v2 Rosa Kettering; with no customer, INV-0042.
- [ ] Printing, or cancelling the print panel, changes no status, no row order and asks nothing.
- [ ] A simulated failure to prepare the PDF shows Couldn't Prepare the PDF; Try Again opens the print panel.
- [ ] A draft offers no Print in its row menu, the editor or Preview, and Command-P does nothing there.

#### SEND-14 · Print a draft

**Retired** (owner, December 16). Print Draft in Preview, with its DRAFT mark, is removed: a draft never prints (SEND-07).

#### SEND-15 · Save to Files

**Priority:** Should

A finished document can be saved as a PDF file (owner, December 17). Save to Files is in the same menus as Print and nowhere else: directly under Print in a finished document's More menu, in the same section, and directly after Print in a finished row's menu. It is offered for every finished document, void invoices and earlier versions (LIFE-09) included; a draft, the sample and Recently Deleted have none. There is no button for it on the document screen or in the bar, and Share is unchanged.

- **The system's own save screen.** It opens the iOS Save to Files screen, where the person chooses the place and can change the name. It is never rebuilt (ADAPT-05).
- **Same PDF as Share and Print.** The file is the stored PDF, with PAID or VOID over every page when that is the invoice's state now (PDF-06, PDF-11); an earlier version is saved exactly as stored. It is named as a shared file is (SEND-05).
- **No question and no message.** It is Nothing in Undo or ask first (section 9.2). Nothing is recorded: no status, row order or Finalized card changes (SEND-06, SEND-09).
- **If the PDF cannot be prepared or saved**, the app asks Couldn't Prepare the PDF, as for Share (ERR-05).
- **Keyboard.** Command-S (ADAPT-04).
- It stays available where printing is not possible.

**Acceptance**

- [ ] INV-0042's More menu shows Print, then Save to Files, then the next section; its row menu shows Share, Print, Save to Files.
- [ ] Save to Files opens the system screen with INV-0042 Rosa Kettering.pdf, and the saved bytes equal the stored PDF.
- [ ] A paid invoice saves with PAID, a void one with VOID, and an earlier version with no stamp.
- [ ] A draft, the sample and Recently Deleted offer no Save to Files, and Command-S does nothing in the editor or Preview.
- [ ] Saving, or cancelling the screen, shows no message and changes nothing about the document.

---

