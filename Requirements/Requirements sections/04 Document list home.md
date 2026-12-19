## 4. Document list (home)

The document list is the app's home screen. It merges v1's Home and Documents screens: the app opens straight onto the user's documents, in the thumbnail style of Adobe Scan that v1 users liked.

#### LIST-01 · Home is the document list

**Priority:** Must

Launching the app shows the document list titled Documents, with an Owed to you summary, a search field, type filters, the documents and a New button.

**Acceptance**

- [ ] Cold launch lands on the document list with no intermediate screen.
- [ ] There is no separate Home screen, hero banner or Recent Documents list.

#### LIST-02 · Row content

**Priority:** Must

Each document appears as its own card, with a small gap between cards and no dividers (Styling Guidelines 4.1). Each row has: a page thumbnail; the number in secondary text (for example INV-0042; the prefix says the type), or on a draft the type and the word draft (Estimate draft, Invoice draft); the customer name; a second line with job name or address; the status line (LIST-04) under the job line; the total, right-aligned at the top of the row; and, at the far right, a 44-point area that holds the share button on a finished row and stays empty on a draft, so every row's amount lines up in one column (LIST-10). Keeping the amount alone on the right leaves the middle column room for long customer and job names. When the amount and the customer name do not both fit on one line at the current text size (for example a long foreign-currency amount such as MX$12,500.00), the amount moves under the customer name, left-aligned in the middle column, so the name and job are never cut off for the amount's sake; other rows are unaffected (screen 05c).

**Acceptance**

- [ ] A finalized unpaid invoice row shows its thumbnail, INV-0042, the customer, the job line with Unpaid · Due Dec 18 under it, $820.00 at the right, and a share button.
- [ ] José Ortega's draft row has no share button, and its amount lines up with the finished rows' amounts.
- [ ] A finished document with no customer shows the type and number as its title, for example Estimate · EST-0019; a draft with no customer shows No customer yet (screen 07).
- [ ] A draft row shows Estimate draft (or Invoice draft) in place of the number and Draft · Today under the job line.
- [ ] A row for Lucía Ramírez, MX$12,500.00, shows the full name with the amount on the line below it; a $820.00 row keeps its amount on the right.

#### LIST-03 · Thumbnails

**Priority:** Must

Every row shows a thumbnail of the document's first page, in the Adobe Scan style: a small white page (about 58 points wide) drawn from the real document, so the company header, customer name, its own line rows, and on finished documents the total band are visible in miniature. Two documents with different numbers of lines look different. The page has a soft layered paper shadow; this is the only shadow in the list. Finalized documents use a thumbnail generated once at finalize and stored with the document. Drafts show a thumbnail of their live page, regenerated in the background after edits. Draft thumbnails have a dashed outline and a paler band.

**Acceptance**

- [ ] A six-line estimate and a two-line invoice have visibly different thumbnails.
- [ ] Only finished documents show the full-strength total band in their thumbnail; a draft's band is paler.
- [ ] Scrolling a list of 1,000 documents performs no PDF parsing or file writes during row rendering.
- [ ] Editing a draft and returning to the list shows an updated thumbnail within two seconds.

#### LIST-04 · Status line

**Priority:** Must

Each row shows one status as quiet text on a line under the job line: the status word in its status color, followed by a detail in secondary text. No pills, dots or outlined badges in lists. The forms are: Draft · (when it was last edited: Today, Yesterday, then the date); Open · Valid until (date); Expired · (date); Accepted · (date); Declined · (date); Unpaid · Due (date) or Unpaid · Due on receipt; Overdue · (n) days; Paid, with no date (the invoice's own screen keeps the paid date, section 9.2); Void · (date). An open estimate always reads Valid until, never the shorter Until that some golden screens still show. Colors and treatment follow the Styling Guidelines section 7.

**Acceptance**

- [ ] An unpaid invoice due December 18 shows Unpaid · Due Dec 18, with only Unpaid in ochre.
- [ ] An invoice 12 days past its due date shows Overdue · 12 days, with only Overdue in rust.
- [ ] A paid invoice's row reads Paid alone, with Paid in green, whatever day it was paid.
- [ ] Every status line is announced by VoiceOver with its full meaning.

#### LIST-05 · Mark Paid and Mark Unpaid

**Priority:** Must

Unpaid and overdue invoice rows offer Mark Paid in their long-press menu, and the invoice screen has it as its main button. Tapping it marks the invoice paid with today's date. After marking paid, a brief message (for example INV-0042 marked paid · Undo) shows for about five seconds; Undo restores the previous status and total. A Mark Paid button directly on the row is a possible future enhancement (section 27.1), not part of 2.0.

A paid invoice offers Mark Unpaid first in the invoice screen's More menu (screen 31b) and second, after Share, in the paid row's long-press menu (screen 06b); Share stays the paid invoice's main button. Mark Unpaid happens at once, with no confirmation, and shows INV-0041 marked unpaid · Undo for about five seconds (screen 31c). The status is worked out again from the due date: Unpaid · Due (date), or Overdue · (n) days if the due date has passed. The total goes back into Owed to you immediately, in the invoice's own currency (MONEY-03). The paid date is cleared; Undo restores Paid with the original date and the previous total, and marking paid again later records that day. The PAID stamp is no longer drawn on the screen or the next share (PDF-11); copies already sent are not mentioned. Only the current version of a paid invoice offers Mark Unpaid: not void invoices (Void is final, LIFE-06), replaced versions (LIFE-09) or drafts. It is allowed while a new version of the invoice is a draft, and the draft is not changed.

The day Mark Paid recorded can be changed afterwards with Paid On… (LIFE-11), which comes directly after Mark Unpaid in both menus.

**Acceptance**

- [ ] Choosing Mark Paid from the menu changes the status line to Paid and lowers Owed to you by the invoice total, immediately.
- [ ] Tapping Undo on the INV-0042 marked paid message within five seconds restores Unpaid and the previous Owed to you total, with no confirmation.
- [ ] On December 12, choosing Mark Unpaid on INV-0041 (paid Dec 1, due Dec 5) shows no question, changes the status to Overdue · 7 days, makes Mark Paid the main button, adds $1,265.50 back to Owed to you and shows INV-0041 marked unpaid · Undo.
- [ ] Tapping Undo on that message restores Paid · Dec 1, 2026 and the previous Owed to you total.
- [ ] Mark Unpaid on a paid invoice due December 18, on December 12, gives Unpaid · Due Dec 18.
- [ ] A paid row's long-press menu shows Share, Print, Save to Files, Mark Unpaid, Paid On…, Replace with New Version, Duplicate as New Invoice and Void Invoice; void invoices and replaced versions never offer Mark Unpaid.

#### LIST-06 · Owed to you

**Priority:** Must

The top of the list shows the sum of all unpaid and overdue invoice totals, and the count of those invoices. Drafts, estimates, paid and void invoices are excluded. The header shows Owed to you, the total, and a line with the count and how many are overdue (2 unpaid invoices · 1 overdue). When nothing is owed, that line reads No invoices yet if the user has not finalized any invoice yet (drafts do not count), or All invoices paid if they have invoices and every one is paid or void. The list's title is the system's large title, Documents, with the gear (SET-05) (owner, December 18, second part; https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL; this reverses 1.78, which had no large title and a 40 pt owed total). Under it, in order: Owed to you, its total in the Title text style, semibold, with tabular figures, the count line, the filter control (LIST-07) and the rows. When the list is scrolled, the header scrolls away and the bar reads Documents with a line of small text under it: on All, Owed to you, the total and the overdue count (Owed to you $1,460.00 · 1 overdue); on a filter, the filter's name first (Invoices · Owed $1,460.00 · 1 overdue; Unpaid Invoices in the owed view). The part about overdue is left out when nothing is overdue, and the owed part when nothing is owed, so a filter with nothing owed shows its name alone and All shows nothing. Only the overdue count is colored. Scrolling back to the top restores the header. At rest there is no subtitle, since the header shows the same figures. While the header is folded, scrolling back up brings a Top bubble near the bottom of the list that goes back there (LIST-13).

Overdue invoices are not pinned in the list (LIST-09); the overdue count here and this view are how they are found. Tapping the total or its count line (not +1 currency) narrows the list to what is owed: the Invoices filter is selected and only unpaid and overdue invoices show, in every currency, oldest due date first, under a line reading Showing 2 unpaid · Show All (screen 05e). Show All, tapping the header again, or choosing any filter returns to the full list. The owed view is not remembered between launches. When nothing is owed, tapping the header does nothing.

Totals are kept per currency and never converted (MONEY-03). The large total and its count line are for the main currency: the current currency setting if anything is owed in it, otherwise the currency with the most unpaid invoices (ties go to the larger total). When other currencies are also owed, the count line ends with a blue +1 currency (or +2 currencies, and so on). Tapping it expands the header in place with one line per other currency, each showing its total and its count (MX$12,500.00 · 1 unpaid invoice), most invoices first, under a hairline, followed by Show Less. The header starts collapsed every time the list opens, and the folded navigation-bar form always shows the main currency only. With one currency, the header is exactly as above.

**Acceptance**

- [ ] With unpaid invoices of $820 and $640, Owed to you shows $1,460.00 and 2 unpaid invoices.
- [ ] With $1,460.00 owed in USD and one MX$12,500.00 invoice, the header shows $1,460.00 and 2 unpaid invoices · 1 overdue · +1 currency; tapping +1 currency shows MX$12,500.00 · 1 unpaid invoice and Show Less; no figure is converted.
- [ ] With the setting USD, nothing owed in USD, and 2 MXN and 1 EUR unpaid invoices, the large total is the MXN total and the count line ends with +1 currency.
- [ ] Leaving and returning to the list shows the header collapsed again.
- [ ] At the top the large title reads Documents, with the gear, and the owed total is under it; there is no subtitle.
- [ ] Scrolled on All, the bar reads Documents with Owed to you $1,460.00 · 1 overdue under it; on Invoices the line reads Invoices · Owed $1,460.00 · 1 overdue.
- [ ] With nothing owed, the scrolled bar shows no owed line.
- [ ] Scrolling to the top shows the header in full again.
- [ ] With no finalized invoices (drafts do not count), it shows $0.00 and No invoices yet.
- [ ] With invoices that are all paid or void, it shows $0.00 and All invoices paid.
- [ ] With 3 unpaid invoices, tapping Owed to you selects Invoices and shows only those 3, oldest due first, with Showing 3 unpaid · Show All; Show All returns to every invoice.

#### LIST-07 · Type filters

**Priority:** Must

A segmented control filters the list: All, Estimates (or Quotes, TERM-06), Invoices, Drafts. Estimates and Invoices show every document of that type in every status, drafts and Void included, so an estimate draft is under Estimates and an invoice draft under Invoices. Drafts shows drafts of both types, so a draft is also there (owner, December 14; before that the Estimates and Invoices filters left drafts out). The Drafts list has no closing note about numbering (removed in 1.41; screen 07 still draws it).

The owed view (LIST-06) is a temporary narrowing of Invoices, not a fifth filter.

**The bar's title is a second way to choose the filter** (owner, December 18; https://claude.ai/artifact/13V1onnGBEYq9js7YzRE8v; the title's words changed the same day, https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL). The title reads Documents whatever the filter. Once the list is scrolled it is iOS's own title menu, with the system's small chevron after the word: tapping it lists the four filters in the control's order, All Documents, Estimates (or Quotes, from TERM-07), Invoices and Drafts, with a checkmark on the current one (Invoices in the owed view, which is not an item). Choosing one does exactly what its segment does, from anywhere in the list: the rows swap in place without sliding, the choice is remembered, the owed view ends, and with search text it filters the results. The segments and the menu are one state. Once the control has scrolled away, the line under the title names the filter (LIST-06). VoiceOver reads the large title as Documents, heading.

**Acceptance**

- [ ] Each filter shows exactly the documents described, combined with any search text.
- [ ] José Ortega's estimate draft shows under All, Estimates and Drafts, and not under Invoices.
- [ ] The selected filter is remembered on that device between launches.
- [ ] Choosing Invoices in the control makes the bar read Invoices; choosing Drafts from the title's menu shows the drafts, the bar reads Drafts and the control shows Drafts.
- [ ] With Quote chosen, the title menu says Quotes.
- [ ] Choosing Invoices from the title menu selects the Invoices segment, and the title still reads Documents.
- [ ] After tapping the owed total the title reads Unpaid Invoices; All Documents from its menu returns to the full list.

#### LIST-08 · Live search

**Priority:** Must

Search filters the list as the user types. It matches, in part and ignoring case and accents: customer name, job name, address, customer phone, customer email, document number, line descriptions and notes. When a document matches only in a line description or its notes, its status line shows what matched in place of the status (Line: Exterior screws and hardware, or Notes: and the matching words) (screen 08b). Documents that match in the customer, job, address, phone, email or number come first.

**Words, numbers, phones and totals** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). What is typed is split into words, and a document matches when every word is found, in any order and across fields: rosa stair finds Rosa Kettering's Back stair repair. One word that is not found means no match. A document comes first when every word is in its customer, job, address, phone, email or number; otherwise its row names the first line or note that holds one of the words. A number is also found without its hyphen or its leading zeros: INV0042 and INV42 find INV-0042. A phone is found by its digits however it was typed or stored: 5155550163 and 515 555 0163 find (515) 555-0163. A finished document is also found by its total, as plain digits with the currency's decimals (820 and 820.00 find $820.00); a draft is not, and a total never puts a document first. Choose an Estimate searches the same way (NEW-04).

**Acceptance**

- [ ] For customer Rosa Kettering at 803 Sorrel Ct, typing ros, SORREL or 0042 finds the document after each keystroke.
- [ ] Typing jose finds a customer named José.
- [ ] Search applies within the selected filter.
- [ ] Typing screws finds INV-0042 and EST-0017, whose lines read Exterior screws and hardware, and each row's status line reads Line: Exterior screws and hardware.
- [ ] Typing deposit finds a document whose notes mention a deposit, with Notes: in its status line.
- [ ] Tapping the search field brings up the keyboard, and typing Rosa finds Back stair repair.
- [ ] Typing rosa stair, or stair rosa, finds Back stair repair; rosa porch finds nothing.
- [ ] Typing rosa screws finds it too, with Line: Exterior screws and hardware in its status line.
- [ ] INV0042 and INV42 find INV-0042.
- [ ] 5155550163 and 515 555 0163 find a customer whose phone reads (515) 555-0163.
- [ ] 820.00 finds a finished document totaling $820.00, and not a draft with the same total.

#### LIST-09 · Sort order

**Priority:** Must

The list is sorted by recent activity: the document the user last did something to is on top (screen 05). The things that move a document to the top are creating it, finalizing it, Mark Paid or Mark Unpaid, marking it accepted, declined or open again, Void, finalizing a new version (the new version takes the place at the top), restoring it from Recently Deleted, and leaving a draft's editor after changing it. Things that just happen do not move it: becoming Overdue or Expired as dates pass, opening or previewing it, sharing it, and sync that brings no change.

A draft moves once, when the user leaves its editor after a change, not on each autosave; on iPad, with the list beside the editor, its row stays where it is until the editor closes. Undo after Mark Paid, Mark Unpaid, marking accepted, declined or open again, deleting a draft or an estimate, or making an invoice from a draft estimate puts the row back where it was. Changes made on another device move rows by when the change was made, with a short animation, and never while the user's finger is on the list; the list never scrolls by itself. When two documents have the same time, the newer number comes first, so every device shows the same order.

The All, Estimates, Invoices and Drafts filters and search results all use this order. The Owed to you view keeps oldest due date first (LIST-06). Overdue invoices are not pinned to the top; the header's overdue count and the Owed to you view cover them.

**Acceptance**

- [ ] Marking an older invoice paid moves it to the top (screen 09).
- [ ] Editing José Ortega's draft and going back to Documents shows it at the top; typing in it does not move it while the editor is open.
- [ ] An invoice that becomes Overdue overnight stays where it was.
- [ ] Opening, previewing or sharing INV-0041 does not move it.
- [ ] Tapping Undo on INV-0042 marked paid returns it to its earlier place.
- [ ] Finalizing INV-0042 v2 puts INV-0042 v2 at the top.
- [ ] Marking INV-0041 paid on an iPad moves it to the top on the iPhone after sync, without moving rows under a finger on the list.
- [ ] The Invoices filter and a search for Rosa list matching documents in the same relative order as All.

#### LIST-10 · Row actions

**Priority:** Must

Tapping a row opens the document: a draft opens in the editor and a finalized document opens its PDF view. A long press or menu offers the actions allowed for that document's state (see section 9). On a finished row Print comes right after Share (SEND-07), then Save to Files (SEND-15); a draft's row menu has neither, because a draft never prints and is never saved as a file. A finished row has a share button at its right that sends the finished PDF without opening the document. A draft row has none, because a draft has no number or PDF to send: its space is kept, empty and not tappable, so the amounts line up; nothing takes its place (owner, December 16; option A on the Draft rows page, https://claude.ai/artifact/4p7Z7wdfWi1UxZ3hWo2mqU). A draft is only previewed, from the editor or Finalize in its row menu (SEND-01). Document rows have no swipe actions in 2.0; lines in the editor keep swipe to delete (EDIT-08).

**Acceptance**

- [ ] Tapping a draft opens the editor; tapping a finalized document opens its PDF view.
- [ ] A finished row's share button opens the share sheet with the finalized PDF without opening the document.
- [ ] A draft row shows no share button; its amount lines up with the finished rows' amounts.
- [ ] INV-0042's row menu shows Share, Print, then Save to Files; José Ortega's draft row menu has none of the three.

#### LIST-11 · Empty states

**Priority:** Must

Empty states explain the current view in one line and offer the next action, in the space where content would appear, using the wording in the Styling Guidelines section 9: first launch (No documents yet, with New Estimate, New Invoice and View Sample Invoice), no drafts, no finished estimates, no finished invoices, no search results (No documents match "text"), and Choose an Estimate with nothing to invoice from (No estimates without invoices, or No estimates yet, with New Estimate and New Blank Invoice; NEW-04). The Estimates filter with nothing finished shows No estimates yet, Estimates appear here., and a New Estimate button (No quotes yet, Quotes appear here., New Quote when Quote is chosen, TERM-07). The Invoices filter shows No invoices yet, Invoices appear here., and a New Invoice button. Both use the same white card as first launch, with one miniature page above the title; the Estimates card has View Sample Estimate under its button and the Invoices card has View Sample Invoice (SAMPLE-01). Each button starts that document directly. The Drafts filter with no drafts uses the same card with one miniature page: No drafts, Estimates and invoices you start but don't finish appear here., New Estimate and New Invoice, with no sample link (owner, December 16). (Owner, December 14, replacing the December 13 decision that these two filters stay blank.)

**Acceptance**

- [ ] A fresh install shows the first-run empty state, not an empty table.
- [ ] Searching for text that matches nothing shows No documents match with the search text quoted.
- [ ] With no finished estimates, the Estimates filter shows No estimates yet and New Estimate; with no finished invoices, Invoices shows No invoices yet and New Invoice; with no drafts, Drafts shows No drafts with New Estimate and New Invoice, and no View Sample Invoice.
- [ ] Every empty-state card (first launch, Drafts, Estimates, Invoices, and Choose an Estimate's two) shows one miniature page (owner, December 15).
- [ ] Choose an Estimate with nothing to invoice from shows No estimates without invoices, or No estimates yet with no estimates at all, each with New Estimate and New Blank Invoice (NEW-04).

#### SAMPLE-01 · Sample Estimate and sample invoice

**Priority:** Could

The Estimates empty state offers View Sample Estimate (View Sample Quote when Quote is chosen, with the title and labels to match, TERM-07), which opens the Styling Guidelines sample job (Brindle Falls Woodworks, Rosa Kettering, Back stair repair, $820.00) as a read-only document with its PDF preview, shown in the user's current currency with the same figures. Sample documents are never added to the user's list and never synced. A sample may show an example number for display (for example EST-0017), but it never uses or advances the user's numbering; this is the only document that shows a number without being finalized. Its preview has no Finalize button, and the sample has no Print (SEND-07). The sample opens under a banner reading This is an example. It isn't saved to your documents and never gets a number., and its one button is Start Your First Estimate (Start Your First Quote), which closes the sample and opens a new estimate (screen 04). Once the user has documents of their own, the button reads New Estimate (New Quote).

**Acceptance**

- [ ] View Sample Estimate on the empty Estimates filter opens the sample job; the document count stays unchanged.
- [ ] View Sample Invoice on the first-launch card or the empty Invoices filter (never Drafts, LIST-11) opens Sample Invoice for the same job at $820.00, numbered INV-0017, with Start Your First Invoice.
- [ ] Settings › About has no sample row.
- [ ] Sample Invoice offers no Print.

**Sample Invoice (added in 1.43).** The same sample job is also offered as an invoice: same business, customer, job, lines and $820.00 total, shown as INV-0017, dated December 8, 2026 and due 15 days later, under the title Sample Invoice with the heading Amount due and the same banner. Its one button is Start Your First Invoice (New Invoice once the user has documents), which closes the sample and opens a new invoice. The first-launch card and the Invoices and Drafts empty states offer it as View Sample Invoice (LIST-11); its Start Your First Invoice opens a new invoice. Only the Estimates empty state keeps View Sample Estimate (View Sample Quote). The sample is reached only from these empty states; Settings has no sample row (owner, December 15). The sample invoice follows every rule above: never saved, never synced, never uses a number, no Finalize.

#### LIST-13 · Back to the top

**Priority:** Should

A small Top bubble takes the list back to its top (owner, December 16; option B on the Back to top bubble page, https://claude.ai/artifact/Pg9QyoLHd8mgq96ZA5ybMz, after the pattern in Spotify's episode lists). It replaces the Top button that sat in the navigation bar; the bar's leading side is now empty while the list is scrolled, and the folded title and Owed to you line stay as they are (LIST-06).

- **Look:** a native floating button in iOS's own glass material, the same family as the bottom bar that holds Search and New, with the arrow.up symbol and the word Top in the action blue, semibold. Never filled, never the arrow alone.
- **Where it can appear:** only on the Documents list, only while the list is scrolled past the Owed to you header (folded into the bar, screen 05b).
- **When it appears:** as soon as the person begins to scroll back up, wherever they are in the list, about 16 points of upward movement (owner, December 16, after trying it: it seemed to show only at the bottom). Small wobbles don't count, scrolling down never shows it, and the list bouncing back on its own from its end is not scrolling up.
- **When it leaves:** when the person scrolls down again, when the list reaches the top, when it is tapped, or about 1.5 seconds after the list comes to rest (owner, December 18, option B; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv). The count starts when the list stops moving, once coasting ends, not when the finger lifts; it matches the rhythm of iOS's scroll indicator and still gives a thumb that just flicked time to reach it. A finger touching the list holds the bubble, and any upward scroll restarts the count. The time is one constant, tuned between 1 and 2 seconds on a real iPhone. The scroll a tap starts does not bring it back.
- **Motion:** it fades in and out in about 0.2 seconds, like the Undo message, and never slides. With Reduce Motion it appears and goes at once.
- **Tapping it** stops a list that is still coasting and scrolls to the true top, so the Owed to you header and the Settings gear (SET-05) show in full. It only scrolls: the filter, the search text, the Owed to you view and any selection stay as they are. With Reduce Motion the list jumps.
- **Where it sits:** centered in the list's column, just above the bottom bar, clear of the home indicator. On iPad and iPhone Duo it sits at the bottom of the list column, never in the document column. It is placed by the safe area and the bar, never by device measurements (ADAPT-05).
- **The Undo message wins** the same spot: while one shows, the bubble is hidden and doesn't appear.
- **Search:** hidden while the keyboard is up; once it is down, the same rules apply to the results.
- **Other screens:** hidden whenever the list is not the screen in view (the New sheet, Settings pushed over the list, a document open in compact width). Choose an Estimate, Previous Versions and Recently Deleted have no Top control.
- **VoiceOver:** direction means little there, so while VoiceOver is running the bubble shows whenever the header is folded away. Its label is Scroll to top, and it comes after the rows and before the bottom bar. Voice Control answers to Top and Scroll to top.
- Tapping the status bar still scrolls the list to the top, as iOS does by default.

**Acceptance**

- [ ] Scrolling down the Documents list shows no Top bubble.
- [ ] Scrolling partway down the list, past the Owed to you header but short of the end, and then starting back up shows the Top bubble above Search and New.
- [ ] Reaching the end of the list and letting it bounce back shows no bubble.
- [ ] Tapping it shows the Owed to you header and the gear in full, and the bubble goes.
- [ ] Scrolling down again hides it.
- [ ] After the list stops coasting, the bubble goes about 1.5 seconds later.
- [ ] While a finger rests on the list, it stays.
- [ ] At the top of the list there is no bubble.
- [ ] While an Undo message shows, the bubble doesn't.
- [ ] Tapping it doesn't change the filter, the search text or the Owed to you view.
- [ ] Tapping the status bar also scrolls the list to the top.
- [ ] With VoiceOver on, the bubble is available whenever the header is folded away, labeled Scroll to top.

#### LIST-12 · Scale

**Priority:** Must

The list stays responsive with 5,000 documents.

Measured with 5,000 documents on the test Mac, not on an iPhone (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj): a search that narrows the list answers in 7 to 27 ms, with several words, a number form or a line description. A word that every document holds takes about 190 ms, which is what loading the whole list costs; nothing is narrowed, so there is nothing for search to save. The measurement on an iPhone 13-class device is still to be made (PERF-03).

**Acceptance**

- [ ] With 5,000 documents, search results update within 100 ms of each keystroke on an iPhone 13-class device.

---

