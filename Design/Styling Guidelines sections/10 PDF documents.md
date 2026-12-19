## 10. PDF documents

A finished document should look as considered on the customer's kitchen table as on the contractor's phone, and hold up on a black-and-white office printer.

- Page: US Letter by default (A4 where customary), white, black ink, margins of about half an inch.
- Look: plain business paperwork. Black text, solid black rules, no accent color, no tinted blocks other than the Stone total band, no spaced capital labels and no middle dots.
- Header: company name and contact details on the left; Estimate or Invoice, the number and the dates on the right. The logo gets a small, fixed area; with no logo, the company name carries the header.
- Customer and job: two labelled columns under the header, as on screen 35c. Billed to (Prepared for on estimates) holds the name, address, phone and email; Job holds the job name and Re: estimate number. A column with nothing in it prints no label. The older single line under the name (screens 24c and 28) is retired (owner, December 13).
- Work and prices: the description gets the widest column. Short scope text that wraps cleanly when longer.
- Totals: Subtotal and tax appear only when tax applies, aligned with the price column; with no tax, the band holds the only total, so no figure repeats. The tax row reads Sales tax (6.625%), and adds the taxed amount, on $1,400.00, when only part of the subtotal is taxed; with tax on and nothing taxable it still prints, with $0.00 (owner, December 13). A Stone (#ECEAE6) band with square corners holds Estimate total or Amount due and the figure; there is no rule above it. Everything reads clearly in grayscale.
- After the totals: payment instructions (invoices) and notes, when present.
- Status stamps: a void invoice shows a large rotated VOID in destructive red, and a paid invoice a large rotated PAID in paid green, both semi-transparent, on the page in the app and on every shared, printed or exported copy. No date on either. Never on thumbnails.
- Continuation: table headings repeat on later pages; individual line items stay together; the totals block stays intact if it moves to the next page.
- Hard rule: branding never pushes the customer, the work or the amount off page one of a short document.

### 10.1 Templates

| Template | Line table | Character |
| --- | --- | --- |
| Classic | Description, Qty, Rate, Amount columns; units shown with quantities; a flat item shows Flat rate under Rate | Traditional invoice layout, familiar to customers and bookkeepers |
| Compact | Description and Amount, with a detail line under each description (Materials, 4 ea × $62.50) | The same reading pattern as the editor page; fits more on one page |
| Statement | Same columns as Classic | Built for getting paid: a Stone summary block under the header puts the customer on the left and Amount due (Estimate total on estimates) in large type on the right, with by (due date) or Valid until (date) under it. The totals band still closes the line table. |

#### Type and spacing (all templates)

| Element | Specification |
| --- | --- |
| Typeface | Arimo (Regular, Bold), an open-licensed face (SIL Open Font License 1.1) close to Helvetica, bundled with the app and embedded (Requirements PDF-01). Serif type is allowed in templates (section 11) but none ships in 2.0. |
| Colors | Ink #111111; secondary #444444; row hairline #CFCFCF; total band and Statement block Stone #ECEAE6. No other color; the logo keeps its own. |
| Margins | 44 pt sides, 40 pt top, 36 pt bottom (about half an inch), on US Letter and A4 |
| Company name | 15 pt Bold, ink |
| Document title | 22 pt Bold, ink, sentence case |
| Header rule | 1 pt ink under the header, full width |
| Contact lines, document number and dates | 9.5 pt Regular, ink, 1.4 line height; number and dates as label and value pairs (Invoice no., Date, Due) |
| Labels (Billed to, Job, Description, Payment, Notes) | 9 pt Bold, ink, normal case, no tracking |
| Line text | 10.5 pt Regular, ink; rows separated by a 0.5 pt hairline (#CFCFCF) |
| Table heading rule | 1 pt ink |
| Totals | Subtotal and tax 9.5 pt; the band is Stone, square corners, no rule above, with the label and the figure 12 pt Bold |
| Statement total | 26 pt Bold |
| Page number | 8 pt, secondary, bottom right |

#### Header

- Logo at the left (36 pt high, PROF-04), then the company name and up to three lines: address; phone | email | website; ID numbers. Items on a line are separated by a vertical bar. Empty items drop out.
- Document block at the right: the title in sentence case (Invoice, Estimate, Quote), then number, date and the due or valid-until date. Due on receipt takes the due date's place.
- In Preview only, a number the draft has not been given yet is marked Provisional number in ochre under the dates, and a draft that cannot be numbered reads Draft.
- Compact puts everything on one row: company name and one wrapped contact line at the left, the title with the number and dates at the right, the 1 pt rule under it.
- Pages after the first: one thin 10 pt line, company name at the left and Invoice number | job | customer at the right, with a hairline. No logo.

#### After the totals and footer

- Payment, then Notes. The footer is Page X of Y only; no thank-you line or app branding.

#### Template details

- Statement's summary block: Stone fill (#ECEAE6), square corners, no rule; Billed to (Prepared for on estimates) and Job at the left, Amount due label, 26 pt total and by (date) or Due on receipt at the right.
- Compact's detail line: 8.5 pt secondary gray under the description, written with a comma (Materials, 4 ea × $62.50).
- The editor page follows the same look: Arimo, black text and rules, bold normal-case Description and Amount headings, and the total in a Stone band. The app's own controls on the page (Job Details, dates, Add Line Item) keep action blue.
- Classic has no fills other than the total band.
- PDFs are never marked Overdue. PAID and VOID are the only status stamps (PDF-06, PDF-11); there is no DRAFT stamp, because a draft never prints.

---

