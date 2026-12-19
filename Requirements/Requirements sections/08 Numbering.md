## 8. Numbering

#### NUM-01 · Format

**Priority:** Must

Estimates are numbered EST-0001, EST-0002 and so on; invoices INV-0001 and so on, with separate counters. Numbers are zero-padded to four digits and continue to five or more digits after 9999.

**Acceptance**

- [ ] The first finalized estimate is EST-0001; the first finalized invoice is INV-0001.
- [ ] The number after INV-9999 is INV-10000.

#### NUM-02 · Assigned at finalize

**Priority:** Must

Drafts have no number. The number is assigned at the moment of finalizing: the first number at or above the Next Number setting that this type has not already used with its current prefix (NUM-06). Numbers already used are skipped without a question. Next Number then becomes the number taken plus one. New versions keep their document's number and never consume a new one; switching between Estimate and Quote continues the same sequence (TERM-04); the sample estimate never uses or advances numbering (SAMPLE-01).

**Acceptance**

- [ ] Finalizing two invoices in a row on one device gives consecutive numbers.
- [ ] Deleting a draft never consumes a number.
- [ ] With INV-0100 to INV-0120 used and Next Number 0099, two finalizes give INV-0099 and INV-0121.
- [ ] A finalize that fails takes no number.

#### NUM-03 · Starting numbers

**Priority:** Must

Settings › Numbering (screen 39) shows one row for estimates, in the user's word (Estimates or Quotes), and one for invoices, each with the full next number. Tapping a row opens the numbering sheet for that type (NUM-07). Next Number accepts digits only, 1 to 7 digits, at least 1; digits in another script are converted and leading zeros are ignored (0011 is 11). A saved value that already has more than 7 digits can still be edited, up to its own length. It can be set higher or lower than numbers already used, at any time. The one value not accepted is a number already used with that prefix (NUM-06): the typed value stays in the field, and the message under it reads INV-0012 is already used. The next free number is 0044., with a Use 0044 button that puts that number in the field. The app never replaces a typed value with another. A number below the highest one used shows the note Lower than INV-0120, which keeps its number.; a higher number shows Skips 387 numbers. (Skips 1 number. for one). Neither blocks Save. An empty field or zero reads The next number is 1 or higher.; an eighth digit does not go in and reads A number can have up to 7 digits. No alert appears for any of these.

**Acceptance**

- [ ] Setting the next invoice number to 215 makes the next finalized invoice INV-0215.
- [ ] With INV-0042 used and 0043 free, 42 is not accepted: it stays in the field, the message names INV-0042, Save is disabled and Use 0043 is offered; no alert appears.
- [ ] With INV-0500 used and 0043 free, setting 43 is saved with the note Lower than INV-0500, which keeps its number., and the next invoice is INV-0043.
- [ ] A higher number shows Skips with the count, and is saved.
- [ ] Letters cannot be typed in Next Number, and an eighth digit is not accepted.
- [ ] Pasting INV-0043 or 1,234 keeps the digits: 0043, 1234.

#### NUM-04 · Prefixes

**Priority:** Should

The EST and INV prefixes can be changed in Settings (for example COT and FAC for Spanish users). A prefix is 1 to 6 letters or digits, A to Z and 0 to 9, saved in capitals. It is filtered and limited as typed: lowercase becomes capitals, and any other character or a seventh character does not go in. Not accepted: an empty prefix; a prefix of only digits longer than 4 (2026 is accepted); DRAFT, VOID or PAID; the other type's current prefix; and a prefix the other type has finalized a document with. A prefix is saved with Save in the numbering sheet (NUM-07); one that is not accepted is explained under the field, in the rust error color with no alert, and stays in it. A prefix change affects documents finalized afterward and does not change Next Number, so INV-0215 is followed by FAC-0216. A prefix this type has not used can start at 0001: set Next Number to 1. Going back to a prefix this type used before is accepted, and its used numbers are skipped. The default estimate prefix follows Estimate or Quote (EST or QUO); a prefix the user changed is kept (TERM-04), and typing the current word's default prefix makes the prefix follow the word again. Labels in this screen and the sheet use the current word (Quotes, Quote Numbering).

| Prefix | Message |
| --- | --- |
| Empty | A prefix needs at least one letter or number. |
| Only digits, longer than 4 | A prefix of only numbers can have up to 4 digits. |
| DRAFT, VOID or PAID | A prefix can't be DRAFT, VOID or PAID. |
| The other type's current prefix | Invoices need a different prefix from estimates. · Estimates need a different prefix from invoices. |
| One the other type has used before | Estimates already used QUO, so invoices can't. · Invoices already used INV, so estimates can't. |

**Acceptance**

- [ ] Changing the invoice prefix to FAC makes the next invoice FAC-0216 and leaves INV-0215 unchanged.
- [ ] Typing fac shows and saves FAC; a seventh character, a space or a hyphen does not go in; an empty prefix is not accepted; the invoice prefix EST is not accepted, with an explanation, and stays in the field.
- [ ] With QUO-0019 an estimate, the invoice prefix QUO is not accepted.
- [ ] 2026 is accepted; 66666, DRAFT, VOID and PAID are not.
- [ ] With the invoice prefix changed to FAC and Next Number set to 1, the next invoice is FAC-0001 although INV-0001 exists.
- [ ] An estimate prefix changed to COT and typed back to EST follows Estimate or Quote again.

#### NUM-05 · Duplicate numbers from offline devices

**Priority:** Must

If two devices finalize documents offline and later sync with the same number, the app never renumbers either one, since one may already have been sent. A duplicate is two documents of the same type with the same prefix and number. Both rows show Duplicate number in rust after the status word (Unpaid · Duplicate number). The document with the later finalize time offers Reissue with a new number, in its row menu and on its screen. It asks first, in an action sheet (screen 39c): Reissue INV-0043 for Lena Park? Another device also used INV-0043. A copy opens as a draft and gets the next number when you finalize it. This INV-0043 is voided. If you already sent it, let Lena Park know the new number. with Reissue with a new number and Cancel. Confirming voids the duplicate invoice, records Reissued as and the new number once it is finalized, and opens the copy (NEW-07 rules: today's date, default end date, same currency and lines). A duplicate estimate goes to Recently Deleted instead, because estimates cannot be voided. A reissued duplicate no longer counts as a duplicate, so the warning clears on both. Nothing changes the number of a finalized document.

**Acceptance**

- [ ] Simulating two offline finalizations of INV-0007 shows the warning on both after sync, and neither number changes on its own.
- [ ] Reissue with a new number on the later INV-0007 voids it, opens a copy as a draft, clears both warnings, and finalizing the copy gives it the next number.
- [ ] Reissuing a duplicate EST-0020 moves it to Recently Deleted and opens a copy as a draft.
- [ ] Cancel in the action sheet changes nothing.
- [ ] INV-0043 and FAC-0043 do not show Duplicate number.

#### NUM-06 · A number is never used twice

**Priority:** Must

A printed number, prefix and number together, is never issued twice for a document type. A number counts as used while any document carries it, including void invoices, replaced versions and documents in Recently Deleted, and it stays used after Delete Now or the 30-day removal, because the app remembers those numbers with the synced settings. Remembered numbers from two devices are combined. Next Number is a setting, not a limit: it can go lower than numbers already used, and finalizing skips the used ones (NUM-02). When two devices changed Next Number, the later change wins. Gaps are allowed and can be filled later. (Until 1.83 this requirement was Highest number used and gaps, and the highest number was a limit.)

**Acceptance**

- [ ] Delete finalized EST-0019 and empty Recently Deleted, then set Next Number to 19: 19 is not accepted, and the next estimate is EST-0020.
- [ ] Voiding INV-0042 does not free 42; the next invoice is INV-0043.
- [ ] With 0050 to 0099 free and 0100 to 0120 used, setting Next Number to 50 is saved; 0050 to 0099 are issued, then 0121.
- [ ] Lowering Next Number on one device is kept after sync with a device that had a higher one.
- [ ] A number remembered on one device after Delete Now is not issued on the other after sync.

#### NUM-07 · The numbering sheet

**Priority:** Must

Numbering is edited in one sheet, used for both types, opened from a row on Settings › Numbering (NUM-03). The Numbering screen itself holds no fields, so Back and swipe back lose nothing; its footer reads Numbers are given when you finalize, never to drafts. A number is never used twice. (Screens 39 and 39b show the earlier design until they are redrawn; this requirement wins over them.)

- **Top bar.** Cancel at the leading edge, Save at the trailing edge, and the title Invoice Numbering, Estimate Numbering or Quote Numbering (TERM-06). Save is disabled when nothing changed or when a changed field is not accepted.
- **Preview.** At the top, the caption Next invoice (Next estimate, Next quote) and the full next number in large text with tabular figures, showing the typed prefix and number as they would print. While a changed field is not accepted, the caption reads Next invoice, unchanged and the saved next number shows in secondary text.
- **Note.** At most one, under the preview, only while both fields are accepted and something changed: Lower than INV-0120, which keeps its number. when the typed number is below the highest number used with the typed prefix; otherwise Skips 387 numbers. when it is above the current next number (NUM-03).
- **Fields.** One group: Prefix, then Next Number. Prefix uses the letter keyboard with capitals and no autocorrect; Next Number uses the number pad. Next Number opens showing the saved value padded to four digits; while typing, the field keeps what was typed and only the preview pads.
- **Messages.** One per field, under the group, in the rust error color, each worked out again on every edit, so a message goes as soon as its field is accepted and one field's message never clears the other's. With no message, the line under the fields reads You can change this at any time. Numbers already used are skipped. A field that was not changed is not checked, so an old saved value that these rules would turn away does not block saving the other field.
- **Saving.** Nothing is saved until Save. Save checks both fields again at that moment and writes the prefix and Next Number together. The sheet closes, the row shows the number that was saved, on Numbering and on Settings, and VoiceOver announces Next invoice is INV-0043. If the typed number was taken while the sheet was open, Save is refused with the used-number message and the new next free number, and the sheet stays open with the typed values. If the store fails, the sheet stays open with the typed values and the usual Couldn't save that change alert offers Try Again and Cancel (ERR-01).
- **Leaving.** Cancel with no changes closes at once; a value typed and typed back is not a change. Cancel with changes asks, in the standard confirmation: Discard Changes? with Discard Changes and Keep Editing. A swipe down with changes keeps the sheet open.
- **Keyboard and accessibility.** No Done bar over the keyboard. With a hardware keyboard, Return saves when Save is enabled and Escape cancels. A message is announced when it appears. At large text sizes a label sits above its field when they do not fit side by side.

**Acceptance**

- [ ] On the sample list the rows read INV-0043 and EST-0019; tapping one opens the sheet with the preview.
- [ ] Type 100 and Save: the row reads INV-0100 on Numbering and on Settings.
- [ ] Cancel after typing asks; Discard Changes leaves the row unchanged; Keep Editing keeps the text.
- [ ] Back from the Numbering screen changes nothing.
- [ ] Typing 42, which INV-0042 carries, shows the message and Use 0043, Save is disabled and the field still reads 42; Use 0043 puts the number in and enables Save.
- [ ] A free number below the highest one used shows the note and saves; a jump shows Skips with the count.
- [ ] Typing fac shows FAC; a seventh character and a hyphen do not go in; est on invoices is not accepted with the words of NUM-04 and the field keeps EST; FAC saves and the row reads FAC-0043.
- [ ] With Quote chosen, the sheet is titled Quote Numbering and the messages say quotes.
- [ ] An eighth digit is not accepted.
- [ ] Swiping down with changes keeps the sheet open.
- [ ] Tapping between the two fields saves nothing.

---

