## 27. Deferred and open items

### 27.1 Deferred to after 2.0

- Monetization. Decided December 13, 2026: 2.0 launches free and pricing may be added later (`Monetizations Plan/Out Loud Invoicing Monetization Plan.md`). The app stays one complete app; if a price is added it is for the whole app. No promise is made about what stays free, and nothing for pricing is built in 2.0 (PLAT-06).
- A Pro tier (a paid level above the free app). Possible, not planned.
- Taking card payments. Noted; not likely, because it needs a payment provider, accounts and a server.
- Teams. On hold (owner, December 16). Four routes are compared on the Teams options page (https://claude.ai/artifact/CbJaNxXADhjMhNJC2VhtAt): crew seats through Apple's Group Purchases, where the App Store runs the invitations and each person keeps their own documents (no server); Send to the Boss, a document sent as a file and added to the boss's list (no server); a shared iPhone and iPad workspace through iCloud sharing (no server, iPhone only); and a shared iPhone and Android workspace on a server with sign-in. If resumed, the first three are steps in that order, and the server route is only for a real market of Android crews. Team seats need a subscription price (Monetization plan, section 5). Joining a team would never move or hide a person's own documents; bringing them in is a copy that keeps their numbers.
- Sign-in (owner, December 16; Sign-in options page, https://claude.ai/artifact/9JWnq4bDAyY8SLjxQCM7xB). 2.0 has no sign-in (section 2), which Apple's guideline 5.1.1(v) supports for an app with no account-based features. If a later feature needs a server (a shared workspace across iPhone and Android, card payments, links customers open), sign-in is optional, uses Sign in with Apple first, and covers only that feature; individuals keep using the app with no account. Public wording says "no account to create", never that there will never be an account.
- Spanish release for Mexico and Latin America (L10N-04).
- Deposit field with Total, Deposit paid and Balance due (deposits go in Notes for now).
- Partial payments and balances. Mark Paid means paid in full; part payments go in Notes (LIST-05).
- Deleting void invoices (through Recently Deleted, keeping the number used) and archiving settled documents by year. Finished invoices stay undeletable in 2.0; Void and Replace with New Version cover mistakes (LIFE-04, LIFE-06). Options and requirements are on the comparison page listed in the handoff note.
- A discount feature.
- A user-chosen accent color for PDFs, and an optional footer line the user writes (a thank-you or terms). PDFs use black with one warm gray band and print only Page X of Y in 2.0 (PDF-01, PDF-03).
- Photos attached to documents.
- Automatic Sent status and pre-filled recipients.
- Autocomplete for line descriptions and prices from past documents. Customer names and addresses are already suggested in 2.0 (EDIT-03, EDIT-05).
- A cloud AI fallback for voice.
- Remove background in the logo cropper (lifting the logo off a colored background in a JPEG or photo). Until then such a logo prints with its background as a box; a transparent PNG prints cleanly (PROF-04).
- Mac and Apple Watch.
- Android. If built, a separate app with its own storage on the phone and Google's backup, no sign-in and its own Play Store pricing; a purchase on one store does not unlock the other. Documents move between iPhone and Android only by export and import, using the same file as the restorable backup below (owner, December 16).
- A second window of the app on iPad (two documents side by side). 2.0 has one window; it still resizes and shares the screen with other apps (ADAPT-03).
- A backup that Out Loud Invoicing can restore (importing an export). Until then, documents kept only on one device are covered by the device's own backup and by Export (SYNC-05).
- Printing several documents at once, Bluetooth receipt printers, and a printed line for the customer's signature (owner, December 16; Print options page, https://claude.ai/artifact/7ztkuyAMxhGRzNDwwdcaJX).
- A Mark Paid button directly on unpaid and overdue list rows (LIST-05). Possible future enhancement, only if testing shows the menu and invoice screen are not fast enough; it shortens the space for job names.

### 27.2 Open items to resolve during design

| Item | Decision needed | Proposed default |
| --- | --- | --- |
| App icon and logo mark | Design (VIS-03) | Commission after the template designs |
| Number prefixes in Spanish | Default prefixes for Spanish | COT and FAC |
| Overdue reminders | Whether to add a local notification when an invoice becomes overdue | Not in 2.0 |
| Email domain buttons outside the US | The four default domains for each later region (EDIT-16) | Decided with each region's release; until then every region gets the US four |

---

