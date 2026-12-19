# Out Loud Invoicing: items waiting for the owner

December 13, 2026, updated after the ten decisions. Companion to "Out Loud Invoicing gaps and inconsistencies review.md". Item numbers (A6, B13, D1) are the same in both.

## Summary

- **All ten decisions are made and written in.** You took the suggested answer on each. They are in Requirements 1.28, Technical Design 1.28 and Styling Guidelines 0.26, and the Word copies are rebuilt.
- **What still needs you is in three groups:** 12 tasks only you can do, 2 questions that wait on the M1 spike, and 13 screen changes that need your OK before I touch the canvas.
- **Nothing is committed.** All changes are uncommitted in the repo, as usual.
- **Two choices inside the decisions were mine.** I picked Arimo over TeX Gyre Heros for the document font, and I wrote the wording for the new About rows and the "couldn't open your documents" screen. Section 4 lists these with the other changes worth a look.

---

## 1. Tasks only you can do (12)

| # | Task | What I can prepare |
| --- | --- | --- |
| A12, E1 | Apple Developer account under the seller name; final bundle ID and iCloud container name (the container can never be renamed); reserve "Out Loud Invoicing" in App Store Connect; record the trademark check. | A checklist of the exact fields. |
| A10 | Name the mailbox for Send this description. | Nothing needed. |
| B1, F12 | Name the support inbox and the address of the support page. Help and support in About opens that page. | The support page text. |
| A13 | Get the test devices: iPhone 11 or SE 2nd generation, iPhone 13 or 14, iPhone 15 Pro or later, an iPad with and one without Apple Intelligence, and iPhone Duo. Hold one of each on iOS 26. | A table of what each kind is needed for. |
| A9 | Recruit 10 to 20 working owners to record voice memos of real jobs. The plan and the consent wording are in `Design/Describe the job real test set plan.md`. | Done: the plan. |
| E4 | Name the internal testers and the 5 to 15 outside testers. | A one-page tester script from scenarios A to J, and tester notes. |
| F2, E10 | Hire or brief a designer for the icon, wordmark and App Store imagery. A placeholder icon is enough for the first test build. | The designer brief (Styling Guidelines section 12 TO DO). |
| F3, E3 | Publish privacy policy, support and marketing pages on the Driftwood Studios site. | Drafts of all three. |
| C21 | The website drafts and the public Home and Apps cards still say "Out Loud turns…" and "Out Loud is for…". The saved copy in the project is corrected; the site is not. | I can change the site pages if you say so. The cards are public, so I have not touched them. |
| F1 | Approve the App Store name, subtitle, description and keywords. | A first draft. |
| E2, F10 | Feedback email and review contact for TestFlight and App Review. | The beta description, what-to-test notes and review notes. |
| F5, F6, F7 | Answer the App Privacy, age rating and Accessibility Nutrition Label questions in App Store Connect at submission. | Suggested answers, after milestone M11. |

Also: commit the changes, and empty `_to_delete/` (it holds `tmp.docx` and `tmp.md` from the Word rebuilds).

---

## 2. Waiting on the M1 spike (2)

Both are listed as spike tasks in the Technical Design (sections 6.2, 16 and 18). The requirement is written from what the spike shows.

| # | Open question | What gets decided afterwards |
| --- | --- | --- |
| A5 | What happens to documents on the device when the user signs out of iCloud, signs back in, or signs in to a different account. The documents currently promise three different things. | The rule, the notice text, and how Settings › iCloud looks when not signed in. |
| B11 | Whether the app can see sync problems such as a full iCloud account. | Two or three plain messages, and whether screen 40 may say "Up to date · Last synced 2 minutes ago". |

---

## 3. Screen changes (approved December 13; all drawn except the 3 rows waiting on milestones)

No canvas board or golden screen has been changed. Per your rule, here is every affected screen first. Rows marked **new** come from today's decisions.

| # | Change | Screens affected |
| --- | --- | --- |
| D1 | **Done December 13.** Remove the Mark accepted and Mark declined buttons (they moved to the More menu in 1.11). | 25b, 25c |
| D2 | **Done December 13.** Add line item as the full-width tinted button. | 12b |
| D3 | **Done December 13, narrower than proposed.** Names and units fixed on 04, 12b, 17, 18, 28, 29 and the units everywhere. Describe the job screens (19 to 21) keep "Rebuild lower stair treads" and "Screws and hardware" because VOICE-42 keeps the speaker's words. The dates on 14e, 27b and 31c match the worked examples in LIFE-03 and LIST-05, so they stay. Originally: one sample fixture: line names as in Styling 9.1 (Remove and rebuild lower stair treads; Exterior screws and hardware), quantity always with its unit (4 ea), and one fixed "today" of December 8, 2026. | 04, 17, 18, 19, 19b, 19c, 20 to 20i, 21, 28, 29, 34b for names and units; 14e, 27b, 31c for dates |
| D4 | **Done December 13.** Remove the Subtotal row from untaxed PDFs (handoff open item 2). | 04, 24 to 34b |
| D5 | **Done December 13.** Move "(provisional)" under the number so the date stays on one line. | 24, 24b, 25, 25d to 25g |
| B4 | **Done December 13: footer on 38, new 17b and new 24c.** Add the TAX-06 sentence to the Sales tax footer; draw one line sheet with the Taxable switch and one taxed PDF. | 38; new 17b; new taxed PDF |
| B16 | **Done December 13: 21c, 21b, 22b and 05h. The wording on them is a first draft; change anything you like.** Draw four states that have a new layout: Pick up where you left off, the words card when no charges were found, microphone not allowed, the Downloading row. | Four new screens |
| B1 | **Done December 13.** About gains Help and support, Share diagnostics and Acknowledgements (SET-04). | 35, in every device folder |
| B1 | **Done December 13: 03b.** The "Couldn't open your documents" screen (ERR-06). | One new screen |
| A6 | **Done December 13: 01d, 01e, 01f and 02b.** Setup with no iCloud account reads Step 1 of 2 and Step 2 of 2; the iCloud question later appears as a sheet over Documents, with screen 02's wording. | Variants of 01, 01b, 01c; one new sheet |
| A5, B11 | After the spike: Settings › iCloud not signed in, and what the status line may claim. | 40; one new |
| D8 | iPad and iPhone Duo first-pass pictures. | Redraw from a real build in M10, as already planned |
| D9 | iPhone dark set made by color swap. | Check against a real dark build in M11 |

Decision B13 means screens 20, 20b, 20d and 21 are right as drawn, so that row is gone. The document font change needs no redraw: the pictures already use a Helvetica look-alike.

Each light iPhone change also means regenerating its dark, iPad and iPhone Duo versions.

**Added December 14 (testing):** redraw screen **05b** with the **Top** button at the left of the bar (LIST-13), iPhone light and dark, and the scrolled lists in the iPad and iPhone Duo folders; boards `S05bListScrolled` and `DarkS05bListScrolled`. The list screens also still draw the Settings gear in the bar; it now sits beside Owed to you (SET-05).

**Added December 14 (capitalization):** most golden screens show at least one label that is now title-style (Mark Paid, New Estimate, Add Line Item, View Sample Invoice, Replace with New Version). Redraw them in all four folders when convenient; until then Styling Guidelines 3.3 wins over the pictures for capitalization only.

---

## 4. Applied, and worth a look before you commit

### From today's decisions

| # | What was written in | Where |
| --- | --- | --- |
| A8 | **Arimo** is the document font, bundled and embedded; Helvetica Neue is retired. I chose Arimo over TeX Gyre Heros because its licence (Apache 2.0) is simple and it covers more alphabets. It is drawn to Arial's widths, so it reads as plain business paperwork but is not a Helvetica copy. Say if you prefer TeX Gyre Heros; only the font name and the snapshots change. | PDF-01, PLAT-03, VIS-02; TD 7.1; Styling 10.1 |
| B1 | New SET-04 (Help and support, Share diagnostics, Acknowledgements) and new ERR-06. The screen wording is mine: "Couldn't open your documents", "Your documents are still on this iPhone. Nothing has been deleted.", Try again, Share diagnostics. | SET-04, ERR-06, section 14 |
| A6 | With no iCloud account, setup has two steps and the question is asked once, later, as a sheet. Nothing syncs until it is answered. | SYNC-05, PROF-06; TD 6.1 |
| B13 | A price the speech engine wrote in digits is not marked for its form alone. Words the app converts ("sixty two fifty"), low confidence and sound-alike pairs are still marked. | VOICE-31, VOICE-49; TD 4.9 |
| B15 | New PLAT-06: free, no purchases, United States only at launch. | PLAT-06 |
| A9 | The collection plan, with consent wording. The consent text is plain language, not legal advice. | `Design/Describe the job real test set plan.md`; VOICE-83 |
| B6, B8, B9 | Describe the job and Preview at the bottom on iPad; one window on iPad; no swipe actions on document rows. | VOICE-01, 27.1, LIST-10; TD 3.3, 9.2, 9.3 |
| A12, B14, E8 | Taken as yes with the rest: first public version 2.0; the sample's button reads New estimate once the user has documents; no extra crash tooling. | Decision log |

### From the earlier clean-up pass

| # | What changed | Where |
| --- | --- | --- |
| A7 | The editor page is its own native page. Only Preview and the PDF share the measured layout. | TD-08, TD 7.1, 9.5; EDIT-01, ENG-03 |
| A4 | New SYNC-06, finalizing wins: a finalized document never returns to a draft, and of two offline finalizes the earlier stands. The exact notice wording is still to be written. | SYNC-06; TD 6.4, 14.4 |
| A3 | Finished documents store their subtotal, tax and total; the profile stores Remind if no customer. | TD 5.3, 5.4, 5.8, 9.3 |
| A1, A2 | The production CloudKit schema is deployed before the first TestFlight build. Milestones are reordered: core app, M12 core beta, M7a to M7c voice, new M13 release. | DATA-03; TD 15.4, 16 |
| A11 | A release-candidate round: the App Store build goes to testers for a week, and that exact build is submitted. | VOICE-91; TD 15.5, 15.6 |
| B5, B7, B18 | Where a screen and the text disagreed on small wording, the text now follows the screen. | LIST-02, LIST-04, LIST-07, EDIT-02, VOICE-03, VOICE-04, section 9.2 |
| C2 | SEND-11 was used twice. The page on screen is now SEND-12. | All documents |

---

## 5. Added December 18 (Numbering)

From the numbering change (owner, December 18; Numbering; https://claude.ai/artifact/KvUH6P1naUag2AzhsAPL8T; Requirements 1.83). These three follow from what you approved but were not drawn or said in so many words. They are built as written here; say if any should change.

| # | Point | As built |
| --- | --- | --- |
| N1 | **The sheet's title.** The page drew "Invoices". | Invoice Numbering, Estimate Numbering and Quote Numbering, because a title names the screen (NUM-07). |
| N2 | **Note color.** | The going-lower and skips notes are ochre; a value that is not accepted is explained in the rust error color (NUM-07, Styling Guidelines section 4). |
| N3 | **Reset Test Data's place and words.** | A row in Settings › About in tester builds only: "Erase all 12 documents on this iPhone?" · "Numbering starts again at 0001. Your business details and settings stay." · Erase Documents · Cancel (VOICE-92). |

Settled by the same change: whether Numbering loses its Done bar (it has none now; its fields are in the sheet). Sales Tax's Done bar is still yours to decide.

Left as they are for you, because the handover did not name them (also in Steps still to do, Round 31): SYNC-06's "its number is skipped" and Technical Design 6.4's highestXNumberUsed; the Warn row's "This can't be undone." against the Discard Changes? and Reset Test Data confirmations; and VOICE-92 as the ID for a tool that is not a voice feature.

Screens 39 and 39b need redrawing, with new boards for the sheet (Steps still to do, Round 31).

---

## 6. Added December 18 (App-wide edge cases)

From the app-wide edge cases round (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj; Requirements 1.84). You approved the page's recommended handling as a whole. These four were recommendations you have not spoken to one by one. They are built as written here; say if any should change.

| # | Point | As built |
| --- | --- | --- |
| W1 | **Paid On….** A new menu item and a new requirement. The menu's name and where it sits are the handover's. | Paid On… comes directly after Mark Unpaid in a paid invoice's More menu and its row's menu. It opens a sheet titled Paid On with a calendar from the issue day through today; choosing a day saves it and shows "Paid date changed" with Undo (LIFE-11). |
| W2 | **A new version after the business details changed.** | A new version prints today's business details, and its banner adds "Prints your business details as they are now." when they differ from the original's. The alternative is to keep the original's details, as it keeps the original's tax (LIFE-05). |
| W3 | **The text limits.** The numbers are a starting point, not measured against real documents. | Names 100; addresses 250; line description 500; notes 4,000; payment instructions 1,000; phone, email and website 100; ID labels 16; ID numbers 40; tax label 24 (VAL-05). |
| W4 | **No space left: only half built.** | A save that fails for lack of space says "There's no space left on this iPhone." (ERR-01, ERR-02). The page also suggested a Not saved yet mark on the editor page. That is a visible change to the page, so it is not built and is yours to decide. |

Two more from the same round:

| # | Point | As it stands |
| --- | --- | --- |
| W5 | **File protection.** | No file-protection setting exists for the store or for the shared PDF copies, so both take the system default. Confirm that this is intended (Technical Design 5.1). |
| W6 | **The microphone switched off in the middle of a description.** | A refused microphone is covered (VOICE-24, VOICE-15). Switching it off in iOS Settings during a description is not; the suggested default is in `Requirements/Requirements still undefined.md`. |

Settled by this round: nothing in sections 1 to 5 is closed by it. The "Couldn't open your documents" screen from B1 is now built in a small form, with Try Again and Share Diagnostics; the line under its title is not on it yet (ERR-06).

Left as they are for you, because the handover did not name them (also in Steps still to do, Round 32): VAL-01 says only an amount too large blocks Preview, and a negative price blocks too; ERR-03's Try Again on a row against LIFE-02's no retry question; DATA-03's final model against ENG-07's stated reset; and Technical Design 13.1's older error sketch. The three numbering passages in section 5 are still open.

Screens that would change are listed in Steps still to do, Round 32.
