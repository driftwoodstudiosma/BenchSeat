## 14. Settings

Settings is reached from the document list toolbar. It is a native grouped list.

| Group | Settings | Synced across devices |
| --- | --- | --- |
| (first, no heading) | The business: logo, name and Logo, address, ID numbers, payment; opens Company (PROF, SET-05) | Yes |
| (no heading) | Template (PDF-01) | Yes |
| Documents | Estimate or Quote; Labor or Time; default invoice terms; default estimate validity; currency; paper size; Remind If No Customer | Yes |
| Data | iCloud: Use iCloud or Only on this device, with status and last export; Export; Recently Deleted | Choice, status and last export date are per device |
| Numbering | Next Estimate (or Next Quote) and Next Invoice, each showing the full next number; each opens Numbering, where a row opens the numbering sheet for that type's prefix and Next Number (NUM-03, NUM-07) | Yes |
| Tax | Tax on or off; rate; label; categories taxable by default | Yes |
| Describe the Job | Microphone permission status with link to system Settings; Voice status; Apple Intelligence status (SET-02) | No (device) |
| About | Privacy, Acknowledgements, Help and Support, Share Diagnostics, Version (SET-04) | Not applicable |

#### SET-04 · Help, diagnostics and acknowledgements

**Priority:** Must

Settings › About has four rows besides the version. There is no privacy summary screen inside the app and no separate Privacy policy row. The rows appear in this order: Privacy, Acknowledgements, Help and Support, Share Diagnostics, then Version (owner, December 18, option B; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv). Help and Support is not first, so that people look for answers before writing to support; Share Diagnostics sits beside it because support asks for it; Version is last, as in iOS.

- **Privacy** opens the full privacy policy on the publisher's website in the browser: https://www.driftwood-studios.com/outloud-invoicing/privacy/. App Store guideline 5.1.1 requires this link inside the app as well as in the listing, and the same address is given in App Store Connect.
- **Acknowledgements** shows the licence notice for the bundled document font (PDF-01).
- **Help and Support** opens the app's support page on the publisher's website in the browser. The address is set before release and is the same one given in the App Store listing. The page carries one line on Recently Deleted: documents there are removed 30 days after they were deleted, counted by the device's date (LIFE-08).
- **Share Diagnostics** collects the app version, iOS version, device model, how many documents are in each state, the iCloud status and recent log entries into a text file, and opens the share sheet with it. It holds no customer names, addresses, amounts, line text or words from a description. Nothing is sent unless the user sends it. It also works when the documents could not be opened (ERR-06): the counts are left out and the file says why the store did not open, as the error's type, domain and code only.

**Nothing more is needed for App Review** (checked December 18), so no rows are to be added: the Privacy row is the in-app privacy policy link guideline 5.1.1(i) asks for; the support URL is set in App Store Connect and Help and Support repeats it; there is no Terms of Use row, since there are no auto-renewing subscriptions or purchases (PLAT-06) and Apple's standard licence applies; there is no account deletion, since the app has no accounts; and the Arimo licence notice is in Acknowledgements.

**Acceptance**

- [ ] Help and Support opens the support page; with no connection the browser shows its own message and the app shows none.
- [ ] A shared diagnostics file contains none of the customer names, addresses or line descriptions in the user's documents.
- [ ] Acknowledgements shows the font's licence text.
- [ ] Privacy opens the privacy policy page at the address given in App Store Connect; About has no second privacy row.
- [ ] About lists Privacy, Acknowledgements, Help and Support, Share Diagnostics, Version, in that order.

#### SET-05 · How Settings opens

**Priority:** Must

The gear sits at the right of the navigation bar, as screens 05 and on draw it, while the document list is at its top. The list's large title is Documents (LIST-06), and at rest the gear sits in the bar above it. Once the list is scrolled and the Owed to you header scrolls away, the gear goes and the bar holds only the title; back at the top the gear returns (owner, December 14). Getting back to the top is the Top bubble near the bottom of the list (LIST-13, December 16). It pushes Settings in the list's own column, with the standard back button to Documents and a large title (screen 35); it is not a sheet. The screens inside Settings push after it. When the company profile is opened from a document (the editor's company header, EDIT-06, or Add Business Name in the finalize confirmation, SEND-10) it appears as a sheet over that document with Done, so closing it returns to the editor or the preview.

**Settings opens with the business** (owner, December 17; option 3D). Its first row, in a group of its own, is the logo in a tile, the business name in a larger weight, and the line Logo, address, ID numbers, payment. It opens Company. With no logo there is no tile and no placeholder picture; with a logo and no name the title is Company Profile; with neither it is Add Your Business Name in action blue. The tile is white in dark mode too, as the page is, and a wide logo is fitted whole inside it. The gear on Documents is unchanged: it is not replaced by the logo, and no logo or app branding appears on the document list.

**Acceptance**

- [ ] The gear opens Settings full height with a back button; back returns to the list.
- [ ] Scrolling the document list down removes the gear from the bar and puts nothing in its place; the Top bubble or scrolling back brings the gear back.
- [ ] From a draft, tapping the company header opens Company with Done; Done returns to the draft.
- [ ] With a logo and name, Settings' first row shows the logo, Brindle Falls Woodworks and Logo, address, ID numbers, payment, and opens Company.
- [ ] With neither, the row reads Add Your Business Name; with a logo and no name, Company Profile.
- [ ] In dark mode a transparent logo sits on a white tile.

#### SET-01 · Synced settings

**Priority:** Must

Settings marked as synced are stored with the company data and follow the user to every device, including Remind If No Customer (SET-03). Device settings (last filter, permissions) stay on the device. A settings screen saves only what was changed on it: a value changed meanwhile somewhere else (the company sheet on iPad, another device) shows in its fields and is never written back over with an older one. Settings screens save when a field is left, with one exception: Numbering is edited in a sheet and saved with Save (NUM-07).

**Acceptance**

- [ ] Changing the tax rate on iPhone appears on iPad after sync.

#### SET-03 · Document defaults

**Priority:** Must

The Documents group in Settings opens native choice lists with a checkmark on the current value:
- Estimate or Quote: the first row (TERM-02).
- Labor or Time: the second row; Labor (default) or Time (TERM-10).

- Invoices Due: Due on receipt, 7 days, 15 days (default), 30 days, Custom (a number of days, 1 to 365, typed on its own screen and saved with Save; the Custom row then shows it with the checkmark). Footer: You can change the due date while editing an invoice.
- Estimates Valid For: No end date, 15 days, 30 days (default), 60 days, Custom (a number of days, 1 to 365). Quotes Valid For lists the same. Both lists put the choice that isn't a number of days first and Custom last, in the same group as the others (owner, December 18, option C; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv). Footer: You can change the date while editing an estimate.
- Currency: as in MONEY-03. Footer: Changes apply to new documents. Existing documents keep their currency.
- Paper Size: US Letter, A4, with the to-scale comparison above the list (PDF-02). Tapping either page in the comparison chooses that size, the same as tapping its row. Footer: Finished documents keep their size.
- Remind If No Customer: a switch at the end of the group, on by default. Footer: Asks when you finalize a document without a customer. Turned off, finalizing never asks about a missing customer (SEND-10); the business details question still shows. Finalize and Don't Ask Again on the customer question turns it off too (SEND-10; owner, December 19); it is turned back on here.

The lists show no example dates.

**Acceptance**

- [ ] Choosing 30 days under Invoices Due makes the next new invoice due 30 days after its date, and the Settings row reads 30 days.
- [ ] The Currency screen opens with the current currency in Selected and finds Mexican peso by searching pes.
- [ ] Estimates Valid For lists No end date first and Custom last; Invoices Due lists Due on receipt first and Custom last.

#### SET-02 · Describe the job status

**Priority:** Must

The app cannot turn the microphone, voice or Apple Intelligence on or off; the Describe the job group only reports their state (VOICE-75, VOICE-76). Values are plain secondary text, never colored.

| Row | State | Value | Tap |
| --- | --- | --- | --- |
| Microphone | Allowed | Allowed | Opens Out Loud Invoicing's page in the Settings app |
| Microphone | Denied | Not allowed | Opens Out Loud Invoicing's page in the Settings app |
| Microphone | Not asked yet | Not asked yet | Shows the system permission prompt |
| Microphone | Restricted | Restricted | Opens Out Loud Invoicing's page in the Settings app |
| Voice | Speech files ready | Ready | Nothing (no chevron) |
| Voice | Speech files downloading | Getting ready | Nothing |
| Voice | Device language not supported | Not available in this language | Nothing |
| Apple Intelligence | Available | On | Nothing |
| Apple Intelligence | Turned off | Off | Nothing |
| Apple Intelligence | Model still downloading | Getting ready | Nothing |
| Apple Intelligence | Device not eligible | Not on this device | Nothing |

One footer shows in every state: Describe the job works on every iPhone. Where Apple Intelligence is on, it's used as a second check. (On iPad it reads every iPad.) Microphone Not allowed or Restricted adds: You can still type the job instead. The footer never suggests turning Apple Intelligence on, and never names a menu path inside the Settings app.

**Acceptance**

- [ ] With microphone access denied, the row reads Not allowed in gray, tapping it opens Out Loud Invoicing's page in the Settings app, and the footer includes You can still type the job instead.
- [ ] Before the first Describe the job, the Microphone row reads Not asked yet and tapping it shows the system prompt.
- [ ] On an iPhone 13 the Apple Intelligence row reads Not on this device, the Voice row reads Ready, and voice works.
- [ ] With Apple Intelligence turned off, the row reads Off and no text asks the user to turn it on.
- [ ] Changing microphone access in the Settings app and returning to Out Loud Invoicing updates the rows without restarting.


---

