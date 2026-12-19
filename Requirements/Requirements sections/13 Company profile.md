## 13. Company profile

#### PROF-01 · One profile

**Priority:** Must

There is exactly one company profile, stored with a fixed identity so iCloud sync never creates duplicates. If duplicates appear, they are merged on launch, keeping the most recently edited value of each field.

**Acceptance**

- [ ] Setting up two new devices before the first sync results in one profile after sync.

#### PROF-02 · Fields

**Priority:** Must

The profile has: business name, address (multi-line), phone, email, website, two ID Numbers, logo and payment instructions. All are optional. The name field is labeled Business Name, with the hint Or your own name in the empty field, because some people bill under their own name; the other fields' hint is Optional (owner, December 18). The screen stays Company and the Settings row Company Profile.

ID Numbers are a group of two rows (screen 36), each a short label and a number, for a license, tax or registration number. The labels default to Lic. and Tax ID and can be changed (for example RFC, VAT, GST or Reg. no.). The group's footer reads Printed under your contact details. Tap a label to change it. The website prints after the email without https:// or a trailing slash (brindlefalls.example). The company's phone, email and address behave like the customer's (owner, December 18): the phone is formatted as it is typed, extension included (EDIT-04); an email that does not look like an address shows Check this email in the ochre status color, semibold, above the contact group's footer, and blocks nothing; and the Address field offers Apple's address suggestions while it has the cursor, choosing one filling the whole address. Only Apple's: the addresses on the user's documents are their customers', so they are not offered here (EDIT-05). A phone already saved stays as typed until it is edited. Only ID rows with a number print, after the phone, email and website, separated by vertical bars, wrapping to the next line when they don't fit (for example (515) 555-0163 · Lic. 104-2231 · Tax ID 12-3456789).

**Contact fields** (owner, December 18, option C; https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j). Business Name, Address, Phone, Email and Website are the one Settings group with their labels above the values, like Job Details: each label in secondary text above a full-width, left-aligned field, rows at least 52 points tall, inside the grouped list with its thin dividers. Address runs one to four lines. While it is empty, Company's Address opens on the numbers keyboard, because an address starts with a street number; ABC is one tap away, and an address already filled in opens on letters (owner, December 18). Job Details' address does the same (EDIT-05; owner, December 19). Names, addresses and emails are long, and a label at the left leaves them little room. Other Settings rows, ID Numbers, Payment Instructions and the letterhead keep their own layout. Apple's address suggestions show as the bubbles the page uses (EDIT-05; owner, December 19; https://claude.ai/artifact/1KhrV9Hq4KsjyRkvB7nuGp), on their own under the field so they never read as more fields: up to three, each white with the hairline border, with no heading, no clock and no pale blue fill, because none is from the user's documents. VoiceOver announces Suggested addresses with the count. Email offers the same domain buttons as Customer Email (EDIT-16).

**Social Security note** (owner, December 17). A sole proprietor may type a Social Security number as their tax ID without thinking that every customer will see it. When either row's number has the shape of one, a line shows under the group, above its footer: This looks like a Social Security number. It prints on every document. The shape is exactly nine digits written 3-2-4 with hyphens or spaces (000-00-0000), or nine digits with no separators; an EIN's shape (00-0000000) is not one. The label and the region make no difference. The note is in the ochre status color, semibold, with no icon. It never blocks or asks, changes nothing about what prints, and goes when the number no longer matches. The group's header (ID Numbers) and footer are unchanged; rewording them was considered and declined. Tests, previews and pictures use 000-00-0000, never a number that could be real.

**Acceptance**

- [ ] Each filled field appears on the PDF as described in PDF-03.
- [ ] With Lic. 104-2231 and no Tax ID number, the PDF prints Lic. 104-2231 and no Tax ID label.
- [ ] Renaming Tax ID to RFC and entering a number prints RFC and the number after Lic. 104-2231.
- [ ] A website entered as https://brindlefalls.example/ prints as brindlefalls.example after the email.
- [ ] Entering 000-00-0000 or 000000000 in either ID row shows the Social Security note; 12-3456789 and 104-2231 do not.
- [ ] Renaming the label to EIN or RFC does not change whether the note shows.
- [ ] On Company, a phone typed as 515555016312 shows (515) 555-0163 ext. 12 and prints that way; an email without @ shows Check this email; typing 65 Mill in Address lists Apple's suggestions, and choosing one fills the address.
- [ ] With the note showing, the number still prints, and Preview and Finalize are not blocked.
- [ ] On Company, an empty Address opens on the numbers keyboard; one with text opens on the letter keyboard.
- [ ] On Company, each contact field shows its label above a full-width value, and a four-line address wraps left-aligned and is fully visible.
- [ ] Typing 65 Mill in Company's Address shows up to three separate white bubbles with no heading, each street with 65 Mill in bold and its town below; choosing one fills the address and the bubbles go.

#### PROF-03 · Payment Instructions

**Priority:** Must

Payment Instructions (for example Zelle to 555-0100, or checks payable to Brindle Falls Woodworks) are entered once and printed on every invoice, not on estimates.

**Acceptance**

- [ ] An invoice shows the instructions; an estimate does not.

#### PROF-04 · Logo cropper

**Priority:** Must

Adding a logo from Photos or Files opens a cropper. Accepted files are JPEG, PNG and HEIC images, and PDF (the first page is drawn as an image, turned the way a PDF viewer shows it when the page is saved rotated); SVG and other formats are not supported (ERR-04). The cropper opens with the whole image fitted inside the frame, so most logos need only Use. The user can drag and pinch to adjust, choose Square or Wide, and tap Fit to return to the fitted view. Pinching is never required: Fit and Square or Wide work by tapping, and with VoiceOver the image is an adjustable element (swipe up or down to zoom) with custom actions to move it. Any part of the frame the image does not cover is transparent, so it prints as white paper, and the logo is then saved as PNG. Only the cropped image is kept; to change the crop, the user chooses the image again. The app saves one standard-size image (PNG when the source has transparency, otherwise JPEG), so every template places the logo consistently. Square is for a symbol or stacked logo, Wide (3:1) for a horizontal logo or wordmark. On the PDF both print at the same height, about half an inch (36 pt): Square about 36 × 36 pt, Wide about 108 × 36 pt. The logo is optional; the company name and details print beside it whenever they are filled in, even if the logo already contains the name.

**Acceptance**

- [ ] A 4000 × 3000 photo is saved as a square or wide image no larger than 1000 pixels on its long side and under 300 KB.
- [ ] A transparent PNG logo keeps its transparency.
- [ ] A Square logo and a Wide logo print at the same height in the header, and the company name prints beside either.
- [ ] A wide logo opened in the Square frame appears fitted, with transparent space above and below; Use saves a PNG.
- [ ] With VoiceOver on, the user can fit, zoom and choose a shape without pinching.
- [ ] A one-page PDF logo opens in the cropper as an image.

#### PROF-05 · Change and remove logo

**Priority:** Must

Change Logo sits under the letterhead at the top of Company, beside its caption (PROF-07); with no logo it reads Add Logo and stands in the same place (owner, December 17). Change Logo opens a menu with Photos and Files under the heading Choose New Logo (either leads to the cropper) and Remove Logo. Remove Logo asks nothing and shows Logo removed · Undo; Undo puts back the same logo with its Square or Wide shape (owner, December 16). The message shows over the company profile sheet too, when it was opened from a document (SET-05), and its Undo can be tapped there. Changes affect drafts and new documents only. With no logo, the letterhead shows none and no placeholder image or initials, and documents show no logo area at all: the company name carries the header.

**Acceptance**

- [ ] Removing the logo removes it from draft previews and leaves finalized PDFs unchanged.
- [ ] With no logo, the profile shows Add Logo and no placeholder, and a new document's header starts with the company name.
- [ ] Remove Logo shows "Logo removed" with Undo; Undo brings back the same logo in the same shape.
- [ ] In the company profile sheet opened from José Ortega's draft, Remove Logo shows "Logo removed" over the sheet, and Undo there brings the logo back.

#### PROF-06 · First-run setup

**Priority:** Should

On first launch, setup has three steps: Estimates or quotes? (TERM-01, required), Your business, which asks for the business name (labeled Business Name, with the hint Or your own name, as on Company) and logo, with Skip and Back, and whose note reads You can add your address, ID Numbers and payment details later in Settings., then the iCloud choice from SYNC-05. Everything else is reached later from Settings. After Skip, documents show Add Your Business Name until a name, logo, address, phone or email is added (EDIT-06, SEND-10).

**Acceptance**

- [ ] Skipping the company step goes straight to the iCloud choice, then the document list.
- [ ] Setup shows Step 1 of 3, Step 2 of 3 and Step 3 of 3; with no iCloud account it shows Step 1 of 2 and Step 2 of 2 (SYNC-05).

#### PROF-07 · Preview from Company

**Priority:** Should

People filling in their details want to see where they go. The top of Company shows the document header as it prints (owner, December 17; option 1B).

- **The letterhead.** A strip of paper, white in light and dark mode, with the logo, company name, address, the phone, email and website line, and the ID numbers, down to the rule under the header. It is the same drawing as the PDF's header in the chosen template (PDF-03, PDF-07), so lines, order and wrapping always match; the title, number and dates beside it are left out. It is never shown larger than actual size.
- **It follows what is typed**, a moment after typing stops, when the fields are saved (SET-01); never on each keystroke.
- **Caption:** As it prints. Tap for the full page., with Change Logo or Add Logo beside it (PROF-05).
- **Empty.** With no name, logo or details it is empty paper, with no placeholder words (EDIT-06).
- **The full page.** Tapping the letterhead opens a full page titled Preview, with back to Company. It zooms (SEND-12) and has no actions: no More menu, Finalize, Share or Print.
- **Which document it shows** follows PDF-01's order: the most recently finalized invoice, otherwise the most recently finalized estimate, otherwise the sample job as an invoice. Drafts are never used. It is drawn fresh with the details on Company now, in the current template and paper size; the sample job carries the user's own header too. Finished documents and their stored PDFs never change.
- **One quiet line under the page** says what it is: Your latest invoice, drawn with the details on Company. Finished documents keep their original look.; the same with estimate or quote, by the word that document was finalized with; or A sample invoice, drawn with the details on Company.
- Opened as a sheet from a document (SET-05), Company has the same letterhead and the same full page.

**Acceptance**

- [ ] Typing a phone number on Company updates the letterhead after the save pause, with no tap.
- [ ] With Lic. 104-2231 and no Tax ID number, the letterhead shows Lic. 104-2231 and no Tax ID label.
- [ ] With INV-0042 as the latest finalized invoice, the full page shows it with the current company details; its stored PDF is unchanged.
- [ ] With only drafts, or on a fresh install, the full page shows the sample job with the user's own header.
- [ ] With no name, no logo and no details, the letterhead is empty paper with no placeholder words.
- [ ] The full page has no More menu, Finalize, Share or Print.
- [ ] From José Ortega's draft, the Company sheet shows the letterhead and opens the full page, and Remove Logo's Undo works over the sheet.

---

### 13.1 Estimate or Quote

The user chooses whether the documents they send before a job are called estimates or quotes. The word names those documents everywhere in the app and on their PDFs, and sets their number prefix. Invoices are not affected. Internally the document type stays estimate; only the word changes.

#### TERM-01 · Choosing in setup

**Priority:** Must

The first setup step, before Your business, is Estimates or quotes? (screen 01b): Step 1 of 3, with the line Use the word your customers expect. It names your documents and their numbers., two choice cards, Estimate (EST-0001 · Estimate total) and Quote (QUO-0001 · Quote total), and the footer Invoices stay invoices. You can change this later in Settings. Nothing is chosen at first and Continue is disabled until the user picks one (screen 01c). The step has no Skip. It shows on every new device, even one that will sync an earlier choice; the most recent choice wins across devices (TERM-02).

**Acceptance**

- [ ] A fresh install opens on Estimates or quotes? with neither card chosen, Continue disabled and no Skip.
- [ ] Choosing Quote and Continue goes to Your business, whose line reads This goes at the top of every quote and invoice.

#### TERM-02 · The setting

**Priority:** Must

Settings › Documents starts with Estimate or Quote, written with both capitals, showing Estimates or Quotes (screen 35). It opens a choice screen of the same name (screen 35h) with Estimates (EST-0020 · Estimate total) and Quotes (QUO-0020 · Quote total), using the real next number, and the footer Names new documents and drafts. Finished documents keep the word and number they were finalized with. The choice is synced with the company settings (SET-01); if two devices change it before syncing, the later change wins.

**Acceptance**

- [ ] The row reads Estimate or Quote, with both capitals, and shows the current choice.
- [ ] Changing it on iPhone changes it on iPad after sync.

#### TERM-03 · Switching

**Priority:** Must

Choosing the other word asks once (screen 35i): Call them quotes? New quotes and your 2 drafts will say Quote, numbered from QUO-0020. Your 18 finished estimates keep EST numbers and their PDFs., using the real counts and next number, with Call Them Quotes and Cancel. Switching back reads Call them estimates? with Call Them Estimates. When there are no estimates or drafts yet, the switch happens without asking. With one draft the first sentence reads New quotes and your draft will say Quote, numbered from QUO-0020.; with none, New quotes will say Quote, numbered from QUO-0020. With one finished estimate the second reads Your finished estimate keeps its EST number and its PDF.; with none it is left out. The second sentence describes finished estimates by the word and prefix they were issued with, whichever way the switch goes; when they don't all share one word and prefix it reads Your 6 finished documents keep their numbers and their PDFs. Version drafts are not counted as drafts, because they keep their original's word (TERM-05). Switching can be done any number of times.

**Acceptance**

- [ ] With 2 estimate drafts and 18 finished estimates, choosing Quotes shows the sheet with those counts; Cancel leaves Estimates chosen.
- [ ] With no estimates at all, choosing Quotes switches without a sheet.
- [ ] After switching to Quotes, choosing Estimates again says the 4 finished estimates keep EST numbers, not quotes.

#### TERM-04 · Prefix and numbers

**Priority:** Must

The default prefix follows the word: EST for estimates, QUO for quotes. A prefix the user changed in Settings › Numbering (NUM-04) is kept when switching. The default never moves onto the invoice prefix or one invoices have used before, because estimates and invoices cannot share one (NUM-04): if invoices use QUO, or used it before, switching to Quote keeps EST, and the switch confirmation shows that number; once the invoice prefix changes, the next switch follows the word again. Numbers form one sequence for the document type across switches (NUM-02, NUM-06): after EST-0019 the next is QUO-0020, and switching back continues from there (EST-0023 after QUO-0022). Duplicate detection (NUM-05) compares the type, prefix and number together.

**Acceptance**

- [ ] After EST-0019, switching to Quote and finalizing gives QUO-0020.
- [ ] With the prefix changed to COT, switching to Quote keeps COT.
- [ ] With the invoice prefix set to QUO, switching to Quote keeps estimates at EST and the confirmation says numbered from EST-0019.
- [ ] With QUO-0007 a finalized invoice and the invoice prefix since changed to INV, switching to Quote keeps estimates at EST.

#### TERM-05 · What a switch changes

**Priority:** Must

Finished documents keep, forever, the word, number and PDF they were finalized with: EST-0018 still shows Estimate total on its screen and its PDF after a switch to quotes, and the list can mix EST and QUO numbers (screen 05f). Drafts follow the current word: title, total label and, at finalize, the current prefix. A new version keeps its original's number and word (EST-0018 v2 is an Estimate), because versions always keep their number (LIFE-04). An invoice's Re: line shows the source's number as issued (Re: EST-0018).

**Acceptance**

- [ ] After switching to Quote, EST-0018 still reads Estimate total on screen and on its PDF.
- [ ] An estimate draft started before the switch shows Quote draft and finalizes as QUO-0020.
- [ ] Replace with New Version on EST-0018 after the switch gives EST-0018 v2, titled Estimate.

#### TERM-06 · Lists, search and export

**Priority:** Must

The list filter (LIST-07), the New sheet (screen 10b), Choose an estimate or quote (NEW-04) and the Export switch (EXP-01) use the current word, and each shows every document of the type, whichever word it was finalized with. Search matches either prefix as typed. In the CSV (EXP-02), the type column holds each document's own word (estimate or quote).

**Acceptance**

- [ ] After switching, the Quotes filter shows QUO-0020 and EST-0018 together.
- [ ] The CSV row for EST-0018 has type estimate and the row for QUO-0020 has type quote.

#### TERM-07 · Copy

**Priority:** Must

Every user-facing use of the word, including articles (an estimate, a quote), plurals, totals, button titles, sheet messages, empty states, VoiceOver labels and errors, comes from the current word, or from the document's own word for a finished document. The full list is in the Styling Guidelines voice table. Status words (Open, Accepted, Declined, Expired), Prepared for and Valid until do not change. The word has two forms: a title-style form for buttons, menu items, titles and row labels (New Quote, Delete Quote, Share Quote, Start Invoice from Quote, Choose a Quote, Next Quote) and a lowercase form for running text (There's no customer on this quote.), as Styling Guidelines section 3.3 sets out.

**Acceptance**

- [ ] With Quote chosen, the New sheet reads New Quote, the estimate menu reads Delete Quote and the finalized card reads Share Quote.
- [ ] With Quote chosen, no screen in a full walk-through shows the word estimate except on documents finalized as estimates.

#### TERM-08 · Words offered

**Priority:** Must

2.0 offers Estimate and Quote only. Other words (such as Bid or Proposal) could be added later on the same structure; free text is not offered.

**Acceptance**

- [ ] The choice screen lists exactly Estimates and Quotes.

#### TERM-09 · Spanish

**Priority:** Could

For the Spanish release (L10N-04), the choice maps to Presupuesto (estimate) or Cotización (quote); prefixes are decided then (27.2). Nothing is built for this in 2.0.

**Acceptance**

- [ ] Not tested in 2.0.

#### TERM-10 · The Labor or Time setting

**Priority:** Must

The first line category is called Labor. A business that does not think of its work as labor can call it Time instead. Settings › Documents has a Labor or Time row directly under Estimate or Quote, showing Labor or Time (screen 35). It opens a choice screen of the same name (screen 35j) with Labor (Labor · 6 hr × $85.00) and Time (Time · 6 hr × $85.00), a checkmark on the current one, and the footer The name for hours and days of work on your lines. Changes drafts and new documents. Finished documents keep the word they were finalized with. The choice is synced with the company settings (SET-01); if two devices change it before syncing, the later change wins.

**Acceptance**

- [ ] The row reads Labor or Time and shows the current choice.
- [ ] Changing it on iPhone changes it on iPad after sync.

#### TERM-11 · Labor by default, never prompted

**Priority:** Must

The word is Labor on every new install, in every region; nothing sets it from the kind of business, the device or what the user types. The setting appears only as the Settings row in TERM-10. It is not a setup step, and no tip, banner, hint, empty state, message or Describe the job screen mentions it or suggests changing it.

**Acceptance**

- [ ] A fresh install shows Labor, Materials, Other, and first-run setup has no step about it.
- [ ] No screen other than Settings › Documents and the choice screen shows the words Labor or Time together.

#### TERM-12 · Switching

**Priority:** Must

Choosing the other word takes effect at once, with no confirmation, and can be done any number of times. Nothing is renumbered, recalculated or lost.

**Acceptance**

- [ ] Tapping Time moves the checkmark and returns no sheet; an open draft then shows Time · 6 hr × $85.00.

#### TERM-13 · What the word changes

**Priority:** Must

The word names the first category everywhere in the app: the category control on both line sheets (LINE-02), the detail line in the editor and Preview (EDIT-07), Check the Lines (VOICE-07), the Taxable by Default list (TAX), validation messages and VoiceOver labels, including lowercase forms (a labor line, a time line). The word is a single capitalized word in labels (Labor, Time) and lowercase in running text. Nothing else changes: the charge-by choices (Hours, Days, Flat), tax defaults, amounts and totals are the same. Documents store one category for this kind of line, not the word, so a line made under one word is the same category under the other on every device. Examples in this document use Labor.

**Acceptance**

- [ ] With Time chosen, the line sheet control reads Time, Materials, Other and a 3.5-hour line at $80 shows Time · 3.5 hr × $80.00.
- [ ] Switching the word changes no amount, tax or total on any document.

#### TERM-14 · Finished documents

**Priority:** Must

Drafts show the current word. A finished document's PDF is never redrawn (LIFE), so where a template prints the category (the detail line in Compact, PDF-04) it keeps the word in force when it was finalized. A new version or a duplicate of that document is a draft and uses the current word.

**Acceptance**

- [ ] A Compact invoice finalized under Labor still reads Labor, 6 hr × $85.00 under the line on its PDF after a switch to Time.
- [ ] Replace with New Version on that invoice, after the switch, shows Time · 6 hr × $85.00 in the editor.

#### TERM-15 · Labor or Time in Describe the job and in Spanish

**Priority:** Must

The reader understands labor, time, helper and crew words the same way whichever word is chosen (VOICE-41); only the category name shown follows the setting. Descriptions are never rewritten: Labor said aloud stays Labor in a line's description when the setting is Time. For the Spanish release (L10N-04) the pair is translated as a pair, with Labor's equivalent as the default; nothing is built for that in 2.0.

**Acceptance**

- [ ] With Time chosen, six hours of labor at 85 gives a line described Labor with the detail Time · 6 hr × $85.00.

---

