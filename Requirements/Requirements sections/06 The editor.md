## 6. The editor

The editor shows the document as a page that looks like its PDF. Lines on the page are read-only text, exactly as the customer will see them. Tapping a line opens the line sheet, where editing happens with large fields. This keeps the document-shaped editor v1 wanted while avoiding cramped inline fields and keyboard problems.

### 6.1 The page

#### EDIT-01 · Page layout

**Priority:** Must

The editor shows a white page containing, in order: the company header; the document type, number (or Draft) and date; Prepared for (estimate) or Billed to (invoice) with the customer name; Job Details; the due date (invoice) or valid-until date (estimate); the Description and Amount table of lines; Add Line; Subtotal, Tax and Total; and Notes.

On wide screens the editor page is never wider than the real page at actual size (612 points for US Letter, 595 for A4) and is centered in its pane, so it lines up with what Preview shows (ADAPT-02, SEND-12). Its text does not scale; it is an editing surface, not the PDF.

**Acceptance**

- [ ] The page shows the same content, in the same order, with the same labels and totals as the PDF. Its layout is the editor's own (large type, Description and Amount with a detail line under each description) whichever template is chosen.

#### EDIT-02 · Top bar

**Priority:** Must

The top bar has Back (to Documents), the document type as title and the More menu. Preview is a full-width tinted glass button at the bottom of the editor, with Describe the Job as a glass button beside it (VOICE-01; screens 12 to 14).

Its More (•••) menu holds Preview, then Delete Draft in a section of its own, and nothing else (owner, December 17; screen 14c to be redrawn). Preview there does exactly what the bottom button does: it is unavailable with no line (VAL-01), and it goes to and marks a line or total that is too large (VAL-02). The bottom button stays the main way in and does not move; while a field has the cursor it makes room for the keyboard, and the menu's Preview is still there. Preview's own More menu holds only Delete Draft (SEND-01). Duplicate is in the list row's menu (NEW-07).

While a field on the page has the cursor (the customer name, the Job Details fields or Notes), a checkmark button sits in the top bar after More, drawn in the system's confirm style and read by VoiceOver as Done; tapping it ends editing, and it goes when no page field has the cursor. There is no bar over the keyboard for the page's fields, and no Done button on one; the one exception is Customer Email's domain buttons, until an @ is typed (EDIT-16). Editing also ends with the return key on single-line fields (EDIT-03, EDIT-04), a tap on any part of the page that is not a field, or scrolling the page. Tapping a line still opens it (owner, December 17, editor fixes; canvas Estimate editor: fixes and ideas).

**Acceptance**

- [ ] Preview is enabled whenever the document has at least one line.
- [ ] With the cursor in the customer name, Notes or a Job Details field, the top bar shows the checkmark and no bar sits over the keyboard; tapping it puts the keyboard away and keeps what was typed.
- [ ] Tapping the totals or the table header while typing on the page puts the keyboard away.
- [ ] The editor's More menu shows Preview and Delete Draft, in that order, in two sections.
- [ ] With no line, Preview in the menu is unavailable; with a line too large, it marks and opens that line as the button does.

#### EDIT-03 · Customer name

**Priority:** Must

The customer name is typed directly on the page in a single field. It is optional. As the user types, customer names from their own documents (drafts and finished, not deleted) that match are suggested under the field, most recently used first, up to three, without duplicates. Choosing one fills the name and, when those fields are empty, the customer phone and email from that customer's most recent document; the address is never filled, because each job may be somewhere different. The name is printed on the page at 16 points, bold, one step above the lines, with a tap target of at least 44 points. While the name field has focus, a Choose from Contacts button (the person symbol, 44 by 44 points, read as Choose from Contacts) sits at the end of the field, so it takes no space on the page otherwise; the suggestions under the field are past customers only, up to three, one line each: the name in semibold, then the job and number in gray, cut off at the end when they do not fit (owner, December 16; screen 12b to be redrawn). Each suggestion is its own bubble, the shape the address suggestions use (EDIT-05): a 6-point gap between them, 12-point corners, at least 44 points tall, the pale blue fill, and no border around the group (owner, December 19, board B · Bubbles; https://claude.ai/artifact/1KhrV9Hq4KsjyRkvB7nuGp). They carry no clock symbol: every one is from the user's own documents, so there is nothing to tell apart (assumed; to be confirmed by the owner). The button opens the iPhone's own contact picker, which needs no Contacts permission; choosing a person fills the name, and the phone (mobile first) and email where those are empty, never the address. The app keeps no copy of the user's contacts. Nothing is kept outside the documents themselves: there is no customer list (2.3). The return key reads done and ends editing; there is no bar over the keyboard (EDIT-02).

**Acceptance**

- [ ] Typing a name updates the page and the list row; leaving it blank is allowed everywhere.
- [ ] With Rosa Kettering on an earlier invoice with a phone and email, typing Ros suggests Rosa Kettering; choosing it fills the name, phone and email, and leaves the address empty.
- [ ] Choosing a suggestion never replaces a phone or email the user already typed.
- [ ] Typing Ros shows each past customer on its own pale blue bubble, one line each, with a gap between them and no border around the group.
- [ ] Choose from Contacts opens the system contact picker with no permission prompt; picking a contact fills name, phone and email.
- [ ] The Choose from Contacts button shows only while the name field has focus, and no Contacts row appears among the suggestions.
- [ ] Typing a name and pressing return puts the keyboard away and keeps the name.

#### EDIT-04 · Job Details

**Priority:** Must

Below the customer name, a Job Details row is collapsed by default, and the whole row is one button (VoiceOver: Job Details, Collapsed or Expanded). Collapsed with something filled in, it shows the filled fields in page ink, the job name on the first line and the address on the second (or the phone and email when there is no address), with a pale blue Job Details capsule and a down chevron on the right. Collapsed and empty, it shows only the capsule, reading Add Job Details; there is no hint text (owner, December 16, reversing the hint decided in 1.36). Expanded, the four optional fields, Job Name, Address, Customer Phone and Customer Email, sit together in one pale box headed Job details · optional, with a Hide capsule and an up chevron (screens 12, 12b, 12c to be redrawn). Coming back from Preview with Show or Fix Them First closes it even if it was left open, because the user came back for a line (SEND-01, SEND-10; owner, December 16); Edit leaves it as it was. The phone is formatted for the device region as the user types (any other characters are kept as typed). The phone keypad has no letters, so in the North American plan the digits typed past a full number are its extension, up to six: 515555016312 shows (515) 555-0163 ext. 12, and deleting them leaves the number (owner, December 18). An email that does not look like an address (no @ or no dot after it) shows Check this email under the field; nothing is blocked. The return key ends editing in Job Name, Address and Customer Email; the phone pad has no return key, so the top bar's checkmark, a tap on the page or a scroll ends it there (EDIT-02). No bar sits over the keyboard.

**Acceptance**

- [ ] With job name Kitchen remodel and address 803 Sorrel Ct, the collapsed row shows Kitchen remodel above 803 Sorrel Ct, and the Job Details capsule.
- [ ] An empty draft shows only Add Job Details; tapping it opens the box, and Hide closes it.
- [ ] Phone uses the phone keyboard and email uses the email keyboard.
- [ ] With the cursor in Customer Phone, the top bar's checkmark ends editing.
- [ ] A US phone typed as 5155550163 shows (515) 555-0163; an email without @ shows Check this email under the field and does not block preview or finalize.
- [ ] A US phone typed as 515555016312 shows (515) 555-0163 ext. 12; one that already reads ext 4 or x4 is kept as typed.
- [ ] Only filled-in fields appear on the PDF.

#### EDIT-05 · Address entry

**Priority:** Should

The Address field offers address suggestions as the user types, in a list under the field. Matching addresses from the user's own documents (drafts and finished, not deleted) come first, most recently used first and without duplicates; below them come suggestions from Apple's address search (MapKit), weighted to the device's region with no location permission. Choosing one fills the field. Typing a free-form address is always allowed. Without a network connection only the user's own addresses are suggested, and nothing shows an error. Return ends editing, as in the other Job Details fields (EDIT-04).

**Acceptance**

- [ ] Typing 803 Sor shows suggestions; choosing one fills the full address.
- [ ] With 803 Sorrel Ct used on an earlier estimate, typing 803 Sor lists it first, above Apple's suggestions.
- [ ] In airplane mode, typing still works, earlier addresses are still suggested and no error appears.

**Before typing** (owner, December 18, option C; https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j; the keyboard revised December 19). While it is empty, the Address field opens on the numbers keyboard, as Company's does (PROF-02), because an address starts with a street number; ABC is one tap away, and an address already filled in opens on letters. The keyboard is chosen before the field takes the cursor and is never changed under it: iOS has none that opens on numbers and then gives letters, and swapping it mid-word would move the keys under the user's thumbs. This reverses the December 18 rule that Job Details' address kept the letter keyboard. As soon as the Address field has the cursor while it is empty, it shows up to three recent addresses at once, without duplicates: first the address on this customer's most recent document (the customer name matching exactly after trimming spaces and ignoring letter case), then the most recently used other addresses from the user's documents (drafts and finished, not deleted), as above. With no addresses yet, nothing shows until typing starts. Typing switches to the list above. Choosing one fills the field. Before typing only the user's own documents are read, and nothing goes to Apple (PRIV-01).

**Bubbles** (owner, December 19, board B · Bubbles; https://claude.ai/artifact/1KhrV9Hq4KsjyRkvB7nuGp; replaces the suggestion card of December 18). The choices under the field are separate bubbles, the same on the page and on Company (PROF-02): a vertical stack with a 6-point gap, and no border, fill, heading or symbol around the group. Each bubble is a button with 12-point corners, at least 52 points tall, 14 points of padding at the sides, no shadow, and two lines: the street in body text, the rest under it in secondary text; before typing, that second line also says where the address came from: Brindle Falls · Rosa Kettering, last job for this customer's own, or used Dec 2 for the others. While typing, the part of the street that matches what was typed is bold and the rest regular; before typing nothing has been typed, so the whole street is semibold.

- A bubble from the user's own documents has the pale blue fill and a small clock symbol in action blue at its trailing edge. A bubble from Apple's search is white with the normal hairline border. Before typing every bubble is the user's own.
- There is no visible heading: the words Suggested addresses and Recent are not shown. VoiceOver still announces the list when it appears: Recent addresses, 3 suggestions, or Suggested addresses, 3 suggestions. The clock is hidden from VoiceOver; a bubble from the user's own documents reads its address and then from your documents.
- The page shows up to four bubbles, and three where four would not all stay above the keyboard. That is worked out from the room the editor has, never from the device model (ADAPT-05); the one dropped is the fourth, and the list itself still holds up to four.
- Bubbles inside the Job Details box are an approved exception to the rule against containers inside containers (Styling Guidelines section 11).
- Nothing about what is suggested, or what choosing does, changes.

- [ ] On a new estimate for Rosa Kettering, after an earlier document for her at 803 Sorrel Ct, tapping the empty Address shows 803 Sorrel Ct first, labeled Rosa Kettering, last job, before anything is typed.
- [ ] Typing 2 replaces the list with that text's matching suggestions.
- [ ] On a first-ever document, the empty Address field shows no list.
- [ ] With no network, the recent list still shows.
- [ ] Typing 803 Sor shows separate bubbles with no heading; before typing there is no heading either, and VoiceOver says Recent addresses with the count.
- [ ] Typing 803 Sor shows 803 Sor in bold and rel Ct regular on the bubble for 803 Sorrel Ct; before typing the whole street is semibold.
- [ ] A bubble from the user's own documents is pale blue with a clock at its trailing edge, and VoiceOver reads it ending from your documents; one from Apple is white with a hairline border and no clock.
- [ ] With four suggestions, every bubble shown is above the keyboard: four where they fit, three where they don't.
- [ ] Tapping an empty Address opens the numbers keyboard; tapping one that holds 803 Sorrel Ct opens the letter keyboard.

#### EDIT-06 · Company header on the page

**Priority:** Must

The company header shows the current company profile: the logo and name, then the same contact lines as the PDF in the same order (the address; phone, email and website; the ID numbers; PDF-03). Tapping it opens the company profile editor. It cannot be edited inline.

The logo (36 points high) and the document block (title; number and date; the Re: line when there is one) share the first row, the logo at the left and the document block at the right, both at the top. The company name and the contact lines run the full width of the page under that row, so a long name or email wraps far less. With no logo, the company name (or Add Your Business Name) takes the left of the first row and may wrap there; the contact lines still run the full width below. A contact line never starts with a bar: each separating bar stays with the item before it, so a long email or website moves to the next line whole. The whole block is one button that opens the company profile. Only the editor page changes; the PDF, Preview, thumbnails and the letterhead on Company keep their layout (owner, December 17, editor fixes).

When nothing identifies the sender, the header shows Add Your Business Name in action blue (screen 12c). The sender is identified when the company profile has a business name (not blank), a logo, an address, a phone number or an email address; a website, ID numbers or payment instructions alone don't count (SEND-10; owner, December 18, so the editor and Finalize agree). With a phone or email and no name, the header shows those contact lines with no placeholder. Tapping the placeholder tapping it opens the company profile editor. It is never shown in the preview or printed: there the header is empty. A logo with no name shows the logo alone, with no placeholder, because many logos carry the name.

**Acceptance**

- [ ] Changing the company name in the profile updates the header on every draft, and on no finalized document.
- [ ] With no business name, logo, address, phone or email, the editor shows Add Your Business Name, and the preview and PDF show no business header text.
- [ ] With only a phone number in the profile, the editor's header shows the phone and no Add Your Business Name.
- [ ] With a logo and no name, the editor shows the logo and no placeholder.
- [ ] A phone number in the profile shows in the editor's company header, as it does on the PDF.
- [ ] With a long company name, the header's name and contact lines are wider than 80 percent of the page, and the document block stays beside the logo.
- [ ] No contact line on the editor page starts with a bar.

#### EDIT-07 · Lines on the page

**Priority:** Must

Each line shows its description, a detail line and its amount. The detail line reads Category · quantity unit × price (for example Labor · 3.5 hr × $80.00) or Category · Flat rate. An unfinished line keeps what it has: with no price, Labor · 2 hr; with no quantity (or 0), Labor · $85.00 per hr (per day, each, per ft, per sq ft); with neither, the category word alone. Its amount is left blank and counts as 0; a typed price of 0 shows $0.00. A line with no description shows No description in gray on the page. Quantities drop trailing zeros and are always decimals in the device's style, never fractions: 1.5 hr, 0.25 hr, 2.5 days, 0.333 hr (not 1.50 hr, ¼ hr or 1½ hr). A price beside a quantity, the rate, shows the currency's decimals at least and as many as were typed, up to three, so 100 ft × $0.125 stands beside the $12.50 it multiplies out to (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj); the per forms follow ($0.125 per ft), and so do the PDF and the thumbnails (PDF-04). Amounts and totals keep the currency's decimals. Units are written the same way on the page, the PDF and the thumbnails: hr, days, ea, ft and sq ft (3.5 hr, 2 days, 8 ea, 12 ft, 120 sq ft); there are no singular forms. Where a unit stands without a quantity, such as the unit column of the export spreadsheet, it is written hr, day(s), ea, ft and sq ft. A drag handle sits at the start of each line.

On the editor page each line is a rounded row, so it reads as something to pick up: 12 point corners, a 1 point hairline, a white fill and 6 points between rows, with no dividers between lines. The open line and a newly added line fill the rounded row with the pale blue tint, and the open line also has a 1.5 point action-blue outline (EDIT-10); a line with an ochre note (Needs a price, VAL-04, or Check this number, VOICE-49) has a 1.5 point ochre outline and the pale ochre fill; a line too large is filled and outlined in the overdue colors (VAL-02). Too large wins over everything, then open, then the ochre note. The tint draws over the row's own fill, so a just-added unfinished line fades from blue to ochre, keeping its ochre outline throughout (owner, December 18). Preview, the PDF and the thumbnails keep flat lines (owner, December 17, editor fixes).

**Acceptance**

- [ ] A 3.5-hour labor line at $80 shows Labor · 3.5 hr × $80.00 and $280.00.
- [ ] A quantity typed as 1.50 shows 1.5 hr on the page and the PDF; .25 shows 0.25 hr.
- [ ] A flat material line of $500 shows Materials · Flat rate and $500.00.
- [ ] A 2-day labor line at $520 shows Labor · 2 days × $520.00; a permit line of 2 at $75 shows Other · 2 ea × $75.00.
- [ ] A labor line with 2 hours and no price shows Labor · 2 hr and no amount; one with $85 and no hours shows Labor · $85.00 per hr and no amount.
- [ ] On the editor page every line is its own rounded row with a hairline; the PDF's lines are unchanged.
- [ ] A materials line of 100 ft at 0.125 shows Materials · 100 ft × $0.125 and $12.50, on the page and on the PDF.

#### EDIT-08 · Reorder and delete lines

**Priority:** Must

Lines can be reordered by dragging the handle (or long press and drag) and deleted by swiping or from the line sheet, including lines with a note or a red reason. There is no separate Edit mode. Reordering uses the system's own list drag, lift and haptics; the rounded rows (EDIT-07) change none of it. Deleting a line either way shows a brief message, Line deleted · Undo, for about five seconds; Undo puts the line back in the same position with its content.

**Acceptance**

- [ ] Dragging line 3 above line 1 changes the order on the page, the PDF and the reopened draft.
- [ ] Swiping a line offers Delete; deleting it updates the total immediately.
- [ ] Tapping Undo on Line deleted restores the line in its place and the previous total.

#### EDIT-09 · Add Line Item

**Priority:** Must

An Add Line Item button below the last line, a full-width pale blue bar at least 44 points tall (Styling Guidelines), adds an empty row at the end of the page at once and opens the line sheet on it (LINE-02) with the description focused. The new row starts from the category, charge-by and Taxable of the last line added in this editing session, or the defaults (LINE-04). It is kept when the sheet closes, when the user taps another row, or on Add Another Line; a row still completely empty then (no description, quantity or price) is removed with no question (LINE-08). There is no separate new line sheet (owner, December 16).

**Acceptance**

- [ ] Tapping Add Line Item shows a new row on the page at once and opens the line sheet on it with the keyboard up.
- [ ] Typing in the sheet updates the row and the total as each character is typed.
- [ ] Swiping the sheet down with nothing typed leaves no row.

#### EDIT-10 · New lines and lines from a description are marked

**Priority:** Must

A line the user adds or duplicates is tinted on the page so the user sees where it landed. The tint starts to fade as soon as the sheet starts to close, whether by the checkmark, Done on the keyboard bar (LINE-14), a swipe or a tap on the page, and is gone in about 1 second, with no hold (owner, December 18; https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL; before that it held for 2 seconds after the sheet had closed and then faded over 0.8 seconds, which read as the line still being selected). A line that has to scroll into view starts its fade once it is on screen. With Add Another Line, the line being left starts to fade at that moment, and the new row is the open line, not a fading one. With Reduce Motion on, the tint stays for 1 second and goes without a fade. When the sheet closes on a new line, the page scrolls it into view, a light haptic plays, and VoiceOver says Line 4 added, $170.00. The tint is drawn inside the row, the same pale blue as the open line, over the row's own fill. A line that is unfinished when the sheet closes gets no new-line tint: its ochre outline, fill and note show at once, with no fade (VAL-04), it still scrolls into view with the same haptic, and VoiceOver says what it needs (Line 4 added, needs hours and a price). (Owner, December 14, 16 and 18; before December 14 the tint stayed until the editor was closed.) Lines added from a description, spoken or typed, are labeled FROM YOUR DESCRIPTION · CHECK IT and stay tinted until the user opens them or confirms the document at Preview.

**Acceptance**

- [ ] After a complete new line's sheet is closed, the line's tint is already fading, and about a second later it looks like every other line.
- [ ] A Labor line with only a description, closed, shows the ochre outline, fill and note at once and is never tinted blue.
- [ ] Two lines from a description stay tinted until each is opened or Preview is tapped.

#### EDIT-11 · Totals

**Priority:** Must

The page shows Subtotal and Tax only when tax applies to the document; otherwise it shows the total alone, so the same figure never appears twice. The total is recalculated on every change. The PDF and every template follow the same rule (PDF-03).

**Acceptance**

- [ ] Adding a $500 line raises the total by $500.00 immediately.
- [ ] With tax off, the page and PDF show only the total; with tax on and a taxable line, they show Subtotal, the tax line and the total.

#### EDIT-12 · Notes

**Priority:** Must

A Notes field at the bottom of the page holds free text for the customer: terms, deposits received, instructions. It is optional and prints on the PDF only when not blank. Return starts a new line; the top bar's checkmark, a tap on the page or scrolling ends editing (EDIT-02).

**Acceptance**

- [ ] Whitespace-only notes do not print.
- [ ] Two lines typed with return between them stay two lines after the checkmark or a tap on the page ends editing.

#### EDIT-13 · Autosave

**Priority:** Must

Drafts save automatically. Page fields save within one second after typing stops and when the editor closes; the line sheet saves when it closes, when the user switches lines and on Add Another Line. Saves never happen on every keystroke.

**Acceptance**

- [ ] Typing a customer name and force-quitting after two seconds preserves the name.
- [ ] Profiling shows no store save per keystroke while typing.

#### EDIT-14 · Unchanged visits

**Priority:** Must

Opening and closing a draft without changes does not change its modified date or list position.

**Acceptance**

- [ ] Opening an old draft and backing out leaves it in the same list position.

#### EDIT-15 · New line sheet

**Retired** (owner, December 16). New lines use the line sheet (EDIT-09, LINE-02); the keypad quick amounts moved to LINE-03.

#### EDIT-16 · Email domain buttons

**Priority:** Should

While Customer Email in Job Details, or Email on Company (PROF-02), has the cursor and its text has no @ yet, iOS's own keyboard bar shows up to four domain buttons, such as @gmail.com (owner, December 18, option B; https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j). iOS's email keyboard has @ and . but no .com key, and the old hold-the-period shortcut is gone; Website keeps the URL keyboard with its .com key.

- **Which.** First the domains of the customer emails on the user's own documents, most recently used first, without duplicates; on Company, the business's own email domain comes first, then those. The rest of the four places go to gmail.com, icloud.com, yahoo.com and outlook.com, in that order, for the US launch (PLAT-06; other regions in 27.2). Never more than four, so the choice stays quick.
- **Tapping one** adds @ and the domain to the typed name, keeps the cursor in the field at the end, and the bar goes, because the text now has an @. The bar also goes when @ is typed or the field loses the cursor.
- **Look** (owner, December 18; https://claude.ai/artifact/4KWA2K1rUqjHR3A3T3sdqS). Neutral capsules with semibold ink text, 44 pt tall and 8 pt apart, the same helpers as the line sheet's quick amounts (Styling Guidelines, Keyboard bar); never blue. When four don't fit at the current text size, the row scrolls sideways, and the cut-off end fades so it is clear there is more; there is no scroll bar, and the text is never made smaller than Dynamic Type sets it. A tap gives a light haptic. The page keeps the field above the bar.
- **VoiceOver** reads each as Add at gmail.com (gmail dot com).
- Check this email (EDIT-04), AutoFill and Choose from Contacts are unchanged. The domains come from the documents on the device; nothing is logged or sent anywhere.

**Acceptance**

- [ ] Typing rosa.k in Customer Email shows @gmail.com, @icloud.com, @yahoo.com, @outlook.com over the keyboard; tapping @gmail.com gives rosa.k@gmail.com and the bar goes.
- [ ] After a document with a customer email at brindlefalls.example, that domain is the first button.
- [ ] Typing @ by hand hides the bar.
- [ ] Company's Email shows the same bar, its own domain first, and Website still uses the URL keyboard with its .com key.
- [ ] Never more than four buttons.

### 6.2 The line sheet

#### LINE-01 · Opening the sheet

**Priority:** Must

Tapping a line on the page, or Add Line Item (EDIT-09), opens the line sheet for that line. The line stays highlighted on the page, and the page scrolls so the line sits above the sheet.

The sheet rests at the height of its content with the keyboard down (the header, the fields, Taxable when shown and the bottom row), so dragging it up leaves no blank space under the fields. It offers full height only when its content is taller than the room, as at the largest text sizes; that is decided from the room the screen gives, never from the device. The page stays tappable while the sheet rests (LINE-06), and the room under the last line follows the sheet's real height (owner, December 17, editor fixes).

**Acceptance**

- [ ] Tapping a low line scrolls the page so the line remains visible above the sheet.
- [ ] With the keyboard down, dragging the sheet up does not lift it above its resting height, and its bottom row stays at the bottom with no gap.

#### LINE-02 · Sheet fields

**Priority:** Must

The sheet edits a line, new or existing, over the page. It shows: a label (LINE n, or FROM YOUR DESCRIPTION); under it, a status line; the live line amount; under it, the document's total (Estimate total, Quote total or Invoice total), hidden while the open line is the only line; a round checkmark button after the amount; Description; Category as a three-part control (Labor, Materials, Other); Charge By, showing only the choices for the category (LINE-11); the quantity and price fields; Taxable (only when tax is enabled); and, along the bottom, Delete, Duplicate and Add Another Line (screens 17 and 18 to be redrawn; on iPad, the line panel on screen 46). Nothing has to be tapped to keep a line, and there is no Cancel: swiping down, tapping the page, tapping another row or the checkmark closes the sheet and keeps the line (LINE-08). The checkmark only puts the keyboard away or closes the sheet; it never decides whether a line is kept.

Fields can be filled in any order. A line is complete when it has a description, a price (0 counts) and, where its charge-by uses one, a quantity above 0: exactly when the page would show no Needs… note (VAL-04). The status line reads Updates the estimate as you type in secondary text until the line is complete, then a checkmark and On the estimate in the Paid green, semibold. The word follows the document: estimate, quote or invoice (TERM). The status line shows only until the user has completed three lines with it showing, on this device; it is there to teach that nothing has to be tapped to keep a line, and after that the room goes back to the fields (owner, December 17). A line it shows on keeps it until the sheet moves to another line, so it never disappears while the user types. A fresh install shows it again. VoiceOver reads the status with the header while it shows, and says On the estimate once, quietly, when the line first becomes complete while the sheet is open, not on every keystroke, on every line, whether the status shows or not.

The checkmark is at least 44 by 44 points and read as Done. One tap closes the sheet, keyboard and all, as swiping down does, with the keyboard up or down (owner, December 17: a checkmark reads as done, and a two-step checkmark only closed the keyboard). The bottom row (Delete Line Item, Duplicate, Add Another Line) shows whenever the keyboard is down: a complete line opens that way, and dragging the fields down puts the keyboard away. It is filled action blue with a white glyph when the line is complete, and pale blue with an action-blue glyph when it is not. The checkmark stays at the trailing edge, iOS's confirm position, aligned with Add Another Line in the bottom row; Taxable stays directly under the quantity and price (owner, December 18; https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j): on the leading edge a checkmark reads as Cancel and sits in the hardest corner to reach, and in the header Taxable would crowd the amount and total and leave the price it changes.

While a field has focus, a bar sits over the keyboard instead of the bottom row. Its helpers, the quick amounts and Next, are neutral capsules with ink text, 44 pt tall; Add Another Line is the only filled button on the bar, and the filled shape only ever means the line is done (owner, December 18; option D; https://claude.ai/artifact/4KWA2K1rUqjHR3A3T3sdqS; Styling Guidelines, Keyboard bar). On the left, only in the quantity field and never with Flat, are the quick amounts (LINE-03), scrolling sideways under a fade when they don't fit. On the right is Next, a neutral helper (read as Next field), which moves to the next empty field after the focused one, in the order Description, quantity, price, wrapping round to the start (Flat has no quantity); there is no Next when the focused field is the only empty one. Once the line is complete, Next gives way to Add Another Line, a filled action-blue capsule, in whichever field has focus; it never scrolls or shrinks, and may drop its plus symbol when space is short. There is no Hide Keyboard and no Done on the bar. Any field can still be tapped at any time, and a new row still opens with the description focused (EDIT-09). Duplicate is unavailable on a new row with nothing typed. (Owner, December 17, editor fixes; canvas Estimate editor: fixes and ideas.)

The sheet covers the page's total band whether the keyboard is up or down, so the document's total sits under the line amount, for example Estimate total $680.00. Its label is the page band's own: Estimate total, Quote total or Invoice total, in sentence case, since it is read, not tapped. Its figure is exactly the page band's, after any discount and tax, with the open line as typed; the sheet and the page never disagree. It changes on every keystroke with the line amount and the page (LINE-05), directly, with no count-up and no transition. It shows with the keyboard up and down, as part of the header. It is hidden while the open line is the document's only line, where it would repeat the line amount, and shows once a second line exists, including the new row Add Another Line opens, which is on the page: the total shows as soon as the row opens, before anything is typed (owner, December 18). It stays after the status line retires. It is secondary text, smaller than the amount, regular weight, with tabular figures, right-aligned under the amount on one line; it may scale down at large text sizes but the number is never cut off. VoiceOver reads it as part of the header right after the line amount (Line 2, $170.00, Estimate total $680.00) and never announces it on a keystroke. (Owner, December 18; option C; https://claude.ai/artifact/P4oxEMcSGNB77e7z9jNM88.)

**Acceptance**

- [ ] All fields and buttons are at least 44 points tall, and text inputs at least 52 points.
- [ ] With the cursor in the price and the description and hours empty, Next goes to the description, then the hours; with only the hours empty, Next goes to the hours.
- [ ] With the cursor in the only empty field, the bar shows no Next; on a complete line it shows Add Another Line in every field and no Next.
- [ ] The status reads Updates the estimate as you type on a new row and On the estimate once description, quantity and price are in; on a quote it says quote and on an invoice it says invoice.
- [ ] After three lines have been completed, the fourth line's sheet has no status line; the third keeps its status until the sheet moves on.
- [ ] One tap of the checkmark, with the keyboard up, closes the sheet and the keyboard, and the line is kept.
- [ ] When the line is complete, the bar shows Done and Add Another Line. Done does exactly what the sheet's checkmark does (LINE-14).
- [ ] No button on the bar reads Hide Keyboard.
- [ ] On an unfinished line, Next is a neutral capsule at the trailing edge; on a complete line, Add Another Line is the only blue button on the bar.
- [ ] On the smallest supported iPhone, every field and the bar sit above the keyboard.
- [ ] On a $510.00 estimate, opening a new line and entering Labor, Hours, 2 × 85 shows $170.00 and, under it, Estimate total $680.00, updating as each character is typed.
- [ ] On a quote it reads Quote total; on an invoice, Invoice total.
- [ ] With tax on, the figure equals the page's total band, including tax.
- [ ] Editing the only line of a document shows no total under the amount; once a second line exists, it shows.
- [ ] On the fourth completed line, with no status line, the total still shows.
- [ ] With the keyboard up, the total shows in the header.
- [ ] VoiceOver reads the header as "Line 2, $170.00, Estimate total $680.00".

#### LINE-03 · Units replace flat and unit pricing

**Priority:** Must

Choosing Flat hides the quantity and shows one Amount field. Other choices show two fields joined by ×, labeled for the choice: Hours × Rate per Hour; Days × Day Rate; Qty × Price Each; Feet × Price per Ft; Sq Ft × Price per Sq Ft. Changing the charge-by choice never changes the entered numbers.

While the quantity field has focus with Hours chosen, the bar over the keyboard (LINE-02) also shows +¼, +½ and +1 (screen 15b); with Days, Each, Ft or Sq Ft chosen, +½ and +1, so Materials and Other lines have them too (owner, December 18). Only hours are counted in quarters. Each adds that amount to the quantity (an empty field counts as 0), and the amounts update at once, with a light haptic and no animation. They are neutral capsules at least 44 by 44 points (LINE-02), read by VoiceOver as Add a quarter hour, Add half an hour and Add one hour, with Days as Add half a day and Add one day, or with Each, Ft or Sq Ft as Add a half and Add one. They appear only in the quantity field, and not for Flat, which has no quantity. (Moved here from EDIT-15.)

**Acceptance**

- [ ] Switching a line from Hours to Flat hides Quantity and shows Amount with the same number; switching back shows the old quantity.
- [ ] With Hours at 2, tapping +½ makes it 2.5 and the amount updates; the quick amounts are gone in the price field.
- [ ] +¼, +½ and +1 are each at least 44 by 44 points.
- [ ] A Materials line charged by Each, Ft or Sq Ft, and an Other line charged by Each, shows +½ and +1 in the quantity field and no +¼; charged Flat, it shows none.

#### LINE-04 · Category defaults

**Priority:** Must

A new line defaults to Labor and Hours. Changing the category keeps the charge-by choice when the new category offers it; otherwise it switches to the category's default: Labor to Hours, Materials to Each, Other to Flat.

**Acceptance**

- [ ] On a Labor line set to Flat, tapping Materials keeps Flat.
- [ ] On a Labor line set to Hours, tapping Materials switches to Each; materials are never charged by the hour.

#### LINE-11 · Charge-by choices follow the category

**Priority:** Must

Each category offers only the choices that make sense for it. Labor: Hours, Days, Flat. Materials: Each, Ft, Sq Ft, Flat. Other, for charges that are neither time nor materials (fees, rentals, trip charges, disposal): Each, Flat, starting on Flat (screens 16b and 16c). The control is labeled Charge By and shows only the current category's choices.

**Acceptance**

- [ ] A Materials line never shows Hours or Days.
- [ ] A Labor line shows exactly Hours, Days and Flat.
- [ ] A line created by voice or an older document with a choice its category does not offer keeps its value and shows it as the selected choice until the user changes it.

#### LINE-05 · Live amount

**Priority:** Must

The sheet shows the line amount as the user types, and the page behind it updates live. The status line under the sheet's label (LINE-02) is the visible sign of it: Updates the estimate as you type, then On the estimate once the line is complete. The sheet's header also shows the document total live (LINE-02), because the sheet covers the page's total band.

**Acceptance**

- [ ] Typing 30 and 35 with unit Each shows $1,050.00 in the sheet and on the page.

#### LINE-06 · Switching lines with the sheet open

**Priority:** Must

While the sheet is open, the page above it stays interactive. Tapping another line saves the current line and switches the sheet to the tapped line.

**Acceptance**

- [ ] With line 1 open, tapping line 2 shows line 2 in the sheet and keeps line 1's edits.

#### LINE-07 · Add Another Line

**Priority:** Must

Add Another Line (with the plus symbol), at the bottom of the line sheet and on the keyboard bar once the line is complete, in whichever field has focus, keeps the current line, adds an empty row right below it and switches the sheet to it with the description focused; the sheet stays open. The new row keeps the category and charge-by of the line just kept (and its Taxable setting when tax is on); the description, quantity and price are empty. Return in the last field on a hardware keyboard does the same (ADAPT-04). On the bar it is a filled action-blue capsule and appears only when the line is complete; in the bottom row it is filled when the line is complete and a plain action-blue text button when it is not. It is never required: closing the sheet any other way keeps the line (LINE-08). On the bar, Done sits before it (LINE-14). (Renamed from + Another Line, owner, December 17.)

**Acceptance**

- [ ] Entering three new lines in a row never closes the sheet.
- [ ] Add Another Line is not on the bar of an incomplete line, and is on the bar of a complete line in every field.
- [ ] After Add Another Line on a Materials · Sq Ft line, three times, the sheet is still open and shows Materials and Sq Ft with empty fields.

#### LINE-14 · Done on the keyboard bar

**Priority:** Must

Once the line is complete, by the same test that shows Add Another Line (LINE-07), the line sheet's keyboard bar shows Done before Add Another Line, for new and existing lines alike (owner, December 18; https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL). When Done and Add Another Line are the only two on the bar, Done is at the far left and Add Another Line at the far right, so the two ways to end a finished line, finish and keep going, are never side by side to be tapped by mistake (owner, December 19; replaces Done immediately beside Add Another Line). The sheet's checkmark stays where it is. Done is a neutral helper capsule with the checkmark symbol and the word Done, so Add Another Line stays the only filled button on the bar. It does exactly what the sheet's checkmark does (LINE-08): it closes the sheet and the keyboard and keeps the line. An unfinished line has no Done on the bar; Next leads there (LINE-02). While the quantity field has focus the order is the quick amounts (LINE-03), then Done, then Add Another Line at the trailing edge; Done scrolls with the quick amounts when they don't fit, and Add Another Line never scrolls or shrinks. VoiceOver reads Done, button, with the hint Closes the line. This reverses the December 17 rule that no button on the bar reads Done: the bar then also had Hide Keyboard, and a single neutral Done beside the one filled action is not clutter.

**Acceptance**

- [ ] On a complete line, the bar shows Done and Add Another Line; tapping Done closes the sheet and the keyboard, and the line is kept.
- [ ] On an unfinished line the bar has no Done.
- [ ] With Hours focused on a complete line, Done comes after the quick amounts and before Add Another Line.
- [ ] With the description focused on a complete line, Done is at the bar's left edge and Add Another Line at its right edge.

#### LINE-08 · Closing the sheet

**Priority:** Must

The line sheet has no Cancel, and nothing has to be tapped to keep a line. Swiping it down, tapping the page, tapping another row, or the checkmark (LINE-02) keeps what was typed and closes the sheet (or switches it, LINE-06); the checkmark has the same result as swiping down. A new row with nothing in it (no description, no quantity, no price; a category or charge-by alone is not content) is removed when the sheet closes, with no question. Anything typed is kept, even a line that is unfinished (VAL-04). (Owner, December 16; replaces the discard question of 1.36.)

**Acceptance**

- [ ] Opening Add Line Item and immediately swiping the sheet down leaves no empty line.
- [ ] Typing only a description and swiping down keeps the line, with its ochre note.

#### LINE-09 · Delete from the sheet

**Priority:** Must

Delete removes the line, closes the sheet and shows Line deleted · Undo (EDIT-08). On a new row with nothing typed, Delete just closes the sheet and leaves no row. The system shake or three-finger undo gesture also restores it.

**Acceptance**

- [ ] Deleting a line and using Undo restores it in the same position.

#### LINE-13 · Duplicate a line

**Priority:** Must

Duplicate in the line sheet saves the current line, inserts a copy directly below it with the same description, category, charge-by, quantity, price and Taxable setting, and switches the sheet to the copy so it can be changed (for example a second size of the same material). The copy is tinted as a new line (EDIT-10). On a line with problems (VAL-02), the copy keeps the same values and is marked the same way.

**Acceptance**

- [ ] Duplicating line 2 inserts an identical line 3, moves the old line 3 down, opens the copy in the sheet and raises the total by the line amount.
- [ ] Changing the copy's quantity leaves the original unchanged.

#### LINE-10 · Number entry

**Priority:** Must

Quantity and price use the decimal keypad and accept the device locale's decimal separator, as set by the device's Region in iOS Settings; the app follows the system and has no number-format setting of its own. Quantity accepts up to 9 whole digits and 3 decimals and must be greater than zero unless the unit is Flat. All 3 decimals are kept and shown (0.333 hr), and display follows EDIT-07. Price accepts up to 9 whole digits and 3 decimals and may be zero; for a currency with no minor unit (for example CLP or JPY) it accepts whole numbers only. Currency symbols typed or pasted are ignored. A grouping separator is accepted only where it groups: never first, and with exactly three digits after it (1,234 and 1,234.5). Anywhere else the text is not taken as a number, so 1,5 in a region that writes 1.5 is refused, never read as 15 (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). Digits written in other scripts are read as 0 to 9 in every number field: quantity, price, tax rate, custom days and Next Number. Negative values are not accepted: a line holding a negative price is a problem line, and its reason reads Prices can't be negative. Discounts aren't supported yet. (VAL-02; discounts are deferred, 27.1). A line amount and a document total can each be at most 999,999,999.99 (999,999,999 in a currency with no minor unit). A line over the limit shows This amount is too large under its fields and counts as a problem line, so the document cannot be previewed until it is fixed (VAL-01); a total over the limit shows the same message at the total.

**Acceptance**

- [ ] Pasting $1,500.00 into Price stores 1500.
- [ ] In a Spanish (Spain) locale, 2,5 hours is accepted as 2.5.
- [ ] In a Spanish (Mexico) locale, which writes decimals with a point, 2.5 hours is accepted as 2.5 and a comma is read as a grouping separator, as in the United States.
- [ ] A price of 0 is valid; a quantity of 0 with unit Hours is invalid.
- [ ] 999,999 × 99,999 shows This amount is too large and Preview scrolls to that line.
- [ ] In a United States region, 1,5 and 1,2345 are not taken as numbers; 1,234 is 1234 and 1,234.5 is 1234.5.
- [ ] In a Spanish (Spain) region the roles are swapped: 1.5 is refused and 1,5 is one and a half.
- [ ] Digits typed in another script are read as their values in quantity, price, tax rate, custom days and Next Number.

#### LINE-12 · Description

**Priority:** Must

Description is free text of up to 500 characters (VAL-05; until December 18 it had no limit), shown on up to five lines in the sheet and in full on the page and PDF.

**Acceptance**

- [ ] A 300-character description wraps fully on the page and PDF.

### 6.3 Validation

#### VAL-01 · Required to preview

**Priority:** Must

A document needs at least one line to preview. Only two things block Preview and Finalize: a line whose amount is too large (LINE-10) and a total that is too large. A line missing its description, price or quantity is unfinished, not invalid: it is noted (VAL-04), asked about once at Finalize (SEND-10), printed with blanks (PDF-04) and counts as 0. Nothing else is required. (Owner, December 16.)

**Acceptance**

- [ ] A document with no customer, no job details and one valid line previews without any warning.
- [ ] A document whose only line has a description and no price opens Preview.

#### VAL-02 · Showing problems

**Priority:** Must

When Preview is tapped with a blocking problem, the page scrolls to the first line with one, marks every such line in red with its reason (This amount is too large), and opens the first in the sheet with the field highlighted and explained; a total that is too large is shown in red at the total. A line whose price is not accepted, a negative one, is marked the same way with the reason Prices can't be negative. Discounts aren't supported yet. (LINE-10; owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). Red is used only for these. Ochre marks an unfinished line (VAL-04), which does not block. Rows with a red reason still drag and swipe (EDIT-08).

**Acceptance**

- [ ] 999,999 × 99,999 shows This amount is too large in red and Preview opens that line.
- [ ] A labor line with hours of 0 and a line with no price open Preview; they keep their ochre notes.

#### VAL-03 · No optional-field warnings

**Priority:** Must

The app never warns about a missing customer or job details. v1's Heads up! sheet is not carried forward.

**Acceptance**

- [ ] Previewing without a customer opens the preview directly.


#### VAL-04 · Unfinished lines noted on the page

**Priority:** Must

Swiping the sheet down keeps whatever was typed (LINE-08), so a line may lack its description, quantity or price. Such a line is noted on the page under its detail text, in ochre semibold, before and after Preview: Needs a description; Needs hours, Needs days, Needs a quantity, Needs feet or Needs square feet when the quantity is missing or 0 (never for Flat); Needs a price when there is no price; or the gaps joined (Needs a description and a price, Needs a description, hours and a price, Needs hours and a price). A price of 0 is a price and is never noted. On the editor page, the line's rounded row has a 1.5 pt ochre outline and the pale ochre fill while the note shows (owner, December 18, option C). The outline, the fill and the note appear at once when the sheet closes, on a new line and an edited one alike, with no new-line tint first and no fade (EDIT-10; owner, December 18, second part): a line never turns from new to warning. A line marked Check this number follows the same rule. There is no alert, sound or icon, and nothing blocks adding, editing, Preview or Finalize. A new row still open in the sheet has no note until the sheet closes. The note goes as soon as the line is complete; the line sheet's status line, Next and Add Another Line use the same test of a complete line (LINE-02). VoiceOver reads the note as part of the line. (Owner, December 14 and 16.)

**Acceptance**

- [ ] Adding Grout sealing with Labor, Hours and both fields empty shows Labor with Needs hours and a price in ochre, and no alert.
- [ ] That line shows its ochre outline, fill and note the moment the sheet closes, and is never tinted as a new line.
- [ ] Adding Cabinet install with a price of 80 and no hours shows Labor · $80.00 per hr and Needs hours; tapping Preview opens Preview and the note stays ochre.
- [ ] A line with a price and no description shows No description and Needs a description.
- [ ] A Flat line with a price of 0 shows no note.
- [ ] An unfinished line has the ochre outline and fill; completing it returns the row to the gray hairline and white.
- [ ] A line open in the line sheet shows the blue outline and tint, not the ochre ones.

#### VAL-05 · Text length and clean-up at save

**Priority:** Must

Every text field has a longest length, counted in characters as the user sees them, never bytes (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). There is no message: at the limit, more text does not go in. Text that arrives another way (a duplicate, Describe the Job, sync) is cut to the same length when it is saved, so no route is longer than another.

| Field | Limit |
| --- | --- |
| Customer name, job name, business name | 100 |
| Address (customer and business) | 250 |
| Line description | 500 |
| Notes | 4,000 |
| Payment instructions | 1,000 |
| Phone, email, website | 100 |
| ID labels | 16 |
| ID numbers | 40 |
| Tax label | 24 |

The numbers are a starting point, not measured against real documents, and are the owner's to change (Items waiting for the owner).

When a draft or the profile is saved, the text is also tidied. This happens at save, never while typing, so the cursor is not moved.

- **One-line fields stay on one line.** A line break or tab becomes a single space in the customer name, job name, business name, phone, email, website, tax label, ID labels and ID numbers.
- **No blank lines around a block of text.** Spaces and blank lines before and after are dropped from notes, line descriptions, addresses and payment instructions; those inside stay.
- **A business name of only spaces is saved empty,** so it does not identify the sender (SEND-10).

**Acceptance**

- [ ] A customer name pasted with a line break in it is saved on one line, with a space where the break was.
- [ ] Notes saved with blank lines before and after keep only the text between them; blank lines inside stay.
- [ ] A description longer than 500 characters holds 500 once saved, whichever way it arrived; an emoji counts as one character.
- [ ] A business name of only spaces is saved empty.
- [ ] Typing past 24 characters in the tax label adds nothing and shows no message.

---

