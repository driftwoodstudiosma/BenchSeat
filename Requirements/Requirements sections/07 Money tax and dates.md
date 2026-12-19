## 7. Money, tax and dates

#### MONEY-01 · Exact arithmetic

**Priority:** Must

All money uses decimal arithmetic, never binary floating point.

**Acceptance**

- [ ] Unit tests confirm that 0.1 + 0.2 style sums produce exact cents.

#### MONEY-02 · Line rounding

**Priority:** Must

Each line amount is quantity times price (or the flat amount), rounded half up to the currency's minor unit. The subtotal is the sum of rounded line amounts.

**Acceptance**

- [ ] Two lines of 1 × 1.005 show $1.01 each and a subtotal of $2.02.

#### MONEY-03 · Currency

**Priority:** Must

On first launch the currency is set to the device region's currency (USD in the United States); there is no Automatic option, and later region changes do not change it. It can be changed in Settings › Currency: a searchable A to Z list of the currencies in use today (Apple's list of current currencies, about 150; withdrawn ones such as the Deutsche Mark are left out), with the current one pinned in a Selected group at the top. Each document takes the current currency when it is created and keeps it: changing the setting affects new documents only, never existing drafts or finished documents, and amounts are never converted. An invoice made from an estimate, any new version and a duplicate keep the original's currency (NEW-07): amounts are never converted, so a copy in another currency would change what its prices mean. When a document's currency is not the one chosen in Settings › Currency, its PDF shows the ISO code with the total (for example $820.00 USD), so a shared symbol such as $ is never ambiguous; otherwise the symbol alone is used. The setting, not the device region, decides this, because it is the business's own choice (it only starts from the region). A finished document keeps the PDF drawn when it was finalized, so a later change of setting never changes what was sent (owner, December 17).

A draft whose currency is not the Currency setting says so on the editor page, in one quiet line under the total that is never printed: This draft is in MXN. There is no conversion and no way to change a draft's currency (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj).

**Acceptance**

- [ ] A document created with USD still shows USD after the setting changes to MXN.
- [ ] A USD draft of $820.00 stays $820.00 USD after the setting changes to MXN; a new estimate made afterwards is in MXN.
- [ ] An invoice started from a EUR estimate is in EUR whatever the setting; a new version of a USD invoice stays USD, and so does a duplicate of it.
- [ ] With currency CLP, typing a decimal separator in a price is not accepted.
- [ ] After the setting changes from USD to MXN, a USD draft's editor page shows "This draft is in USD." under the total; a draft made afterwards shows no such line.
- [ ] With the currency set to USD, a finalized MXN invoice's PDF total shows MXN; a USD invoice's shows $ alone, on any device region.

#### TAX-01 · Tax is off by default

**Priority:** Must

Tax is off on a fresh install. With tax off, no tax field, switch or line appears anywhere in the app or on PDFs.

Turning tax off removes the tax line from every draft at once, with no confirmation, except new version drafts, which keep their original's tax (LIFE-04). Finished documents keep the tax they were finalized with (TAX-05). Each line keeps its Taxable setting, hidden, so turning tax back on restores tax on drafts as it was. The switch's footer reads Off by default. Turning it off removes tax from drafts. Finished documents keep theirs. (screen 38).

**Acceptance**

- [ ] A fresh install shows no Taxable switch in the line sheet and no Tax line on the page.
- [ ] A draft with a taxable $500.00 line at 6.625% loses its $33.13 tax line when tax is turned off, with no alert, while INV-0040 keeps its tax; turning tax back on restores $33.13 on the draft.

#### TAX-02 · Turning tax on

**Priority:** Must

In Settings, the user turns tax on and enters one rate (up to 3 decimal places and under 100, for example 6.625%) and a label (default Sales tax; editable, for example IVA; up to 24 characters, VAL-05; left empty, it goes back to Sales tax). The rate and the label are saved when their field is left, and when the screen is left while one of them still has the cursor.

Tax applies only when it is on and the rate is above 0 (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). With the switch on and no rate, or a rate of 0, documents get no tax: no tax line, no Subtotal and no Sales tax (0%) row, exactly as with tax off, and no rate or label is captured at finalize. The switch stays on, and the footer under the rate reads Tax is added to documents once a rate is entered. A real rate with no taxable line still shows Subtotal and a tax row of zero, as before.

**Acceptance**

- [ ] Turning tax on with 6.625% shows the Taxable switch on lines.
- [ ] With tax switched on and no rate, the footer reads "Tax is added to documents once a rate is entered.", and a draft with a $500.00 materials line shows Invoice total $500.00 with no Subtotal and no tax line.
- [ ] A label typed as State and county sales tax combined stops at 24 characters.
- [ ] Typing 7.25 as the rate and going back with the cursor still in the field keeps 7.25.

#### TAX-03 · Taxable lines

**Priority:** Must

With tax on, each line has a Taxable switch. Settings sets which categories default to taxable for new lines (default: Materials only). The user can change any line.

There is no per-document or per-customer exemption in 2.0. For a tax-exempt customer, the user turns off Taxable on that document's lines.

**Acceptance**

- [ ] With the default, a new material line is taxable and a new labor line is not.

#### TAX-04 · Tax calculation

**Priority:** Must

Tax equals the rate times the sum of taxable line amounts, rounded half up once to the minor unit. Total equals subtotal plus tax.

**Acceptance**

- [ ] Taxable lines totaling $500.00 at 6.625% give tax of $33.13 and the total increases by $33.13.

#### TAX-05 · Tax is captured per document

**Priority:** Must

Each document stores the rate and label in effect when tax was last applied. Changing the rate in Settings updates drafts and never changes finalized documents. New version drafts keep their original's rate (LIFE-04). An invoice draft that took its estimate's tax (NEW-05) holds that rate and label in the same way, until the user goes back to the setting.

**Acceptance**

- [ ] Changing the rate from 6.625% to 7% updates an open draft and leaves INV-0040 at 6.625%.

#### TAX-06 · No tax advice

**Priority:** Must

Tax settings state that the user decides the rate and which lines are taxable, and that rules vary by place and job type. The app does not suggest rates or rules.

**Acceptance**

- [ ] The tax settings screen includes this explanation.

#### TAX-07 · Example in Sales Tax settings

**Priority:** Should

Under the Taxable by Default switches, the Sales Tax screen shows a worked example, so the arithmetic can be followed and the category switches are seen working (owner, December 18, option B; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv). Before, it showed only the subtotal, tax and total, which could read as a wrong calculation (6.625% of $780.00 is $51.68) or as someone's real numbers.

- **Header:** Example with your settings, a section header like the others.
- **Lines:** the first category's word from the Labor or Time setting (TERM-10), then Materials, each followed by · taxed or · not taxed, live from the Taxable by Default switches. Taxed is in the Paid green, semibold; not taxed is in secondary text; never red. The amounts are $280.00 and $500.00 in the user's currency (MONEY-03). Other is not shown.
- **Then a divider and the totals:** Subtotal; the tax row with the label and rate, Sales tax (6.625%), adding on $500.00 only when part of the subtotal is taxed, in the document's own form with the rate in parentheses (PDF-03; owner, December 18); and Total, bold.
- **Footer:** A made-up job, so you can see how your switches work.
- **When tax is off,** the example is hidden, like the rate rows.
- **VoiceOver** reads it as one element: Example, labor not taxed, $280.00; materials taxed, $500.00; total $813.13.

**Acceptance**

- [ ] With 6.625%, Labor off and Materials on, the example shows Labor · not taxed $280.00, Materials · taxed $500.00, Subtotal $780.00, Sales tax (6.625%) on $500.00 $33.13, Total $813.13.
- [ ] Turning Labor on changes it to Labor · taxed and the tax row to $51.68 with no "on $…".
- [ ] With Time chosen, the first line reads Time.
- [ ] With tax off, there is no example.

#### DATE-01 · Issue date

**Priority:** Must

A document's date records when it was issued. While a document is a draft, the editor and preview show today's date, the date it would get if finalized now, so the editor always matches the preview; finalizing fixes it as the issue date. It appears in the header as plain text and cannot be edited. When the draft was started or last edited shows on its list row (LIST-04). The date the user can change is the valid-until date on an estimate (DATE-04) or the due date on an invoice (DATE-02).

**Acceptance**

- [ ] A draft started Monday and opened again Wednesday shows Wednesday's date in the editor header and the preview.
- [ ] A draft started Monday and finalized Wednesday shows Wednesday's date on the PDF.
- [ ] The document date in the editor header is not a control; tapping it does nothing.

#### DATE-02 · Invoice due date

**Priority:** Must

Invoices have a due date. Settings sets the default terms: Due on receipt, 7, 15 or 30 days, or a custom number of days (default 15 days). The due date is the issue date plus the terms, shown on the page in action blue and changeable on a draft or version draft of that invoice (finished invoices never change; LIFE-02, LIFE-04) with the same compact calendar as the valid-until date (DATE-04), including resetting it to the default. While a draft's due date still follows the terms (the user has not picked a date or Due on receipt), it is worked out from today's date on the draft (DATE-01) and fixed from the finalize date at finalize, so the editor, preview and PDF always agree; a date the user picked is kept as picked.

**Acceptance**

- [ ] With 15 days, an invoice dated March 1 shows Due March 16.
- [ ] Choosing Due on receipt prints Due on receipt.
- [ ] Tapping the due date on the page opens a compact calendar whose footer reads 15 days (your default) in secondary text, with a Due on receipt choice; picking a date changes only this invoice.
- [ ] After the user picks a different date, the footer label reads Reset to 15 days in action blue; tapping it sets the due date back to the issue date plus the default terms.
- [ ] With 15 days, an invoice draft started March 1 and left untouched shows Due March 16 on March 1 and Due March 20 when opened on March 5; finalized March 5, it is issued with Due March 20.
- [ ] If the user picked Due March 31 on that draft, finalizing March 5 keeps Due March 31.

#### DATE-03 · Overdue

**Priority:** Must

An unpaid finalized invoice becomes Overdue the day after its due date. Due on receipt invoices become overdue after the issue date. Statuses and draft dates that depend on today's date are worked out again when the day changes, when the device's time zone changes and when the app returns to the front, with no restart. An open Preview is drawn again as well, so the page shows the new day's date (DATE-01). Only what today is changes: a document's own dates never move (DATE-05).

**Acceptance**

- [ ] An invoice due March 16 is Unpaid on March 16 and Overdue on March 17.
- [ ] With the list left open across midnight on March 16, the invoice shows Overdue on March 17 without leaving the screen.
- [ ] With Preview left open across midnight, the page shows the new day's date.

#### DATE-04 · Estimate valid-until date

**Priority:** Must

Estimates have a valid-until date. Settings sets the default: 15, 30 or 60 days, a custom number of days, or none (default 30). The default is only the starting value: on a draft, the date is shown in action blue on the page and can be changed for that estimate, including No end date, and reset to the default. While a draft's valid-until date still follows the default (the user has not picked a date or No end date), it is worked out from today's date on the draft (DATE-01) and fixed from the finalize date at finalize, so the editor, preview and PDF agree and the customer gets the full period; a date the user picked is kept as picked. An open estimate past its date shows Expired; it can still be accepted or converted.

**Acceptance**

- [ ] An estimate dated March 1 with 30 days shows Valid until March 31 and is Expired on April 1.
- [ ] Tapping the valid-until date on the page opens a compact calendar whose footer reads 30 days (your default) in secondary text, with a No end date choice; picking a date changes only this estimate.
- [ ] After the user picks a different date or No end date, the footer label reads Reset to 30 days in action blue; tapping it sets the valid-until date back to the document date plus the default.
- [ ] With 30 days, an estimate draft started December 8 and left untouched shows Valid until January 7 on December 8 and Valid until January 14 when opened on December 15; finalized December 15, it is issued Valid until January 14.
- [ ] If the user picked January 7 on that draft, finalizing December 15 keeps January 7.
- [ ] After Reset, the date follows the default again and moves at finalize.
- [ ] Changing the default in Settings does not change the dates of existing estimates.

#### DATE-05 · Document dates are calendar days

**Priority:** Must

A document's own dates are days on the calendar, not moments in time: the issue date, the due date, the valid-until date, and the days it was marked paid, accepted or declined (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). Each is stored as a day, one year-month-day number, and never moves when the device's time zone changes or when the document is opened on a device in another zone, so the app always shows the day the PDF shows. Stored as moments, they moved: three hours west, the app showed a due date a day earlier than the PDF and turned the invoice Overdue a day early. When a document was created, modified, last active, finalized, voided or deleted stays a moment. Today is the device's current day, so statuses are still worked out again when the time zone changes (DATE-03). A day chosen in a calendar (the due date, the valid-until date, Paid On…) is the day the calendar shows. Sync and export by date range use the stored day.

**Acceptance**

- [ ] An invoice finalized with the device in New York and due January 2 still shows Due January 2 with the device in Los Angeles and in London, and turns Overdue on January 3 local time in each.
- [ ] Its PDF never changes.
- [ ] A status is dated by the day on the device where it was changed.
- [ ] Owed to you sorts by the stored due day, then the issue day.
- [ ] A document made by an earlier test build keeps its dates after the update.

#### DATE-06 · Dates are written in the Gregorian calendar

**Priority:** Must

Every date the app writes, on documents and in the app's own text, uses the Gregorian calendar, with the user's locale deciding the month names and the order of day, month and year (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). A device set to another calendar, such as the Buddhist or Japanese one, still reads Dec 8, 2026, never 2569. One place decides this (`DayWords` in OutLoudDomain), and the app's calendars for choosing a day use the same calendar. This is the rule for 2.0, which launches in the United States (PLAT-06).

**Acceptance**

- [ ] With the device's calendar set to Buddhist, an invoice issued December 8, 2026 prints Dec 8, 2026 and shows the same date in the app.
- [ ] With region Mexico, dates still use day-month order (L10N-02).

---

