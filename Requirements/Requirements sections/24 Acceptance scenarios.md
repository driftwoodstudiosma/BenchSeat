## 24. Acceptance scenarios

These end-to-end scenarios exercise the decisions most likely to affect a real customer. Run them on a signed build on iPhone, iPad and iPhone Duo.

#### A. Write and send an estimate

From a fresh install, choose Estimate in setup and skip the business step, tap New, New Estimate. Enter customer Rosa Kettering; open Job Details and enter Kitchen remodel and 803 Sorrel Ct. Tap Add Line Item and enter Cabinet install, Labor, Hours, 3.5 × 80, then Add Another Line: Lumber, Materials, Flat, 500, then swipe the sheet down. Drag Lumber above Cabinet install. Add the note Use the side entrance. Preview, then Finalize and confirm. Expect the finished estimate with the card Finalized as EST-0001 and Start Invoice with Share beside it. Tap Share: the share sheet, with EST-0001, lines in the new order, a total of $780.00, the note and Valid until 30 days out. Cancel sharing; the card is gone, the buttons are unchanged, the estimate screen shows EST-0001 with the status Open, and Back goes to Documents. Search ros and find it. (EDIT, LINE, NUM, SEND, LIST)

#### B. Convert, invoice and get paid

Mark EST-0001 Accepted. Tap New, Invoice from an Estimate, search ros and choose it. Change hours to 4. Expect an invoice draft of $820.00 and EST-0001 still $780.00. Finalize: INV-0001, Due 15 days out, Re: EST-0001 on the PDF, Owed to you $820.00. Mark Paid from the row's menu: Paid with today's date, Owed to you $0.00. (NEW, LIFE, LIST)

#### C. Overdue and void

Finalize a second invoice with terms Due on receipt and advance the device date two days: Overdue · 2 days. Void it: it stays in Invoices as Void, leaves Owed to you, and its shared PDF shows VOID. Confirm no Delete action exists on it. (DATE, LIFE, PDF)

#### D. Replace with New Version

Start a new version of INV-0001 (paid): confirm the prompt, change a price, finalize. Expect one INV-0001 v2 in the list showing Unpaid, and the original reachable from Previous Versions with its original PDF. (LIFE-04, LIFE-05)

#### E. Describe the job on every kind of device

On an iPhone 13 in airplane mode, tap Describe the Job and say: I had 35 hours at 75 dollars an hour, my helper did 38 hours at 65, 30 sheets of plywood at 35 each, the dumpster fee was 225. Watch the lines build in the tray while talking. On Check the Lines, the four lines are showing within a second ($2,625, $2,470, $1,050, $225); tap a line and its words are highlighted in What you said. Add 4 lines: they arrive tinted and labeled FROM YOUR DESCRIPTION · CHECK IT, with 4 lines added · Undo and no preview. Repeat on an iPhone 11 or SE 2nd generation: talking works and gives the same four lines. Repeat on a device with Apple Intelligence on: the same lines show at once, and no line shows a number that was not said. Say a price as fifteen or fifty: the line is marked Check this number. Force-quit while listening and reopen the draft: Pick up where you left off is offered. Repeat with microphone access denied: the sheet opens to typing. (VOICE)

#### F. Tax

Turn tax on at 6.625% with Materials taxable by default. Create an invoice with $280 of labor and $500 of materials. Expect Subtotal $780.00, Sales tax (6.625%) $33.13, Total $813.13. Change the rate to 7%: the draft updates, finalized invoices do not. Turn tax off: no tax appears on new documents. (TAX)

#### G. Numbering edge cases

Set the next invoice number to 215 and finalize: INV-0215. Delete a draft and finalize another: INV-0216 (no gap). Set the next invoice number to 100, which is free and below INV-0215: it is saved with the note Lower than INV-0216, which keeps its number., and finalizing gives INV-0100. Enter 215: it is turned away as already used, stays in the field, and Use 0217 is offered. With two devices offline, finalize one invoice on each, then reconnect: both show Duplicate number and neither renumbers. (NUM)

#### H. Two devices

On iPhone and iPad with the same Apple Account, create a draft on iPhone with a logo in the profile; open it on iPad and add a line; finalize on iPad; mark paid on iPhone. Expect consistent content and status on both, one company profile, and the original PDF on both. Sign out of iCloud on iPad: the app keeps working locally. (SYNC, PROF-01)

#### I. iPad and iPhone Duo layout

On iPad, select a document and edit a line: the sheet appears as a side panel. On iPhone Duo, start typing a description folded, then unfold: the text, open line and scroll position remain. Then check each pose: folded (toolbar down the side, every action reachable), open and held wide, open and held tall, half folded (nothing in the fold), and Split View beside another app. (ADAPT)

#### J. Accessibility and language readiness

At the largest accessibility text size with VoiceOver on, complete scenario A. Run a pseudo-localized build with 40% longer strings and check for clipped labels. Switch the region to Mexico and check number entry with a comma decimal and MXN formatting. (A11Y, L10N)

---

