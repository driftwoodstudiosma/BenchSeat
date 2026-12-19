## 11. PDF documents

#### PDF-01 · Templates

**Priority:** Must

The user chooses the template in Settings › Template (it is not on the company profile screen). One template applies to every new estimate and invoice; there is no per-document template choice. The Template screen lists each template with a page thumbnail, its name and a one-line description, with a checkmark on the current one. Tapping anywhere on a row opens a full-size preview, which zooms by pinch or double-tap (SEND-12); the template changes only when the user taps Use (template name), which returns to the list with the new checkmark. Previews use the paper size set in Settings (PDF-02). Thumbnails and previews are drawn from the first of these that exists: the most recently finalized invoice, otherwise the most recently finalized estimate, otherwise the sample job. Drafts are never used. The Template screens do not say which document the previews use. The full page opened from Company uses the same order and does say, in one line under the page (PROF-07). Templates differ in layout and share the same content, typeface and colors. Three templates ship: Classic uses Description, Qty, Rate and Amount columns; Compact uses Description and Amount with a detail line and a one-row header; Statement is Classic's line table with a summary block at the top that shows Amount due (Estimate total on estimates) and the due or valid-until date beside the customer, as described in the Styling Guidelines section 10.1. Every template uses Arimo (Regular and Bold), an open-licensed face close to Helvetica that is bundled with the app and embedded in the PDF (PDF-07), black text and rules, bold labels in normal case, and one warm gray (Stone, #ECEAE6) for the total band (PDF-09); there is no accent color and no user-chosen color in 2.0. Statement's summary block has the same Stone fill with no rule; Compact's detail line is secondary gray text. Sizes and margins follow the Styling Guidelines section 10.1. The chosen template is captured at finalize.

**Acceptance**

- [ ] Switching template changes draft previews and leaves finalized PDFs unchanged.
- [ ] With INV-0042 as the latest finalized invoice, the Template screen's thumbnails show INV-0042 in each template, even if a newer draft exists; tapping Statement's opens it full size, and Use Statement makes it the checked template.
- [ ] With only finalized estimates and drafts, the previews show the latest finalized estimate.
- [ ] On a fresh install, or with only drafts, the previews show the sample job.
- [ ] The Preview screen's template label is not a control.
- [ ] Tapping a row's name opens its preview and does not change the template.
- [ ] With paper size A4, the previews are A4 pages.
- [ ] A Statement invoice shows Amount due $820.00 and the due date in the top block, and the same total in the band above the payment instructions.
- [ ] Every template's PDF embeds Arimo, uses no color other than black, gray and the Stone band, and has no rule above the totals.

#### PDF-02 · Paper Size

**Priority:** Must

The paper size is US Letter or A4; there is no Automatic option. On first launch it is set from the device region: US Letter for the United States, Canada, Mexico, Colombia, Costa Rica, Guatemala, El Salvador, Honduras, Nicaragua, Panama, Dominican Republic and the Philippines; A4 everywhere else. Later region changes do not change it. It can be changed in Settings › Paper Size, which shows both pages drawn to scale side by side (the selected one outlined in action blue) above a two-row list, US Letter and A4, with no subtitles and the footer Finished documents keep their size. Changes apply to drafts and new documents; each document captures its size at finalize.

The page shown on screen uses the same proportions as the chosen paper (SEND-12). Printing uses the document's own paper size; when the printer has the other size, iOS scales the page to fit (SEND-07).

**Acceptance**

- [ ] A fresh install with region Mexico or Colombia starts on US Letter; with region Spain or Argentina, A4.
- [ ] Changing the device region after first launch does not change the paper size.

#### PDF-03 · Content

**Priority:** Must

The PDF contains, when filled in: logo; company name, address, phone, email, website and ID Numbers (PROF-02); document type, number, version label and date; due date or valid-until date; Prepared for or Billed to with customer name, job name, address, phone and email; Re: estimate number; the lines; subtotal and tax with label and rate, only when tax applies (EDIT-11), and the total (Estimate total or Quote total, following the word the document was finalized with, TERM-05; Amount due on invoices, PDF-09); payment instructions (invoices only); notes; and page numbers.

The customer block has two columns: Billed to (Prepared for on estimates) with the name, address, phone and email, and Job with the job name and Re: estimate number (screen 35c). The tax row reads the label and rate, Sales tax (6.625%), and adds the taxed amount, Sales tax (6.625%) on $1,400.00, when only part of the subtotal is taxed (screen 24c). With tax on and no taxable line, Subtotal and the tax row still print, with the tax as zero: Sales tax (6.625%) on $0.00 (owner, December 13). In Preview, a draft that cannot be numbered yet shows Draft in the number's place.

The company block prints on up to three lines, always in this order: the address; phone · email · website; the ID numbers (PROF-02). Empty items drop out and the lines close up. The document block reads the title, number, date and due or valid-until date; the title is Invoice (or Estimate, Quote) in sentence case. On invoices, Payment comes before Notes. The only footer is Page X of Y; nothing else is printed there (no app branding). When the due date is Due on receipt (DATE-02), the words take the due date's place: in the header in place of Due (date), and on Statement under the amount in place of by (date).

**Acceptance**

- [ ] An invoice with every field filled shows each item exactly once.
- [ ] A document with only a customer name and one line shows no empty labels.
- [ ] With phone, email, website and a license number filled, the header shows the address, then phone · email · website, then Lic. 104-2231 on its own line.
- [ ] An invoice with both payment instructions and notes prints Payment first.
- [ ] A Due on receipt invoice shows Due on receipt in the header, and in Classic or Compact nowhere else; in Statement it also appears under the amount.
- [ ] No PDF shows text in the footer other than Page X of Y.

#### PDF-04 · Line table

**Priority:** Must

Lines appear in editor order. The description gets the widest column. In column templates, Qty shows the quantity with its unit, Rate the price with the decimals it was typed with, up to three (EDIT-07), and a flat item shows Flat rate under Rate; in detail-line templates the detail line from EDIT-07 appears under each description, with the category word in force at finalize (TERM-14). Long descriptions wrap without overlapping the price columns.

An unfinished line (VAL-04) prints what it has and counts as 0, the same on the editor page, Preview, the PDF and thumbnails. With no price, the amount and rate are blank (Compact: Labor, 2 hr). With no quantity or 0, the amount and quantity are blank (Compact: Labor, $85.00 per hr). With neither, only the category word shows in the detail. With no description, the category word prints in its place. A typed price of 0 prints $0.00.

**Acceptance**

- [ ] A 300-character description with a $12,345.67 amount wraps cleanly with the amount beside its first line.
- [ ] A line with 2 hours and no price prints 2 hr and no amount; the total does not count it.
- [ ] A line with no description prints its category word as the description.

#### PDF-05 · Multiple pages

**Priority:** Must

Long documents continue onto more pages. Pages after the first start with one thin line: the company name on the left, and the document type and number, job and customer on the right, separated by vertical bars (Invoice INV-0045 | Kitchen remodel | Dana Whitfield). The logo and the full header appear on page one only. Column headings repeat while the line table continues. Short lines are not split across pages. Every page shows Page X of Y.

**Acceptance**

- [ ] A 60-line document produces a multi-page PDF with headings and Page X of Y on every page.

#### PDF-06 · Void mark

**Priority:** Must

A void invoice's PDF is displayed, shared, printed and exported with a large VOID mark over every page, added on top of the stored bytes.

**Acceptance**

- [ ] Sharing a void invoice produces a PDF with VOID on each page.

#### PDF-11 · Paid mark

**Priority:** Must

A paid invoice's PDF is displayed, shared, printed and exported with a large PAID stamp over every page, in green and styled like the VOID mark (PDF-06), added on top of the stored bytes (screen 31). It shows no date. The stored original never changes. Marking the invoice unpaid, or Undo after Mark Paid, removes the stamp from the next display or share. The file name is unchanged (SEND-05). Only the current version is stamped; replaced versions shared or printed from Previous Versions use the exact stored PDF (LIFE-09). Payment Instructions and every other part of the page are left as they are. Thumbnails are not stamped, for paid or void invoices; the row's status line shows the status. On a Statement invoice the summary block keeps reading Amount due under the stamp, because the stored page never changes. Overdue invoices are never marked: the page stays as it was sent, and any reminder is the user's own message.

**Acceptance**

- [ ] After Mark Paid, sharing INV-0041 produces a PDF with PAID on each page and the same file name.
- [ ] Mark Unpaid, then share: the PDF has no PAID stamp.
- [ ] Export of a period containing a paid invoice includes its PDF with PAID.
- [ ] Sharing a replaced version of a paid invoice from Previous Versions sends the stored PDF without a stamp.
- [ ] The paid invoice's thumbnail in the list shows no stamp.
- [ ] Sharing an overdue invoice sends the stored PDF with no mark.

#### PDF-07 · Appearance independent of the device

**Priority:** Must

PDFs are always black and dark text on white, regardless of dark mode, and use embedded fonts.

**Acceptance**

- [ ] A PDF generated in dark mode is identical to one generated in light mode.

#### PDF-09 · The total band

**Priority:** Should

Documents show a warm gray band (Stone, #ECEAE6, square corners, no rule above it) holding Estimate total (or Quote total) or Amount due with the figure. The band appears in the PDF, the preview, thumbnails of finished documents and the editor page, and nowhere else in the app. Draft thumbnails show a paler band. Totals must read clearly when printed in grayscale.

**Acceptance**

- [ ] A finalized PDF and the editor page both show the total in the Stone band, with no colored rule above it.
- [ ] A grayscale print keeps the total band legible.

#### PDF-10 · Page one shows the job

**Priority:** Must

On a document of up to about ten lines, page one always shows the company header, the customer and job block, the lines and the total. The logo area is small and fixed and never pushes these off page one.

**Acceptance**

- [ ] A five-line estimate with the largest allowed logo fits entirely on page one.

#### PDF-08 · Language

**Priority:** Must

PDF labels use the app's language at finalize (English in 2.0; Spanish once released).

**Acceptance**

- [ ] Labels come from the String Catalog, not from code.

---

