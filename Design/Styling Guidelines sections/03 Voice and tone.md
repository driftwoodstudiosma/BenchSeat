## 3. Voice and tone

Use plain working words: job, time, materials, amount due, estimate, invoice. Name the action on the button. When something goes wrong, say what happened and what the person can do next, in one or two short sentences. Capitalize the Apple way (section 3.3): title-style for what you tap or what names a screen, sentence-style for what you read.

**State what happens; never tell people what to do with their own business** (owner, December 18). Messages and confirmations say what the app does and what stays the same. They don't instruct: no "need to", "needs to", "make sure", "remember to" or "don't forget". The app can't know what the person has already done, such as whether a document was sent. A state is fine (Ready to send). Example, LIFE-05: "INV-0041 stays Paid until you finalize v2. v2 then starts as Unpaid. Any copy you've already shared stays as it was." `Scripts/lint.sh` checks the String Catalog and the app's string literals for these phrases. Line notes such as Needs a price describe a line, not the person, and don't match.

| Moment | Use | Avoid |
| --- | --- | --- |
| Start a document | New Estimate · New Invoice | Create a new project document |
| Introduce voice entry | Describe the Job. Hint: "For example, 6 hours at $85 an hour, plus $240 for lumber." | Tell us about your project and let AI do the heavy lifting. |
| Review the transcript | Check What You Said · Turn into Lines | Review your AI-generated results |
| Use an existing estimate | Start Invoice from Estimate | Convert your workflow in one tap |
| Estimates already billed, in the picker | Already Invoiced (a row-styled button with its count; opens in place) | Converted, Closed, Billed estimates |
| Nothing to invoice from | No estimates without invoices · "Estimates you haven't invoiced appear here." · New Estimate · New Blank Invoice. With none at all: No estimates yet · "Make an estimate first, or start an invoice from scratch." | Nothing here yet! Create your first estimate to get started |
| Delete a line | Delete Line Item (Delete inside the line sheet) | Are you sure you want to proceed? |
| Record a payment | Mark Paid | Celebrate getting paid! |
| Change a finished document | Replace with New Version, which asks first: "Replace INV-0041 with a new version?" with a message that states what will change and what stays ("INV-0041 stays Paid until you finalize v2. v2 then starts as Unpaid. Any copy you've already shared stays as it was."; for any other status, "INV-0042 stays as it is until you finalize v2. Any copy you've already shared stays as it was."), Start New Version and Cancel. An existing version draft opens with no question. The version draft's banner: "New version of INV-0041. INV-0041 stays Paid until you finalize this one." (Accepted or Declined for an answered estimate; "stays as it is" for any other status), ending with Discard. After Discard: "New version discarded" with Undo. | New version (reads like Duplicate), Revise, Edit invoice |
| Undo a payment | Mark Unpaid. Toast: "INV-0041 marked unpaid · Undo" | Are you sure you want to revert this payment? |
| Change the day an invoice was paid | Paid On…, after Mark Unpaid, with a sheet titled Paid On. Toast: "Paid date changed · Undo" | Edit payment date · Payment updated successfully |
| An Undo that no longer applies | A toast with no button: "That Undo is no longer available." | Couldn't Save That Change · Try Again, for something that cannot be tried again |
| Undo an answer | Mark Open Again. Toast: "EST-0018 marked open · Undo" ("QUO-0018 marked open" with Quote) | Reset status? |
| Delete an estimate | Delete Estimate (Delete Quote), at once. Toast: "EST-0018 deleted · Undo" | Delete EST-0018? Are you sure? |
| Remove the logo | Remove Logo, at once. Toast: "Logo removed · Undo" | Are you sure you want to remove your logo? |
| Finalize and stop the customer reminder | Finalize and Don't Ask Again, the third button on the customer-only question. Then a toast with no button: "Won't ask again. Change it in Settings › Documents." | Never ask me again · Reminder disabled successfully · an Undo on a finished document |
| Just finalized | The card on the finished document: "Finalized as INV-0042" · "Ready to send to Rosa Kettering." ("Ready to send." without a customer). No sheet, no toast, no button on the card | INV-0042 is finalized! · Success · All done |
| Print a finished document | Print, in the More menu and the row menu. No question, no toast; the system print panel follows | Print INV-0042? · Sent to printer! · Print Document |
| Save a finished document | Save to Files, under Print in the same menus. No question, no toast; the system save screen follows | Download · Export PDF · Saved! |
| Restore a deleted document | Restore (sheet, swipe right, menu). Toast: "EST-0017 restored · Show"; a draft with no number, "Draft restored · Show". Show opens it | Recover · Undelete · Restored successfully |
| Copy a document | Duplicate as New Invoice (New Estimate, New Quote), with two choices: For Rosa Kettering and For a New Customer; one plain item when there is no customer. At once. Toast: "New draft copied from INV-0042 · Undo"; from a draft with no number, "Draft copied · Undo" | Duplicate on its own (next to Replace with New Version it doesn't say what you get) · Copied from INV-0042 · This invoice is already paid. Duplicate it? |
| A number that looks like a Social Security number | "This looks like a Social Security number. It prints on every document." under ID Numbers, in ochre | Warning! · Are you sure? |
| Preview from Company | "As it prints. Tap for the full page." Under the page: "Your latest invoice, drawn with the details on Company. Finished documents keep their original look." or "A sample invoice, drawn with the details on Company." | Live preview · See how great it looks |
| Print a draft | Not offered: a draft never prints; finalize it, then Print | Print Draft · Print Preview · Print Proof |
| Bill an estimate a second time | "EST-0017 already has INV-0042" · "INV-0042 is Unpaid, $820.00. Another invoice would bill Rosa Kettering a second time for this job." · Open INV-0042 · Start Another Invoice. For a declined estimate: "EST-0016 was declined. Start an invoice anyway?" · "When you finalize the invoice, EST-0016 is marked Accepted." · Start Invoice | Duplicate invoice detected! · Yes · Continue |
| Cancel an invoice | Void Invoice. "INV-0042 stays in your records, marked Void, and won't count as owed." | This action cannot be undone. Proceed? |
| A next number already used | "INV-0012 is already used. The next free number is 0044." under the field, with Use 0044; the typed number stays | Invalid number · The number was changed to 0044 |
| An invoice taxed differently from its estimate | Under the totals: "EST-0019 was $820.00 with Sales tax (6%). This invoice uses 7%." · Use 6% (Remove Tax, Add Sales tax (6%)). After choosing: "Tax rate from EST-0019, 6%." · Use 7% | Tax mismatch detected · Fix tax |
| The estimate has a newer version | Above the page of the invoice draft: "EST-0019 has a newer version, v2." No button | Update your invoice to match |
| A draft in another currency | Under the total: "This draft is in MXN." | Currency mismatch |
| A new version after the business details changed | The version banner adds: "Prints your business details as they are now." | Check your company details before finalizing |
| The device's date looks wrong at finalize | Added to the finalize question: "This iPhone's date is Dec 1, 2025, which is before INV-0042 (Dec 18, 2026)." The buttons stay | Warning: check your date and time settings |
| The open draft was finalized or deleted elsewhere | The editor closes with "EST-0019 was finalized." or "This draft was deleted." | This document can no longer be edited |
| Tax switched on with no rate | Footer under the rate: "Tax is added to documents once a rate is entered." | Enter a tax rate to continue |
| A negative price | "Prices can't be negative. Discounts aren't supported yet." | Invalid price |
| A save fails for lack of space | Couldn't Save That Change · "There's no space left on this iPhone." · Try Again | Error: disk full |
| A finished document's PDF is not on the device | In place of the page: "This document's PDF isn't on this iPhone yet." Share, Print and Save to Files are disabled; no question | Couldn't Prepare the PDF · Try Again |
| The documents cannot be opened | Couldn't Open Your Documents · Try Again; Share Diagnostics in the More menu | Database error · Reset App |
| PDF creation fails | "Couldn't create the PDF. Your invoice is saved. Try again." | Oops! Something went wrong. |
| Voice not available | "Voice isn't available on this iPhone. You can type the job instead." | Unsupported device detected. |

### 3.1 Word list

| Prefer | Instead of |
| --- | --- |
| Job | Project, engagement |
| Line item | Entry, row, record |
| Labor (or Time, when the user has chosen it in Settings), Materials, Other | Services, goods, miscellaneous; both words on one screen outside the setting |
| Amount due, Estimate total | Grand total, balance (on estimates) |
| Owed to you | Outstanding receivables |
| Top (the bubble that scrolls the Documents list back up; VoiceOver: Scroll to top) | Back to top, Scroll up, Go to top |
| 1.5 hr, 0.25 hr, 2.5 days | 1.50 hr, ¼ hr, 1½ hr, 2 1/2 days |
| Delete (lines, drafts and estimates), Void (invoices) | Trash, destroy, discard |
| Describe the Job (the button and the sheet title); Describe the job in running text | AI assistant, smart entry, magic |
| Replace with New Version (the action); v2, Previous Versions, Replaced (the result) | New version, Revise, Edit (as action names) |
| Duplicate as New Invoice, New Estimate or New Quote (a document), then For Rosa Kettering or For a New Customer; Duplicate (a line, inside the line sheet) | Duplicate (a document), Copy, Clone |
| Save to Files | Download, Export PDF, Save PDF |
| Add Another Line (the line sheet's button, with the plus symbol) | + Another Line, Add Line, New Line |
| Updates the estimate as you type; On the estimate (the line sheet's status; the word follows DocumentTerm and the kind, section 3.2: quote, invoice) | Saved, Saving…, Added!, Synced |
| The checkmark (read as Done) to finish: on the line sheet it closes the line, on the page it ends editing. Done, with the checkmark, on the line sheet's keyboard bar once the line is complete | Hide Keyboard, a keyboard symbol, a Done bar over the page's keyboard, Done on an unfinished line |
| Mark Paid, Mark Unpaid (title-style, section 3.3) | Mark paid (sentence case), Mark as Paid, Record Payment, Revert Payment |
| Business Name (the profile's name field), with the hint Or your own name; Company stays the screen's title and Company Profile the Settings row | Company Name, Your Name, Optional (in the name field) |
| Add Your Business Details (your, so it is not taken for Job Details); Finalize EST-0019 without your business details? and Finalize EST-0019 without your business details or a customer? (asked only when no name, logo, address, phone or email says who sent it) | Add Business Name, Add Business Details, without a business name? |

Never use: effortless, seamless, made easy, supercharge, magic, smart, AI-powered, exclamation points, "Let's get started", "Oops".

### 3.2 Estimate or Quote

The user chooses the word (Requirements TERM). Every example in these guidelines uses Estimate, the golden screens' default; with Quote chosen, each use changes as below. Get the article right (an estimate, a quote). Finished documents keep the word they were finalized with. The Settings label and its screen title are written **Estimate or Quote**, title-style like every Settings row (section 3.3). The chosen word has two forms: a title-style form for buttons, menu items, titles and row labels (New Estimate, Delete Quote, Share Estimate, Next Quote) and a lowercase form for running text (There's no customer on this estimate.). Never hard-code either word.

| Where | Estimate | Quote |
| --- | --- | --- |
| List filter, Export switch | Estimates | Quotes |
| New sheet | New Estimate · Invoice from an Estimate · Copy an estimate's lines into a new invoice. | New Quote · Invoice from a Quote · Copy a quote's lines into a new invoice. |
| Picker | Choose an Estimate · Search estimates | Choose a Quote · Search quotes |
| Row type, editor and PDF title | Estimate draft · Estimate | Quote draft · Quote |
| Totals | Estimate total | Quote total |
| Describe the job | Adds to the estimate | Adds to the quote |
| Finalize and share | Finalize EST-0019? · Finalized as EST-0019 · Finalize EST-0019 without a customer? | Finalize QUO-0019? · Finalized as QUO-0019 · Finalize QUO-0019 without a customer? |
| Draft from the picker | Finalize and accept this estimate? · EST-0019 finalized and accepted | Finalize and accept this quote? · QUO-0019 finalized and accepted |
| Already invoiced | EST-0017 already has INV-0042 | QUO-0017 already has INV-0042 |
| Picker, nothing to invoice | No estimates without invoices · Estimates you haven't invoiced appear here. · No estimates yet · Make an estimate first, or start an invoice from scratch. · New Estimate | No quotes without invoices · Quotes you haven't invoiced appear here. · No quotes yet · Make a quote first, or start an invoice from scratch. · New Quote |
| Estimate menu | Delete Estimate · Duplicate as New Estimate | Delete Quote · Duplicate as New Quote (by the word chosen now, since the copy is a new draft) |
| Settings | Estimates Valid For · Next Estimate | Quotes Valid For · Next Quote |
| Setup and Company footers | every estimate and invoice | every quote and invoice |
| Start Invoice from Estimate (voice examples) | Start Invoice from Estimate | Start Invoice from Quote |

Unchanged with either word: status words (Open, Accepted, Declined, Expired), Prepared for, Valid until, and all invoice copy.

### 3.3 Capitalization

The app follows Apple's convention, as Apple's own apps do and as iOS draws its own controls (Cancel, Done, Save to Files):

- **If you tap it, or it names a screen: title-style.** New Invoice, Mark Paid, Add Line Item.
- **If you read it: sentence-style.** Messages, hints, status lines, footers.

**Title-style.** Capitalize every word except articles (a, an, the), coordinating conjunctions (and, or, but, nor), prepositions of four letters or fewer (to, of, from, with, in, on, at, by, for, as, per) and "to" in an infinitive. Always capitalize the first and last word, whatever they are. Capitalize both parts of a hyphenated word only when each is a real word. Examples: Start Invoice from Estimate · Replace with New Version · Choose from Contacts · Describe the Job · Estimate or Quote · Mark Open Again · Remind If No Customer · Estimates Valid For.

| Kind of text | Style | Examples |
| --- | --- | --- |
| Buttons, including toolbar and bar buttons | Title | New Invoice · Add Line Item · Mark Paid · Describe the Job · Try Again · Share Diagnostics |
| Menu items and context-menu items | Title | Mark Unpaid · Replace with New Version · Delete Draft · Void Invoice |
| Navigation bar and sheet titles | Title | New Estimate · Check the Lines · Company · Recently Deleted |
| Settings rows, form field labels, switch labels, picker labels | Title | Business Name · Customer Phone · Charge Sales Tax · Valid Until · Invoices Due |
| Section headers in Settings and forms | Title | ID Numbers · Taxable by Default · All Currencies |
| Segmented controls and filters | Title | All · Estimates · Invoices · Drafts · Labor · Materials · Other · Sq Ft |
| Confirmation and alert titles that are fragments | Title | Couldn't Open Your Documents · Couldn't Prepare the PDF |
| Confirmation and alert titles that are full sentences or questions | Sentence | Finalize EST-0019? · Finalize EST-0019 with 1 unfinished line? · The logo couldn't be saved |
| Buttons inside alerts and confirmations | Title | Delete Now · Fix Them First · Add Them First |
| Messages, footers, explanations, empty-state text | Sentence | Your documents are still on this iPhone. Nothing has been deleted. |
| Empty-state headings | Sentence | No line items yet · No documents yet |
| Status lines in lists and on documents | Sentence | Unpaid · Due Dec 18 · Overdue · 17 days · Paid |
| Short notices (toasts) and their text | Sentence | 4 lines added · INV-0041 marked unpaid |
| Placeholders inside fields, search prompts | Sentence | Customer name · Terms, deposits, instructions · Search estimates |
| Validation messages and line notes | Sentence | This amount is too large · Needs a description and a price |
| Values shown at the right of a Settings row, and the choices on its screen | Sentence | Due on receipt · 30 days · Not allowed · Getting ready |
| Permission purpose strings | Sentence | As written in VOICE-24 |
| VoiceOver labels | Sentence | Scroll to top · Your logo; except where the label is the visible button title |

The same words in two roles are two strings: Valid Until (the editor's field label) and Valid until (printed on the document); Due on Receipt (the calendar's button) and Due on receipt (the value); Sales Tax (the Settings row and screen) and Sales tax (the default label printed on documents).

**Decided exceptions** (owner, December 14):

1. **Owed to you** stays sentence case, on Documents and in the bar when scrolled. It introduces a number; it is not a control.
2. **Documents stay paperwork.** The PDF, Preview and thumbnails do not change: Billed to, Prepared for, Amount due, Estimate total, Valid until stay as they are. On the editor page, the controls and field labels are title-style (Add Line Item, Choose from Contacts, Job Name, Customer Phone, Customer Email, Job Details, Valid Until, Add Your Business Name); the printed labels, column headers and totals (Billed to, Prepared for, Description, Amount, Subtotal, Estimate total) and the placeholders stay.
3. **Describe the Job** on its button, as a sheet title and as the Settings group header; Describe the job in running text (messages, the hint, the privacy summary).
4. **Status words** (Open, Accepted, Declined, Expired, Unpaid, Overdue, Paid, Void) keep their single capital wherever they appear.
5. **Proper names and acronyms** keep their own capitals in either style: Contacts, iCloud, Face ID, PDF, CSV, US Letter, A4, Tax ID, Apple Account.
6. **Document numbers and prefixes** (INV-0042, EST-0019) are unchanged.

System labels (Cancel, Done, Back, the share sheet, the contact picker) are Apple's and are never overridden. Golden screens drawn before December 14 still show sentence-case labels; until they are redrawn, this section wins over the picture for capitalization only.

When pointing people to iOS settings, say "the Settings app" and name the feature ("You can turn it on in the Settings app"), never a menu path such as Settings › Apple Intelligence & Siri: Apple renames and moves those pages, and the copy would go stale. Status values in Settings (Allowed, Not allowed, On, Off, Getting ready) are plain secondary text, not status colors. Settings footers explain consequences; they make no privacy promises.

> **Note:** Voice entry never asks the user a question. Check the Lines shows how each line was read in its detail line (Flat rate, 6 hr × $85.00), and the user taps a line to change it.

---

