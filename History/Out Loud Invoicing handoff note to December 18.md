_Archived December 19, 2026. This is the handoff note as it stood on December 18, kept as a record of decisions and why. Parts of it are out of date; the requirements, technical design and styling guidelines are the source of truth._

# Out Loud Invoicing handoff note

Written December 12, 2026, at the end of a long design session, so the next session (human or AI) can pick up without rereading the conversation. It covers what the documents do not: why decisions were made, what was tried and rejected, how the owner likes to work, where everything lives, how the design canvas is organized, and what is still open.

The documents remain the source of truth for *what* the app does. If this note and a document disagree, the document wins; raise the conflict rather than guessing.

**Start here:** read section 1 (where things live), section 4 (how the owner works) and section 7 (open items). Then pick up `Requirements/Requirements still undefined.md`, which lists 24 undefined behaviors and 8 inconsistencies, each with a suggested default. All 24 gaps were decided late on December 12 (section 3, "Top five gaps" and "Remaining 17 gaps"); the 8 inconsistencies are fixed too. On December 13 a review of the whole folder found 87 further items; the fixes that needed no decision were applied (Requirements 1.27, Technical Design 1.27, Styling Guidelines 0.25), and the rest wait in `Claude outputs/Out Loud Invoicing items waiting for the owner.md` (section 3, "December 13 review").

---

## 1. Where everything lives

| What | Where | Notes |
| --- | --- | --- |
| Requirements | `Requirements/Out Loud Invoicing Requirements v2.md` (+ `.docx`) | Change history runs to 1.10: 1.6 is the earlier December 12 work, 1.7 the top-five gaps, 1.8 the remaining 17 gaps, 1.9 inconsistencies 3 to 5 and screen 23, 1.10 invoicing from a draft estimate, 1.11 Mark accepted and declined moved to the More menu, 1.12 Estimate or Quote, 1.13 part hours and days, 1.14 PAID stamp, 1.15 Mark unpaid, 1.16 Replace with new version, 1.17 list order, 1.18 PDF templates, 1.19 Share beside the main button. Markdown is the source of truth. |
| Technical design | `Design/Out Loud Invoicing Technical Design v2.md` (+ `.docx`) | Same rules as the Requirements. |
| Styling Guidelines | `Design/Out Loud Invoicing Styling Guidelines.md` (+ `.docx`) | v0.8. |
| Requirements still undefined | `Requirements/Requirements still undefined.md`, and the Claude Doc https://claude.ai/artifact/FFcUUNamyLXhrQEWEUWMaF | The next round of work. The Claude Doc may carry the owner's comments; check it first. |
| Agent instructions | `CLAUDE.md` | Doc map, working rules, engineering and UI rules in short form. |
| December 13 review | `Claude outputs/Out Loud Invoicing gaps and inconsistencies review.md` (all 87 items) and `Claude outputs/Out Loud Invoicing items waiting for the owner.md` (what still needs the owner) | The next round of work. Item numbers (A1, B4, C12) are the same in both. |
| Golden screens | `Golden Screens/` (iPhone, iPad and iPhone Duo, each with Light mode and Dark mode; see its README) | 309 PNGs: iPhone 112 light and 113 dark, iPad 18 per mode, iPhone Duo 24 per mode; named by screen number (section 6). |
| Design canvas | https://claude.ai/artifact/7T9MW4xcC8HCBLGuRUZT7k | The editable source of every golden screen. Explained in section 5. |
| Canvas tools | `tools/canvas/` | `expand.py` and `render_board.py` turn a canvas board into a golden PNG. See its README. |
| v1 review | A Claude Doc titled "BenchSeat v1 code review" (the old name), listed as a companion document in the Requirements | Flaws, optimizations and patterns from the unreleased v1 app. |
| Code | `OutLoudInvoicingCodebase/` | Empty until milestone M0. The Xcode project, app target, packages and UI tests all go here (Technical Design 3.1). Start agents at the repository root, not inside this folder. |
| Go live plan | `Go Live Plan/Out Loud Invoicing Go Live and Go To Market Plan.md` | Stages and gates to the App Store, the listing drafts, the message and channels, and the owner's decisions of December 13. |
| App icon | `Images & logos/Option 10 - spoken on paper/` (in use); options 1, 6, 7 and 8 in their own folders beside it, with the same files | Option 10, "Spoken on paper", chosen December 13 from ten on the icon canvas (https://claude.ai/artifact/LTD1LCorsToTJBR3hoCpKk). Light, dark and tinted 1024 PNGs as an Xcode icon set, SVG masters and Icon Composer layers. A placeholder until the designer's final icon. |
| Execution plan | `Milestones and Execution Plan/Out Loud Invoicing Milestones and Execution Plan.md` | The owner's step-by-step plan: a tracker, the loop for every milestone with the prompt to start one, and each milestone's builds, owner steps and done-when. Follows Technical Design section 16; if they disagree, the Technical Design wins. |
| Monetization plan | `Monetizations Plan/Out Loud Invoicing Monetization Plan.md` | Free at launch, pricing possibly later; the owner's decisions of December 13. |
| Repository | `github.com/driftwoodstudiosma/OutLoudInvoicing`; the folder is `OutLoudInvoicing` | Renamed on December 13 from the old folder and repository name. A root `.gitignore` covers Xcode and Swift package build output. |

**The Word copies were rebuilt on December 13** from the Markdown (Requirements 1.20, Technical Design 1.20, Styling Guidelines 0.18). After the next Markdown change they lag again; rebuild with `tools/docx/` (see its README).

**Git:** the owner commits to the repo themselves. Agents edit files and never commit unless asked. Everything from December 12 is uncommitted. Renamed files show up in git as a delete plus an add.

**Deleting files:** the shell on the owner's computer cannot delete. Move unwanted files into `_to_delete/` and tell the owner. It currently holds `HANDOFF.md.bak` and `00 Feel - AI default vs BenchSeat.png`. Since December 13 it also holds `tmp.docx` and `tmp.md`, left by the Word rebuild.

### Comparison pages (separate from the canvas)

The owner reviews options on separate pages first, then picks. These are all decided and applied unless noted.

| Page | Link | Outcome |
| --- | --- | --- |
| PDF templates | https://claude.ai/artifact/b1212fa2-277c-43d4-8f43-8c911ece2d8b | Classic, Compact, Statement |
| Document settings | https://claude.ai/artifact/435392e7-a3e0-47ad-8671-66c6ece8b562 | Screens 35d to 35g |
| Owed to you with several currencies | https://claude.ai/artifact/3a0cea20-ac27-4ed4-bd56-f99d79b4e45f | Option A, screens 05c and 05d |
| Long amounts in list rows | https://claude.ai/artifact/MHk4mxbqRVZUFbvABj7nqg | Amount moves under the name |
| Finalize and share | https://claude.ai/artifact/8853Xi4bphXBJFFqqHsSPB | B plus C's Finalized sheet, screens 24 to 26 and 25b to 25f. The sheet was removed December 16 (Finalize flow) |
| Other line category | https://claude.ai/artifact/9v59PgVwDsBtNQStYWJdn4 | A and B, screens 16b and 16c |
| Talk more | https://claude.ai/artifact/9naYLkTZUfRWNwzpnQKuLc | As mocked, newest lines tinted (A), screens 20c and 20d |
| Version labels | https://claude.ai/artifact/Rhdmq9NPfxvkFRMxNNn1uB | v2, plus a tappable v2 on 34b |
| Document card spacing | https://claude.ai/artifact/AyTnmjJnwPfT5PJWH6MVJg | A, 6 pt gap |
| Add line item | https://claude.ai/artifact/TyLkLDPjWUuakFpJMFyhdC | B, tinted full-width button |
| Paid mark | https://claude.ai/artifact/EBfzLpveJYiiS9Dt9woQqm | Stamp like VOID (B), reading PAID with no date; on display, shares and export; not on thumbnails; screen 31 |
| Mark unpaid | https://claude.ai/artifact/U5qNaKpDqmSnWsyMseb2gj | In the More menu and paid row menu (1 A); no question, Undo message (2 A); all of 3 A; screens 06b, 31b, 31c |
| New version label | https://claude.ai/artifact/WSjojvcB9DDWDMBH4T3iwf | Replace with new version (1 A); Duplicate unchanged (2 A); confirmation drawn (31d); all of 4 A |
| Document list order | https://claude.ai/artifact/CiHEPRTbT3hPP8nYHsHWSd | Recent activity, plain (1 A); all of 2 A |
| Invoice templates (overview) | https://claude.ai/artifact/Udprj4Zt4xsP4brwEoCDNm | The three templates full page, the picker, and the invoice in each state |
| Invoice template options | https://claude.ai/artifact/64bmhKxA6m99ccsYNE6jYB | All 12 decisions A (3.8 Due on receipt in the due date's place; 3.12 pale Statement fill, gray Compact detail) |
| Share on unpaid invoices | https://claude.ai/artifact/RKxhuqN8ztaHBzSLALrAS5 | Side by side (1 A); all of 2 A; extended to every estimate state with Start invoice |
| Deleting and archiving | https://claude.ai/artifact/5a62V1aGfgd3AqLoByiBpR | Path 1: keep the no-delete rule; void deletion and archive by year deferred with their requirements on the page |
| Part hours and days | https://claude.ai/artifact/WbuUhygs1uK9gZRTxSxnht | 1 yes (voice halves, quarters, minutes), 2 yes (display), 3 C (keypad bar); screens 15b, 20f |
| Estimate or Quote | https://claude.ai/artifact/BRhWv5aiF8hzP4kuqk7tWa | All 18 A, setting label "Estimate or Quote" (both capitals); screens 01b, 01c, 35h, 35i, 05f, 10b, 27d; 01, 02, 35 changed |
| Invoice from a draft estimate | https://claude.ai/artifact/7Ek7vRaK7pCSjJkBactYnJ | W2 (ask once), Undo yes, no ••• menu item; screens 11c, 14e |
| Inconsistencies 3 to 5 | https://claude.ai/artifact/CJAXkgPtnRR4mVm2GjdAdA | 3 A (switch stays at the end of Documents) and it syncs, 4 A (Replaced in gray), 5 A (Reissue with a new number); screen 39c |
| Remaining 17 undefined requirements | https://claude.ai/artifact/AVRg5EAzpZqtomro1nFxLS | A for all 17; screens 05e, 08b, 14c, 14d, 19c, 20e, 28b, 36, 46b |
| Top five undefined requirements | https://claude.ai/artifact/XTmWnEoLVMwFgaghwQGz8i | 1 B, 2 B, 3 B, 4 A, 5 A, 6 B (footer: Printed under your contact details.); screens 02, 11, 11b, 12c, 25g, 36, 38, 40, 40b |
| Sign-in options | https://claude.ai/artifact/9JWnq4bDAyY8SLjxQCM7xB | No sign-in in 2.0 (all four recommendations); Android separate if built |
| Teams options | https://claude.ai/artifact/CbJaNxXADhjMhNJC2VhtAt | Teams on hold; four routes kept for later |
| Editor fixes | https://claude.ai/artifact/Px3S9n6Rj5x3yQaU8vLR6m | Owner approved all, December 16; item 17 dropped (Done stays on the Finalized sheet and the company profile sheet). Requirements 1.54, Technical Design 1.52, Styling Guidelines 0.41 |
| Print options | https://claude.ai/artifact/7ztkuyAMxhGRzNDwwdcaJX | B in the menus; Print on the Finalized sheet (gone with the sheet later that day); Print Draft in Preview with DRAFT mark (removed later that day: drafts never print); Command-P |
| Finalize flow | https://claude.ai/artifact/7MB1CNm4rhyNdiDv417RSr | Finalized sheet removed; card without a button; no pop-up (1 ok, 2 A, 3 ok) |
| Back to top bubble | https://claude.ai/artifact/Pg9QyoLHd8mgq96ZA5ybMz | B, native floating button, rules as listed (owner, December 16) |
| Draft rows: share icon | https://claude.ai/artifact/4p7Z7wdfWi1UxZ3hWo2mqU | A, space kept, smooth path to Preview; Print Draft already removed (1.63) |
| Estimate editor: fixes and ideas | https://claude.ai/artifact/1mGJEEv6Vn94xnFDZZrR1c | All five recommendations approved (owner, December 17): line sheet in any order with a status line, smart Next, Add Another Line and a checkmark; content-height sheet; no Done bar on page fields; full-width company header; rounded line rows. Not built: explicit Add sheet, folded company details, flat rows with a darker handle, compact sheet with menus. Requirements 1.71, Technical Design 1.64, Styling Guidelines 0.52 |
| M8 questions | https://claude.ai/artifact/FSc1aSD9KbknEz7Hn9VPNA | 1 B, 2 **C only, no rewording**, 3 D, 4 B, 5 B, 6 **C**, 7 B (owner, December 17). Requirements 1.70, Technical Design 1.63, Styling Guidelines 0.51 |
| Replace with New Version: every message | https://claude.ai/artifact/TmvTnVnUDfWDbR7eYYFfh8 | A; confirmation trimmed; one phrase; earlier-version note adds printed (owner, December 16) |
| Unfinished line bubbles: outline or not | https://claude.ai/artifact/FohMTJC9wusVzsCb13G4iH | Option C, ochre outline and fill (owner, December 18). Round 2 (B+, C+, Fix Them First) not chosen. |
| No business name: when to ask and what to call it | https://claude.ai/artifact/SGn6WxC6um9psMwwLoT4Qy | 1 B, 2 B, with suggestions (owner, December 18) |
| The top of Documents | https://claude.ai/artifact/13V1onnGBEYq9js7YzRE8v | C and D with all suggestions (owner, December 18). B and E rejected. |
| Keyboard bar buttons | https://claude.ai/artifact/4KWA2K1rUqjHR3A3T3sdqS | D with all suggestions (owner, December 18). A, B, C and E rejected. |
| Numbering settings: edge cases and recommendations | https://claude.ai/artifact/KvUH6P1naUag2AzhsAPL8T | Every recommendation approved with a soft floor, the owner's own choice (December 18); the edit sheet is option C. The page's hard floor and its finalize warning (R13) are gone: the handover wins over the page. Requirements 1.83, Technical Design 1.74, Styling Guidelines 0.64 |
| App-wide edge cases and recommended handling | https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj | The recommended handling approved as a whole (owner, December 18): built, tested first, left alone or written into the technical design, case by case, as the handover says; where the handover and the page differ, the handover wins. Four points wait for the owner's word. Requirements 1.84, Technical Design 1.75, Styling Guidelines 0.65 |

---

## 2. Project story, in short

- **Out Loud Invoicing 2.0 is a rebuild** of an unreleased v1 called Blue Collar Billing. It was renamed BenchSeat because of a trademark conflict, then rebranded on December 12 to **Out Loud Invoicing**: three words. Since December 13 the full name is used everywhere, including the Home Screen and the app's own text; the short form "Out Loud" is never used alone, for trademark reasons (code names such as OutLoudDomain are fine). The earlier names must never appear in code, UI, PDFs or file names; the only exception is the repo's folder name, `benchseat`.
- **Positioning:** the document is the product. It's for small business owners and sole proprietors, first of all tradespeople. Describe the job (voice and text) is the feature that widens the audience, so wording must stay general (a dog groomer, a tutor, a photographer).
- **v1 was SwiftUI, SwiftData and CloudKit** and never shipped. The owner's complaints were that the UI looked old, the voice-and-text feature was buggy and too basic, and editing line items felt cluttered. Monetization is deliberately left out of 2.0.
- **What the owner loved in v1, and 2.0 keeps:**
  - Document thumbnails that look like real pages, like Adobe Scan.
  - The documents tab with search and filters.
  - Amount, status and share visible on every row.
  - Starting an invoice blank or from an estimate.
  - Line items laid out like the document itself.
  - Seeing what was said or typed before it turns into lines.
  - A slight gap between documents in the list, now restored.
- **Platforms:** iPhone, iPad and the folding iPhone (called iPhone Duo in the docs). Spanish for Mexico and Latin America comes after 2.0.
- **Users to design for:** older users, fast power users, and people on a job site (gloves, sun, one hand).

---

## 3. Key decisions and why

Decisions from before December 12 are summarized; December 12 decisions are listed in full because they are new.

### Look and feel (earlier)
- **Color is Coastal Deep.** The owner wants blue as the theme color, a clean modern look, and cool backgrounds that are never beige.
- **Avoiding an "AI look" is a standing concern.** That's why the Styling Guidelines have a Feel section, a do/don't mood board and a "Never do" list. Shadows appear only on paper: thumbnails, the editor page and the PDF.
- **Feel references** are Adobe Scan, Apple Wallet and Apple Weather: calm at a glance, quick in the hand.
- **Status is a quiet colored word plus a detail** ("Unpaid · Due Dec 18"). Pills were rejected.
- **Mark paid** lives in the row's long-press menu and as the main button on the invoice screen, with Undo. A Mark paid button on the row itself is deferred.

### December 12 decisions
- **Rebrand** to Out Loud Invoicing, as described in section 2.
- **Finalize and share are separate steps.** Preview shows Finalize, which asks for one confirmation. Then the finished document opens with a Finalized card at the top ("Finalized as EST-0019", "Ready to send to José Ortega."), which has no button. There is no Finalized sheet and no toast (changed December 16, see "Finalize flow" below). The share sheet never opens on its own, and Back always goes to Documents. Covered in SEND-02 and SEND-09 to SEND-11; SEND-08 is retired.
- **The finalize confirmation adds notes when they apply:** no customer (with "don't mention it again", turned back on in Settings › Documents › Remind if no customer), a picked date that has already passed, a $0.00 total, and the wording for a new version. Covered in SEND-10.
- **Preview's More menu** holds only Delete draft. Finalize in a row's menu opens Preview, so nothing is finalized unseen.
- **Estimate acceptance.** Accepted and declined estimates never expire. Marking accepted or declined has Undo. Finalizing an invoice made from an estimate marks that estimate Accepted, even if it was declined (LIFE-10). Starting an invoice from a declined estimate asks first. Screen 27b shows an accepted estimate.
- **Versions replace revisions.** "Rev 2" became v2, and the first version has no label (it's called the Original). "Revise" became New version. "Superseded" became Replaced, as in "Replaced · by v2 on Dec 9", where v2 is tappable and returns to the current version. A finalized new version of a paid invoice starts Unpaid, and of an accepted or declined estimate starts Open. The code names follow: `version`, `newVersion`, a `replaced` state.
- **Line categories are Labor, Materials and Other.** Labor is the default again (December 13). A Labor or Time row in Settings › Documents lets a business call it Time; it switches at once, syncs, and is never a setup step or prompted anywhere (TERM-10 to TERM-15, screens 35j and 14f). It is a display word only: one stored category, and finished PDFs keep the word they were finalized with. Other is for fees, rentals, trip charges and disposal, charged Each or Flat and starting on Flat.
- **Line items:**
  - + Another Line keeps the category and charge-by.
  - Units are written hr, days, ea, ft and sq ft, with no singular forms, and "day(s)" where no number is shown.
  - Deleting a line shows a "Line deleted · Undo" message.
  - Amounts are capped at 999,999,999.99.
  - One line sheet for new and existing lines (December 16): Delete, Duplicate and + Another Line along the bottom; no Done, Cancel or Add Line.
- **Add line item** is a full-width pale blue button (option B).
- **Describe the job:**
  - **Rewritten on December 13 (Requirements 1.24, section 12; Technical Design 1.24).** The standalone Describe the job requirements and design, and the ten decisions the owner made, are merged into the main documents; `Requirements/Describe the job merge record.md` shows where each item went. The three standalone Claude Docs and the problems page are superseded.
  - The app's own reader runs on every device and is the main reader: a small trained word-labelling model plus our number reader and line builder (VOICE-12, VOICE-90). Apple's model is only a checked second opinion (VOICE-06, VOICE-64, VOICE-65). No rules-only reader is planned for release; a rule labeller exists as a yardstick and emergency fallback.
  - Every number on a line must be found in the words (VOICE-08). A doubtful number is marked Check this number in ochre and the line stays checked (VOICE-49, screen 20g).
  - iPhone 11 and SE 2nd generation can talk, through the dictation speech engine (VOICE-05).
  - The words live in a device-only file, never in the synced document (VOICE-72, PRIV-03).
  - No working screen mentions Apple Intelligence; its state shows only in Settings, which gained a Voice row and one footer (SET-02, screen 35).
  - Quality bars decide the launch: 85% of lines exactly right, 97% of numbers, no invented prices (VOICE-84). The App Store release always includes Describe the job; testing runs in two waves with voice rounds V0 to V3 (VOICE-87, VOICE-91). The two-wave plan page is in the owner's artifacts; its five small choices (editor bar in core builds, who tests, when voice starts, build label, conditions not dates) were confirmed by the owner on December 13.
  - Every complete line starts checked; a line with a missing value starts unchecked with the problem in red (screen 23, changed in 1.9; redrawn December 13 as a real missing price, with the Apple Intelligence notice removed).
  - Tapping the circle only toggles the line; tapping the row opens it.
  - Check all appears once anything is unchecked.
  - Talk more keeps staged lines and adds new ones below, tinted.
  - Edit redoes only that description's lines.
  - Cancel asks once before discarding staged lines (VOICE-59, screen 20h).
- **Customer and address entry:**
  - "Site address" is now just Address.
  - Address suggestions show the owner's own earlier addresses first, then Apple's MapKit results. The field works offline as plain text. No third parties are involved.
  - Customer names from earlier documents are suggested, filling the phone and email but never the address.
  - Choose from Contacts uses the system picker, needs no permission, and is a trailing button in the name field while it is being typed in (December 16; screen 12b to be redrawn).
  - Phone numbers are formatted as typed, and a malformed email gets a hint.
- **PDF file names** are the number, the version label and the customer: `INV-0042 v2 Rosa Kettering.pdf`. There's no document type, the number alone is used when there's no customer, and accented letters are kept.
- **The documents list uses separate cards** with a 6 pt gap instead of a grouped list with dividers. It still shows at least 5 rows.
- **Description is now LINE-12.** It used to share LINE-11 with the charge-by rule.

### Top five gaps (late December 12, Requirements 1.7)
- **Backup with Only on this iPhone (SYNC-05, EXP-01).** Plain wording: "Deleting the app deletes your documents" on screens 02 and 40. When that mode is chosen, Settings › iCloud adds Your copy: Last export (device-only date, or Never) and Export documents, with a footer noting the iPhone backup includes the documents (screen 40b). No reminder alerts. A restorable backup is deferred, because the iPhone's own backup already covers a lost phone; only deleting the app is unrecoverable.
- **Draft estimates can be invoiced (NEW-04, NEW-05, LIFE-10), revised in 1.10.** Screen 11 lists drafts. Choosing one shows "Finalize and accept this estimate?" (11c); confirming finalizes it as EST-0019, marks it Accepted and opens the invoice draft with Re: EST-0019 and a five-second "EST-0019 finalized and accepted · Undo" (14e). Undo removes the invoice draft, returns the estimate to a draft and skips the number (changed December 18 with Numbering: Undo now frees the number and puts Next Number back). The first version (copy but don't link) was dropped because it left orphaned drafts and no duplicate warning. Also considered: hiding drafts with a View drafts link (page https://claude.ai/artifact/Uwnk2jxL1uhuJaBQF5b63H), auto-finalizing without asking, and a Start invoice item in the draft's ••• menu (owner said no).
- **Already-invoiced estimates (NEW-04, NEW-06).** The picker's status detail names the invoice (Accepted · INV-0042) and choosing it shows an action sheet: Open INV-0042, Start another invoice, Cancel (screen 11b). Blocking was rejected because deposit and phased billing are common. In the sample, INV-0042 comes from Rosa Kettering's EST-0017.
- **Turning tax off (TAX-01).** Drafts drop tax at once with no alert, finished documents keep theirs, lines keep isTaxable. Tax stays off by default; the owner asked and agreed it's right (most sole proprietors don't charge it, and defaulting on would need a rate, against TAX-06). Screen 38's footer says so.
- **No business name (EDIT-06, SEND-10).** Only when there's no name and no logo (a logo can carry the name). The editor shows Add your business name in action blue, never printed (screen 12c); finalizing first asks Finalize EST-0019 without a business name? with Finalize and Add Business Name (screen 25g). Never blocks. Revised December 18: asked only when nothing identifies the sender, and reworded (see "No business name (December 18)").
- **Finalizing with a missing name (SEND-10, December 15, Option B on the canvas "Out Loud Invoicing: finalizing with a missing name").** One question, no message: Finalize EST-0019 without a business name or customer? (or only what is missing), with Finalize (filled) and Add Them First, Add Business Name or Add Customer. A sheet with no Cancel; a swipe down finalizes nothing. Finalize and Don't Mention It Again is gone; Remind If No Customer in Settings still turns the customer question off. A passed date is asked after the name question's Finalize. Asking for the business name once at the first finalize (Option F) is not decided.
- **ID numbers (PROF-02).** License number became an ID numbers group of two rows with editable labels (Lic. and Tax ID by default); footer exactly "Printed under your contact details." Filled numbers print after the phone and email, so the sample PDFs (Lic. 104-2231) did not change. Settled gap 13 too.
- **Comparison page styling.** The owner noticed yellow highlights in the mocks; they were only change markers and were removed. Mocks on comparison pages are rough; canvas boards must match the golden screens. New boards are always built by copying the nearest golden board, never drawn fresh.

### Share beside the main button (late December 12, Requirements 1.19)
- The owner noticed Share looked like it only appeared once an invoice was paid (because Share is the big button only on 31). Share was always available from the top bar and list rows; now it also sits as an outlined button beside Mark paid on unpaid and overdue invoices, and beside Start invoice on estimates and quotes (any state that offers Start invoice, including accepted, 27b).
- The top-bar share button stays. The pair stays as it is while the Finalized card shows (changed December 16). Overdue keeps the word Share. The pair stacks at large text sizes.
- Screens 27, 27b, 27c, 27d, 28, 28b, 29, 30, 31c and 45 updated.

### PDF templates (late December 12, Requirements 1.18)
- **Specified, not just named.** Inter embedded in every template (San Francisco's licence is unclear for shared PDFs); fixed action blue; the type scale and margins drawn on the options page are now Styling 10.1.
- **Header:** address; phone · email · website; ID numbers, in that order, empty items dropped. Title in sentence case. Payment before Notes. Footer is Page X of Y only (no branding; a user footer line and brand color are deferred).
- **Due on receipt** takes the due date's exact place (header, and under Statement's amount). The owner questioned losing the date; the words alone were kept.
- **Long invoices:** a thin one-line header on later pages, logo on page 1 only. **Overdue:** never stamped. **Statement + PAID:** the block stays, under the stamp.
- Screens 04, 24, 24b, 25, 25b–25f, 26, 27, 27b–27d, 28, 28b, 29, 30, 31, 31b–31d, 32, 33, 33b, 34b and 45 now show the license on its own header line; 35b and 35c use the new page renders (board images at `project/assets/template-*.png`).

### Document list order (late December 12, Requirements 1.17)
- **Recent activity, no headings, no sort menu.** What the user did something to last is on top. Moves: create, finalize, Mark paid/unpaid, accepted/declined/open again, Void, finalizing v2, restore, leaving a changed draft's editor. Doesn't move: becoming Overdue or Expired, open, preview, share, empty sync.
- Undo puts the row back. Synced moves animate, never under a finger. Same order in every filter and in search; Owed to you stays oldest due first; overdue isn't pinned. Ties: newer number first. Code sorts by a new lastActivityAt, not modifiedAt (which autosave and sync change).
- The list screens had the Today draft fourth; 05, 05b, 05c, 05d, 05f, 06, 06b, 09, 43, 46 and 46b were reordered to match (05b gets INV-0042 at the top of the scrolled view). Known leftover: on 46 the highlighted row is INV-0042 while the editor shows a Rosa Kettering estimate draft.

### Replace with new version (late December 12, Requirements 1.16)
- **New version is renamed Replace with new version** in every menu (06, 06b, 27c, 29, 31b, and the More button's VoiceOver label on 28 and 28b), because next to Duplicate it read like making a copy. Menus widen to 282 pt so it fits on one line. Duplicate is unchanged.
- Only the action is renamed: v2, Original, Previous versions, Replaced · by v2 and "v2 · Draft" stay. Nothing is replaced until v2 is finalized; with a draft already open, the same item opens it. Estimates and quotes use the same words.
- The LIFE-05 confirmation is now written and drawn (31d): "Replace INV-0041 with a new version?" Code keeps the transition name newVersion.

### Mark unpaid (late December 12, Requirements 1.15)
- **Mark unpaid was required but never drawn or fully defined.** It now leads a paid invoice's More menu (31b) and follows Share in the paid row's long-press menu (06b). Share stays the paid invoice's main button.
- **No confirmation, Undo instead** (31c), matching Mark paid and the fewest-blockers preference. The status is worked out again from the due date (here Overdue · 7 days), Owed to you goes back up, the paid date is cleared (Undo restores it), and the PAID stamp goes.
- Only on the current version of a paid invoice; never void, replaced or draft. Last change wins across devices (SYNC-03). Undo messages are announced to VoiceOver (A11Y-02). "Mark Paid" and "Mark Unpaid" are title-style buttons and menu items (Styling Guidelines 3.3, December 14).

### Paid mark and deleting (late December 12, Requirements 1.14)
- **Deleting finished invoices stays out of 2.0.** Void and Replace with new version cover typos, wrong customers and test invoices; storage is small. Deleting void invoices and archiving settled documents by year are deferred (27.1), with options on their comparison page.
- **Sharing again** was already allowed at any status (SEND-04). Because a re-shared paid invoice still read Amount due, PDF-11 adds a PAID stamp: green, styled like VOID, no date (owner's call), on the in-app page, every share and export. Stored bytes never change; Mark unpaid removes it; replaced versions and thumbnails are never stamped (owner chose neither for thumbnails, matching VOID). Screen 31 updated.

### Part hours and days (late December 12, Requirements 1.13)
Typing decimals already worked (LINE-10, 3 decimals). Added: Describe the job understands half, quarter, three quarters, "and a half" and minutes (45 minutes is 0.75 hr, 20 minutes 0.333 hr), showing (45 min) in Check the lines (20f); quantities drop trailing zeros and never show fractions (1.5 hr, not 1.50 or 1½); and the bar above the number pad offers +¼, +½, +1 for hours or +½, +1 for days while the quantity is being typed (15b). Rejected: chips under the fields and −/+ steppers in the field (they take room on the sheet).

### Estimate or Quote (late December 12, Requirements 1.12)
The owner made the word a user choice. Requirements section 13.1 (TERM-01 to TERM-09) holds the rules; Styling Guidelines 3.2 holds the copy table.
- **Setup:** a required first step, Estimates or quotes? (01b, 01c): no Skip, nothing preselected, Continue disabled until a pick. Setup is now 3 steps (01 is Step 2 of 3 with Back and Skip; 02 is Step 3 of 3). Asked on each new device; latest choice wins.
- **Setting:** Settings › Documents first row, **Estimate or Quote**, title-style like every Settings row (Styling Guidelines 3.3). The choice screen (35h) footer says documents keep the word and number they were "finalized with" (owner's wording). Switching asks once with real counts (35i: Call them quotes? / Call them estimates?), or switches silently when there are no estimates.
- **Rules:** prefix follows (EST or QUO) unless customized; one number sequence across switches (EST-0019 then QUO-0020); finished documents keep their word, number and PDF; drafts follow the new word; versions keep their number and word; Re: shows the number as issued; one filter named by the current word; CSV type column holds each document's own word; only two words; Spanish (Presupuesto or Cotización) later.
- **Golden screens stay in Estimate.** The Quote side is shown on 01c, 05f, 10b, 27d, 35h and 35i. Any new screen should be drawn in Estimate unless it is about the switch.
- **The owner first wrote "inv or quo"** for the prefix; only the estimate prefix changes (EST or QUO). Invoices stay INV.

### Accepted and Declined (late December 12, Requirements 1.11)
The owner asked whether estimate statuses are worth it. The real value is knowing which estimates still need a follow-up (Open and Expired) and taking declined ones off that pile; Accepted mostly sets itself when an invoice is finalized. Four options were weighed: keep as is, move the Mark buttons into the menu, drop manual Accepted for an automatic Invoiced status, or add a Waiting for an answer view. The owner chose the second: Mark accepted and Mark declined now lead the estimate's ••• menu (27c) and stay in the row menu (06), and screen 27 shows only Start invoice. Statuses, Undo, Mark Open again and the automatic Accepted are unchanged. A Waiting for an answer view is a possible later addition.

### Inconsistencies (late December 12, Requirements 1.9)
- **Total labels:** Estimate total and Amount due everywhere. The owner may later want Quote as an alternative term (27.2).
- **Remind if no customer:** stays at the end of Settings › Documents and syncs, so "don't mention it again" on one device applies to all.
- **Replaced:** secondary gray, like Draft and Void.
- **Duplicate numbers (NUM-05):** Reissue with a new number voids the duplicate invoice (or moves a duplicate estimate to Recently Deleted) and opens a copy that takes the next number at finalize; Void · Reissued as INV-0044. A finished document's number never changes. Screen 39c, sample: two INV-0043s (Lena Park and Dana Whitfield). The Styling Guidelines allow Duplicate number in rust after the status word.
- **Settings Company row** subtitle now reads "Logo, address, ID numbers, payment" (screen 35).

### Remaining 17 gaps (late December 12, Requirements 1.8)
The owner picked A for all 17. Notable points:
- **Owed to you (LIST-06):** tapping narrows to unpaid and overdue invoices under Showing 2 unpaid · Show all (05e). Not remembered; no fifth filter.
- **Search (LIST-08):** also lines and notes; a line-only match shows Line: … in the status line (08b, query "screws" finds Rosa's INV-0042 and EST-0017). New Document.primarySearchText sorts primary matches first.
- **Duplicate (NEW-07):** fresh dates, same currency, no version or link, New draft copied from · Undo. The menu names the result (December 17).
- **Editor ••• menu (EDIT-02):** Delete draft only, same as Preview (14c). This differed from the list's original suggestion.
- **Tax on new versions (LIFE-04):** the one exception to "drafts use current tax settings": a version keeps the original's rate, with Use 7% / Remove tax / Add sales tax under the totals, never printed (14d). New Document.taxFromOriginal. The 14d sample is INV-0040 v2 (Ray Okafor): Water heater, 50 gal $800.00 taxable + install $627.00, tax $53.00 at 6.625%, total $1,480.00, matching the list amount.
- **Tax exempt (TAX-03), partial payments (27.1), app lock (PRIV-05, iOS Require Face ID), right-to-left (L10N-03):** not in 2.0, recorded as decisions.
- **Website (PROF-02):** optional, after Email on 36, prints without https://.
- **Describe the job (VOICE-02):** stops at 3:00 with a 30 seconds left line from 2:30 (19c); interruptions stop and open Check the lines with a note (20e). VoiceOver announces new lines only (A11Y-02).
- **iPad (ADAPT-02):** Describe the job and New as centered form sheets (46b, which keeps the line panel dimmed behind), Preview replaces the document pane. Settings is pushed from the document list on every device, not a sheet (owner, December 14, SET-05); other sheets may become pushes later.
- **Shortcuts (ADAPT-04):** ⌘P, ⇧⌘S, ⇧⌘D (Describe the job), ⌘D (Duplicate).
- **Performance:** PERF-08 to PERF-10; no line limit.
- **Share failure (ERR-05):** uses the same bottom action-sheet style as every other golden dialog (28b), not a centered alert.
- **Screen 36** now runs slightly past 844 points (the payment instructions footer is below the fold), as a scrolled grouped list would.

### December 13 review (Requirements 1.27, Technical Design 1.27, Styling Guidelines 0.25)

A review of every document and 76 iPhone light screens listed 87 gaps and inconsistencies, with the launch path (TestFlight, App Store) in view. The owner asked for the suggested fixes to be applied wherever no decision was needed. No golden screen or canvas board was changed.

- **Applied, beyond wording fixes:**
  - **Editor page (TD-08, EDIT-01, ENG-03).** The Technical Design described the editor both as the PDF layout scaled down and as a native page. It now follows the golden screens: a native SwiftUI page sharing DocumentStyle, labels and totals; only Preview and the PDF use PageModel.
  - **Finalizing wins in sync (new SYNC-06).** A finalized document never returns to a draft; of two offline finalizes the earlier stands.
  - **Schema.** Document stores subtotalAmount, taxAmount and totalAmount; CompanyProfile gains remindMissingCustomer.
  - **Plan.** The production CloudKit schema is deployed before the first TestFlight build (DATA-03), with a schema review gate in M2. Milestones are reordered around the two waves: core app, M12 core beta, M7a to M7c voice, M13 release. A release-candidate round was added (VOICE-91), because the App Store build has tester tools compiled out.
  - **Screens over text.** Where a golden screen and the text disagreed on small wording, the text now follows the screen: list row labels (LIST-02, LIST-04), Preview at the bottom of the editor (EDIT-02), typing sheet buttons (VOICE-03, VOICE-04), the summary label on finished documents (section 9.2), the sample estimate's banner and button (SAMPLE-01).
  - **SEND-12.** SEND-11 was used twice; The page on screen is now SEND-12.
- **Owner's decisions (later on December 13; Requirements 1.28, Technical Design 1.28, Styling Guidelines 0.26).** The owner took the suggested answer on all ten open decisions:
  - With no iCloud account, setup has two steps and the iCloud question is asked once when an account first appears (SYNC-05).
  - Documents use Arimo, bundled and embedded, in place of Helvetica Neue, because the licence to embed a system font could not be confirmed (PDF-01). Arimo was my pick of the two candidates; TeX Gyre Heros is the other. About gains Acknowledgements. The bundled files (version 1.33, added in M4) are under the SIL Open Font License 1.1, not Apache 2.0 as first recorded; About must show that licence.
  - The real test set comes from 10 to 20 working owners recording voice memos outside the app, with consent (VOICE-83; `Design/Describe the job real test set plan.md`).
  - The full device matrix is kept: one device of each kind, one of each held on iOS 26 (VOICE-86).
  - About gains Help and support and Share diagnostics (SET-04), and there is a screen for documents that cannot be opened (ERR-06).
  - On iPad, Describe the job and Preview stay at the bottom (VOICE-01). One window on iPad; a second is deferred (27.1). No swipe actions on document rows (LIST-10).
  - A price the speech engine wrote in digits is not marked Check this number for its form alone (VOICE-31), so the sample job's $62.50 on screens 20 to 21 is right as drawn.
  - Free, no purchases, United States only at launch (PLAT-06). First public version 2.0. No extra crash tooling.
- **Dark keyboards (December 13, owner chose option A of three):** the keyboard on dark screens 08, 08b, 15b, 22 and 22b is drawn as iOS draws it, in neutral grays, never in the app's palette. The other options were matching the search bar to the keyboard and a floating search field; the owner chose the plain match. Rule recorded in Styling Guidelines section 4.
- **Screens redrawn (December 13, with the owner's OK):** review items D1 to D5, the TAX-06 footer on 38 and the three new About rows on 35, on the canvas and in `Golden Screens/` (114 pictures). Board 18 on the canvas still carried the old sample names and was corrected to match its picture. New screens added December 13, iPhone light and dark: 01d, 01e and 01f (setup in two steps when there is no iCloud account), 02b (the iCloud question asked later, as a sheet over Documents), 03b (Couldn't open your documents, ERR-06), 05h (PDFs still downloading, ERR-03), 17b (line sheet with the Taxable switch), 21b (no charges found: the words pinned as a card), 21c (Pick up where you left off), 22b (microphone not allowed) and 24c (Preview with sales tax). Where the requirements give no wording, the wording on these screens is a first draft: the two card texts on 21b and 21c, the microphone line on 22b, and Paid · Downloading on 05h. The template thumbnails on 35b and 35c were checked and never showed a Subtotal row.
- **Not applied:** anything that is a product choice, needs something from outside (accounts, people, devices, a designer, a licence check), waits on the M1 spike, or redraws a screen. All are in the owner's list.

---

### Milestones M3 and M4 (December 13, Requirements 1.32 to 1.35, Technical Design 1.34 to 1.36, Styling Guidelines 0.28 and 0.29)

Decisions the owner made while the list and the document page were being built:

- An open estimate reads Open · Valid until (date), never Until. An invoice paid today reads Paid · Today; any other day shows the date.
- The Estimates and Invoices filters show the first-launch white card, with their own words and start button, when nothing is finished yet ("No estimates yet" with New estimate; "No invoices yet" with New invoice). The Drafts filter uses the same card with both start buttons and the sample. Changed December 14 in testing; before that Estimates and Invoices were blank and No drafts was plain text (LIST-11).
- Built differently from the design is fine as long as it is logged in the Technical Design (the as-built notes in sections 7 and 9).
- On the page, the customer and job print as two labelled columns, as on screen 35c; the one-line arrangement on screens 24c and 28 is retired.
- The tax row adds the taxed amount (on $1,400.00) when only part of the subtotal is taxed, and still prints with $0.00 when tax is on and nothing is taxable.
- A draft that cannot be numbered yet reads Draft on its page.
- Arimo stays as the document font; the owner asked whether an easier font would do and kept it once the reason (embedding licences of system fonts) was restated.

Golden screens not yet redrawn for these are listed in Golden Screens/README.md and in Steps still to do.

### Testing changes (December 14, Requirements 1.40 to 1.46, Technical Design 1.40 to 1.46, Styling Guidelines 0.32 to 0.34)

- Settings › About has one Privacy row, which opens the policy on the Driftwood Studios site; the in-app summary is gone.
- The Drafts list no longer says drafts get a number when finalized.
- A sample invoice of the same sample job; Settings reads View sample document and opens it without a start button.
- The Letter and A4 pictures on Paper size choose the size.
- The Settings gear sits in the navigation bar while the list is at its top and goes once the list is scrolled (SET-05); since December 16 nothing takes its place in the bar. Beside Owed to you was tried and sat too low.
- **Top button (LIST-13):** replaced December 16 by the Top bubble (see "Back to top bubble" below). Originally a Top button at the left of the navigation bar, chosen by the owner over a button beside Search, a floating button, an arrow beside the title, a one-time tip, and the status bar tap alone. Screen 05b is waiting to be redrawn with it (boards `S05bListScrolled`, `DarkS05bListScrolled`); until then the requirement wins over the picture.

### Capitalization (December 14, Requirements 1.50, Technical Design 1.48, Styling Guidelines 0.37)

- The app follows Apple's convention: title-style for what you tap or what names a screen (New Invoice, Mark Paid, Add Line Item, Company Name), sentence-style for what you read (messages, hints, status lines, footers, notices, placeholders). It replaces "Use sentence case for titles and actions". The rule, the table and the exceptions are in Styling Guidelines 3.3.
- Documents stay paperwork: the PDF, Preview and thumbnails keep Billed to, Amount due, Valid until. On the editor page the owner chose to title-style the controls and the field labels (Add Line Item, Job Name, Customer Phone, Job Details, Valid Until) and keep the printed labels.
- The recovery screen (ERR-06) shows only Try Again; Share Diagnostics sits in its ••• menu. The owner does not want an action the user feels they must do something with, but support can point to it, because Settings cannot be reached from that screen. Settings › About keeps its Share Diagnostics row.
- String Catalog entries for labels carry a "Title-style" comment, and `TitleStyleTests` (OutLoudDomain tests) checks them and every label written in a view (Technical Design 18.7).
- Labels on the pictures still use the old sentence case (Mark paid, New estimate, Add line item) until they are redrawn. Capitalization moved to Apple's convention on December 14: title-style for what you tap or what names a screen, sentence-style for what you read. Until the redraw, Styling Guidelines section 3.3 wins over the picture for capitalization only.

### Eight open questions (December 15, Requirements 1.51 and 1.52, Technical Design 1.49 and 1.50, Styling Guidelines 0.38 and 0.39)

Decided on the canvas "Out Loud Invoicing: eight open questions". Do not reopen 1 and 2.

- **Taxed lines (1): no change.** The tax row reads Sales tax (6.625%) on $1,400.00 and no line is marked: no T, asterisk or tax column on the document.
- **Duplicate and Replace with New Version (2): no change.** Menus, labels and order stay as they are (NEW-07, LIFE-04).
- **View Sample Document (3): removed from Settings › About.** The sample is reached only from the empty states (SAMPLE-01, SET-04).
- **Acknowledgements (4): kept.** Five checks before submission are in the go live plan, section 4, and in M13.
- **Replace with New Version (5): no question.** Reversed on December 16: it now asks first (see "Undo or ask first" below). The version draft opens with a tint banner above the page (New version of INV-0041. INV-0041 stays Paid until you finalize this one.) ending with Discard, which deletes the draft with New version discarded and Undo (LIFE-05, screen 31d).
- **Delete Draft (6): at once, with Undo.** Draft deleted with Undo; Undo puts the draft back in the list without reopening it. Questions stay for Delete Now and Void. Deleting a finalized estimate kept its question until December 16, when the owner chose Undo for it too (Requirements still undefined, 25; see "Undo or ask first" below).
- **Empty cards (7): one miniature page on every card** (LIST-11).
- **Finalize with a missing name (8):** one question with two buttons, in a sheet (SEND-10, separate handoff). Asked on December 15 why a sheet and not the standard dialog, the owner chose to keep the sheet for now.

### Invoice from an estimate, option F (December 15, Requirements 1.53, Technical Design 1.51, Styling Guidelines 0.40)

Decided on the canvas "Out Loud Invoicing: invoice from an estimate".

- Choose an Estimate shows the estimates you can bill now plus those whose invoice is still a draft; choosing one of the latter reopens that draft and creates nothing.
- Estimates with a finalized invoice sit behind an Already Invoiced button (count and chevron) that opens in place and starts closed every time. Search looks through both groups, with an Already Invoiced heading.
- Two empty states on the white card: No estimates without invoices (with the Already Invoiced button below) and No estimates yet, each with New Estimate and New Blank Invoice.
- No new estimate status: the grouping comes from linked invoices (`PickerPlacement`). Start Invoice on the estimate (NEW-06) is still how to start a second invoice while one is a draft.
- A DisclosureGroup indented the document cards, so the button sits over a native `Section(isExpanded:)`.

### Editor fixes (December 16, Requirements 1.54, Technical Design 1.52, Styling Guidelines 0.41)

Decided on the canvas "Out Loud Invoicing: editor fixes": the owner approved suggestions 1 to 16; 17 (the Done buttons on the Finalized sheet and company profile sheet) is dropped. The Finalized sheet itself was removed later on December 16.

- One line sheet over the page for new and existing lines. Add Line Item adds an empty row and opens the sheet on it; the line is kept when the sheet closes, another row is tapped or + Another Line is tapped; an untouched row goes. The keyboard bar has Next, then + Another Line and Hide Keyboard; quick amounts only in the quantity field.
- Unfinished lines (no description, quantity or price) never block Preview or Finalize. Ochre note on the page, an ochre strip on Preview with Show, one question at Finalize (Finalize EST-0019 with 1 unfinished line? with Finalize and Fix Them First), blanks on the PDF. Red only for an amount too large.
- The new-line tint is drawn inside the row and starts its 2 s hold and 0.8 s fade once the sheet is gone; it was cut off because the list swapped the row background without animating.
- Customer name 16 pt bold with a Contacts button in the field; Job Details shows its filled fields with a capsule, or Add Job Details, and opens into one pale box.
- The detail line for a line with no quantity, Labor · $85.00 per hr, was Claude Code's proposal; the owner confirmed it on December 16. The owner also chose to leave the PDF customer name at 10.5 pt and the line sheet on the iPhone SE as they are for now, and may ask for changes after testing.

### Undo or ask first (December 16, Requirements 1.55, Styling Guidelines 0.42)

Decided in the owner's review "Undo or ask first" (artifact https://claude.ai/artifact/79sy5mJwf17qFaTcedEt7F, with the inventory of every action, draft dialogs and market research). All six recommendations accepted as written.

- **The rule, for every new action too.** Each action that changes something gets one of four treatments: Undo (on screen and fully reversible: act at once, toast with Undo), Explain (reversible, but it makes another document or changes a status later: a standard confirmation whose message says what happens), Warn (no way back: destructive button and "This can't be undone.", only Void Invoice, Delete Now and Reissue with a New Number) or Nothing (the next screen or the control is the way back). Every question's message says what happens, and its buttons name the result, never Yes, OK or Continue. Styling Guidelines 8.1 and Requirements section 9.2 hold the rule and the full list.
- **Replace with New Version asks first** (LIFE-05), reversing December 15: the button doesn't show that the original stays as it is until the new version is finalized, or that it has to be sent again. Start New Version and Cancel; an existing version draft opens with no question. Its message was trimmed later on December 16 (Requirements 1.68): "When you finalize v2, it's Unpaid and needs to be sent to Rosa Kettering again. INV-0041 stays Paid until then." It no longer mentions Previous Versions; the finalize note does. Reworded December 18: the message states facts and never tells the user to send (see "Replace with New Version wording" below).
- **Start Another Invoice** and the declined-estimate question gain a message: the existing invoice's status and stored amount, and that a declined estimate is marked Accepted when the invoice is finalized (NEW-04, NEW-06). The wording lives once in `LifecycleWords`, shared by the document menu and Choose an Estimate.
- **Undo added** to Mark Open Again (LIFE-03), Delete Estimate on a finalized estimate (LIFE-07, closes undefined item 25) and Remove Logo (PROF-05). Undo right after a delete keeps the row's earlier place (LIST-09).
- The toast was covered by sheets, so Remove Logo in the company profile sheet opened from a document (SET-05) had no reachable Undo. The owner chose Claude Code's recommendation: still one toast, now in its own window just above the app (`ToastLayer`), taking touches only on the toast. It shows over every sheet, so later Undo actions inside sheets need nothing extra.

### Print (December 16, Requirements 1.58, Styling Guidelines 0.43)

Decided on the page "Print options" (https://claude.ai/artifact/7ztkuyAMxhGRzNDwwdcaJX), with the market comparison and sketches of every place Print goes. All six recommendations accepted as written.

- **Print lives in the menus** (option B): first in a finished document's More menu, right after Share in a finished row's menu, and in the share sheet as before. No Print button on the document screen, whose button pair stays as it is; Print is never a filled button.
- The Finalized sheet got a plain Print button; both went when the sheet was removed later that day (Finalize flow, below).
- **Drafts never print** (owner, later on December 16, Requirements 1.63). Print Draft in Preview with a gray DRAFT mark was built first and then removed; SEND-14 is retired.
- **Paper matches what Share sends**: the same PDF, with PAID or VOID when that is the state; an earlier version prints its exact stored bytes. One source in code, `ShownPDF`.
- **Under Undo or ask first, Print is Nothing**: no question, no toast. The system print panel is where people choose, and it is never drawn or rebuilt.
- **Command-P prints** a finished document and does nothing on a draft. Shift-Command-P opens Preview from the editor (ADAPT-04).
- **Deferred:** printing several documents at once, Bluetooth receipt printers and a printed signature line.
- iOS reads a menu item by its title, so in menus Print is read as Print (A11Y-02).

### Finalize flow (December 16, Requirements 1.59, Styling Guidelines 0.44)

Decided on the page "Finalize flow" (https://claude.ai/artifact/7MB1CNm4rhyNdiDv417RSr), all three recommendations accepted (1 ok, 2 A, 3 ok).

- **Why:** the Finalized sheet repeated what the card said, and the card's filled Share turned Mark Paid into an outline and back again after sharing, as if the document had changed.
- **The confirmation stays**, with its notes and the unfinished-lines and missing-name sheets.
- **The Finalized sheet is gone** (SEND-08 retired, screen 25b), with its iPad card and its Print button. The finished document opens directly; no pop-up and no toast.
- **The Finalized card has no button** (SEND-09, option A). The screen's buttons never change: one filled, Share outlined beside it. The card goes after a share sheet closes or on leaving, never returns, and stays after printing.

### App-wide edge cases (December 18, Requirements 1.84, Technical Design 1.75, Styling Guidelines 0.65)

Handover: App-wide edge cases, from the page App-wide edge cases and recommended handling (https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). A review of the whole app found 58 edge cases the code did not handle or that could not be confirmed. The review read code and did not run the app, so 15 cases were marked Not checked. The owner asked for the recommended handling to be built and the documents updated ("create the markdown file to hand over to Claude Code to make these updates"). Where the handover and the page differ, the handover wins. Built with tests.

- **Four kinds of case.** Small fixes and changes that needed a design step are built. Cases marked Not checked were tested first and fixed only where the test failed; their results are in Steps still to do, Round 32. Cases the page recommends leaving alone are recorded. Cases about features not built yet (sync, Describe the Job, export) are written into the Technical Design for those milestones; the one exception built now is the editor closing when its draft is gone.
- **Dates are calendar days (DATE-05).** Issue, due, valid until, paid, accepted and declined are days, stored as one number, and never move with the time zone. Stored as moments, a due date read a day early three hours west and the invoice turned Overdue a day early, while the PDF did not change. Today is still the device's day.
- **One calendar for written dates (DATE-06).** Gregorian, with the user's locale for month names and order.
- **Only a failed save offers Try Again (ERR-01).** An action that can no longer be done ends quietly; an Undo that no longer applies says That Undo is no longer available. Before, every error showed Couldn't Save That Change.
- **Paid On… (LIFE-11).** A paid invoice's paid day can be changed, from the issue day through today, with Undo. Mark Paid stays one tap, today.
- **Stored bytes are the record (LIFE-02).** A finished document with no PDF on the device says so and offers no retry; the PDF is never drawn again from its fields.
- **The invoice against its estimate (NEW-05).** When the tax setting changed since the estimate, the invoice draft shows both and offers the estimate's tax; the default stays the current setting. It is built as a line under the totals, like a version draft's, not a banner.
- **Model changes (ENG-07).** From the first tester build, a new schema version with a migration stage, or release notes that state the reset. The six old date columns stay in SchemaV1 until the schema review, so a store from an earlier test build converts once.
- **Left alone, on purpose:** Recently Deleted is emptied by the device's date (LIFE-08, a known limit); Start Invoice from an expired estimate asks nothing; Choose from Contacts takes the mobile or first number and the first email; a force-quit within a second of typing loses that second.
- **Four points for the owner to confirm** (in `Claude outputs/Out Loud Invoicing items waiting for the owner.md`, section 6). They were recommendations he has not spoken to one by one, built as written so he can change them:
  1. **Paid On….** A new menu item and a new requirement. He approved the page's recommendation; the menu's name and where it sits are the handover's.
  2. **A new version prints today's business details,** with a line in the banner saying so. The alternative is to keep the original's details, as it keeps the original's tax.
  3. **The text limits.** The numbers are a starting point, not measured against real documents.
  4. **The storage-full case is only half built.** A save that fails for lack of space names the cause. The page also suggested a Not saved yet mark on the editor page; that is a visible change to the page and is left for him to decide.
- **Also for the owner:** file protection for the store and the shared PDF copies is the system default; and the microphone switched off in iOS Settings in the middle of a description is not covered by Requirements section 12.
- **Golden screens** that would change are listed in Steps still to do, Round 32; none was changed.

### Numbering (December 18, Requirements 1.83, Technical Design 1.74, Styling Guidelines 0.64)

Handover: Numbering, from the page Numbering settings: edge cases and recommendations (https://claude.ai/artifact/KvUH6P1naUag2AzhsAPL8T). The owner reviewed the confusing behavior in Settings › Numbering and approved every recommendation, with one choice in his own words, a soft floor. His reason: "the last thing I want is users getting stuck on this, it's supposed to be ease of generating documents." The page was written before that choice, so where it still describes a hard floor or a finalize warning (R13), the handover wins. Built with tests.

- **Soft floor (NUM-02, NUM-03, NUM-06).** A printed number, prefix and number together, is never issued twice. Apart from that Next Number is free: higher or lower, at any time. Finalizing takes the first unused number at or above Next Number and skips used ones without a question. There is no highest-number rule any more.
- **The one refusal.** A number already used with that prefix is not accepted; it stays in the field and the app offers the next free number (Use 0044). The app never replaces a typed value with another.
- **Edited in a sheet (NUM-07, option C).** Numbering is two read-only rows; a row opens a sheet with Cancel and Save, a live preview, at most one note (Lower than…, Skips…) and one message per field. Nothing is saved until Save, and both fields are written together. It is the one settings screen that does not save when a field is left (SET-01).
- **Prefixes (NUM-04, TERM-04).** Filtered as typed; a prefix of only digits has up to 4; DRAFT, VOID and PAID are not accepted; nor is a prefix the other type uses or has used. A prefix change leaves Next Number alone, and a new prefix can start at 0001. Typing the word's default prefix makes the estimate prefix follow Estimate or Quote again.
- **Removed documents.** Delete Now and the 30-day removal remember the number with the synced settings, so it is never issued again. In sync, Next Number merges by the later change and the remembered numbers by union. A duplicate (NUM-05) is the same type, prefix and number.
- **Undo after Start Invoice from a draft estimate (NEW-04)** frees the estimate's number and puts Next Number back; no gap is left. This reverses 1.10's skipped number.
- **No extra warning at finalize.** Nothing is permanent under the soft floor.
- **Reset Test Data (VOICE-92)** in tester builds only, in Settings › About; never in the App Store build.
- **Not chosen:** a hard floor of any kind, a floor for each prefix, Start Over in the shipping app, an Undo for a plain finalize, a strict mode for VAT countries, documents with no prefix.
- **Two corrections to the page:** a refusal has no warning symbol, because its words carry the meaning; and a swipe down with changes simply keeps the sheet open, because the line sheet has no discard question to copy.
- **For the owner to confirm** (in `Claude outputs/Out Loud Invoicing items waiting for the owner.md`): the sheet's title (Invoice Numbering, not Invoices), the note color (ochre), and Reset Test Data's place and words.
- **Screens 39 and 39b** still show the old fields and the too-low message; the requirements win until they are redrawn (Steps still to do, Round 31).

### Fluid editing, Documents title and search (December 18, Requirements 1.82, Technical Design 1.73, Styling Guidelines 0.63)

Handover: Fluid editing, Documents title and search (canvas https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL). The owner chose one option per topic; all five are built.

- **Done beside Add Another Line (LINE-14, option B).** On a complete line the keyboard bar shows a neutral Done capsule (checkmark and the word) immediately before Add Another Line. It calls the same code as the sheet's checkmark. This reverses the December 17 rule that no bar button reads Done; the bar then had Hide Keyboard too. On a standard iPhone, with Hours focused, Done starts behind the fade after +¼ +½ +1 and is reached by scrolling the helpers; in the other fields it is in view.
- **Documents back at the top (LIST-06, LIST-07, option B).** Large title Documents, owed total back at Title size, title menu kept. Scrolled, the title stays Documents and the subtitle names the filter and what is owed. Reverses the same day's earlier decision (no large title, 40 pt owed total). On a standard iPhone the `documents` fixture now shows four whole rows and most of the fifth at rest (its status line is under the bottom bar); the owner is told, and type was not shrunk.
- **New-line tint (EDIT-10, option B).** Fades from the moment the sheet starts to close, 1.0 s, no hold. Reduce Motion: stays 1 s, then goes.
- **Unfinished lines (EDIT-10, VAL-04, option B).** Ochre outline, fill and note at once when the sheet closes; never blue, never a fade.
- **Search (LIST-08, VIS-04).** The owner's option E (an app-drawn capsule with a hairline Field Edge that opens system search) was built and did not hold up: system search opened at the top of the screen instead of above the keyboard, and the toolbar drew the capsule only at a fixed width. Fallback G shipped: iOS's own field, and a hard bottom scroll edge on the list so Search and New sit on a plain band. No Field Edge color was added.
- **Add Your Business Details (SEND-10).** The owner's words: say "your" business details so they don't confuse it with the job details.
- **App name.** The owner asked for the name as three words wherever it shows as one. It already is: `CFBundleDisplayName` is Out Loud Invoicing. The one-word form is left only in code names the user never sees (the repository and its code folder, the log subsystem).

### Quick amounts and Company's address keyboard (December 18, Requirements 1.81, Technical Design 1.72, Styling Guidelines 0.62)

- **Quick amounts (LINE-03).** +½ and +1 sit over the keyboard for Each, Ft and Sq Ft as well as Days, so Materials and Other lines have them; +¼ is for Hours only; Flat has none. The owner's words: "we'll only have the 1/4 for hours".
- **Company's Address (PROF-02).** Empty, it opens on the numbers keyboard (`.numbersAndPunctuation`), ABC one tap away. Earlier the same day EDIT-05 kept the letter keyboard for Job Details' address, on the belief that iOS has no keyboard that opens on numbers; that one stays on letters: asked again after Company's changed, the owner said "Keep letters".

### UI modernization (December 18, Requirements 1.80, Technical Design 1.71, Styling Guidelines 0.61)

The owner reviewed the Styling Guidelines against Apple's current guidance for iOS 26 and later (Liquid Glass, system bars). The evaluation, with sources and reasoning, is `Claude outputs/Out Loud Invoicing styling guide evaluation.md`; the decisions as handed over are `Claude outputs/Out Loud Invoicing UI modernization handover.md` (where the two differ, the handover wins); the pictures are https://claude.ai/artifact/TPKvK52v9dA3pDUNicGsdn. This round changed documents only. The code, device checks and golden screens are in `Steps still to do`, Round 28.

- **D1 Glass.** Banned in content, required in bars. The old blanket ban on glass is replaced (Styling Guidelines section 11, new VIS-04).
- **D2 iOS comes first.** Where the guide and current iOS disagree about a bar, sheet, menu, alert or the keyboard, iOS wins. Order of authority: iOS, the requirements, the styling guide, the golden screens.
- **D3 Bottom bars.** First decided as option B, the system bottom toolbar for the editor's Describe the Job and Preview and for Preview's Finalize. Built and seen in the simulator the same day, the owner turned it down: "i dont like the eye symbol and i dont like these bottom buttons being smaller", and Describe the Job will need the room. So those buttons stay pinned by the app, full width and at least 52 pt tall, now as the system's glass buttons in a `safeAreaBar` with no background or divider; Preview is the word alone. New on Documents stays a system toolbar item. The 52 pt minimum stays for primary buttons in the content and line-sheet fields.
- **D4 Share.** No change: the outlined Share beside the main action and the small Share in the top bar both stay. "I like the ease of share."
- **D5 Shadows.** The paper shadow on thumbnails, the editor page, the preview page and the Company letterhead is unchanged; only the wording changed, so the rule no longer forbids the shadow iOS draws under its own glass. "The document thumbnails are a killer feature."
- **D6 Color on glass.** The one main action in a bar is tinted action blue with a white label; other labelled glass buttons keep action-blue labels; keyboard helpers stay Ink. This is the app's one departure from iOS's neutral labels on glass.
- **D7 Top-bar icons.** Back, More, Share and the gear take the system's color; the app sets no tint on them (the owner confirmed this on December 18).
- **D8 Describe the Job sheets.** The pinned actions are a bar: Type Instead and Talk More glass with action-blue labels, Done Talking and Add (n) Lines the tinted main action, Cancel the system's cancel button.
- **D9 Keyboard bar.** The color and order rules stay. The ban on shadow is dropped for anything iOS draws. Trying the system's keyboard toolbar for the helpers is a code step, decided after it is seen on a device.
- **D10 Tidy-ups.** Keyboard hex values deleted; "no card inside a card" reworded as don't nest containers by default; the glass accessibility settings in the checklist; button labels fit on one line in place of three words; a clear icon variant; the guide's change history moved to `Design/Out Loud Invoicing Styling Guidelines change history.md`.

**Golden screens still draw bars flat** (the strip and divider behind the editor's and Preview's bottom buttons, the Describe the Job sheets' buttons, blue top-bar icons, a drawn keyboard) until the owner redraws them from a real build in a separate design session. Until then, bars, sheets and the keyboard are drawn as iOS draws them; the golden screens fix their content and wording only.

### Top of Documents and keyboard bars (December 18, Requirements 1.78 and 1.79, Technical Design 1.70, Styling Guidelines 0.60)

Decided on the canvases "The top of Documents" (https://claude.ai/artifact/13V1onnGBEYq9js7YzRE8v, options C and D) and "Keyboard bar buttons" (https://claude.ai/artifact/4KWA2K1rUqjHR3A3T3sdqS, option D), with every suggestion.

- **Documents has no large title (LIST-06, LIST-07).** The bar's small title names the filter (All Documents, Estimates or Quotes, Invoices, Drafts, Unpaid Invoices) and is iOS's own title menu over the same state as the segmented control. At rest the owed total is the largest text (about 40 pt, scaled with Dynamic Type); scrolled, the owed line stays as the subtitle. Why: scrolled, the bar repeated Documents and never said which filter was on, and at rest the biggest thing on screen was a word, not the money owed. Which title shows is `ListFilter.title(owedOnly:)` in OutLoudPersistence; the words are the app's.
- **Keyboard bars (LINE-02, LINE-03, EDIT-16).** Every helper (quick amounts, Next, email domains) is a neutral capsule with ink text, 44 pt, drawn by one `KeyboardHelperStyle` in one scrolling `KeyboardHelperRow` with a trailing fade; Add Another Line is the only filled button. Why: plain words didn't read as buttons and +¼ was under 44 pt, while blue helpers would crowd the one action.

### Keyboards and the line sheet (December 18, Requirements 1.77, Technical Design 1.69, Styling Guidelines 0.58)

Decided on the canvas "Keyboards and the line sheet" (https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j), every recommendation with every suggestion.

- **Email domains (new EDIT-16, option B):** up to four domain buttons on the keyboard's own bar while Customer Email or Company's Email has no @; recent customer domains first (on Company the business's own first), then gmail.com, icloud.com, yahoo.com, outlook.com. The order rule is `EmailDomains` in OutLoudDomain. On the page the bar is attached to the email field itself, because a keyboard item in the editor screen's own toolbar never showed for the page's rows; and the page adds 60 pt of bottom room while the field has the cursor, because keyboard avoidance doesn't count the floating bar.
- **Address before typing (EDIT-05, option C):** the letter keyboard stays; the empty Address shows up to three recent addresses, this customer's last first. The rule is `RecentAddresses` in OutLoudDomain; nothing goes to Apple before typing.
- **Line sheet (LINE-02, option A):** no change. The checkmark stays at the trailing confirm position, on Add Another Line's margin, and Taxable under the price.
- **Company (PROF-02, option C):** the contact group has its labels above the values, and Job Details and Company share `AddressSuggestionCard`.

### Round of six (December 18, Requirements 1.76, Technical Design 1.68, Styling Guidelines 0.57)

Decided on the canvas "Round of six: research and recommendations" (https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv): option C for the order of Invoices Due and Estimates Valid For, and the recommendation with every suggestion for the other five.

- **Duplicate (NEW-07, option C):** For [customer] keeps everything; For a New Customer keeps the job, notes, currency and lines and clears the name, phone, email and address, so the old customer's details never land on someone else's document. One plain item when there is no customer. The rule is `CopiedContent.duplicated(for:)` in OutLoudDomain. Command-D (same customer) is built with it; ADAPT-04 had listed it, but it was not in the app.
- **About (SET-04, option B):** Privacy, Acknowledgements, Help and Support, Share Diagnostics, Version. Help is not first, so people look for answers before writing to support. Nothing more is needed for App Review; don't add rows.
- **Top bubble (LIST-13, option B):** it goes about 1.5 seconds after the list comes to rest, not 3 seconds after the last movement; a finger on the list holds it. The rule is in `TopBubble` (OutLoudDomain); tune the time on a real iPhone.
- **Sales Tax example (new TAX-07, option B):** the two lines it is built from, with taxed or not taxed, so $780 and $500 can be followed.
- **Valid For order (SET-03, option C):** the choice that isn't a number of days first, Custom last, in both lists; Custom stays in the group.
- **Recently Deleted (LIFE-08, option D):** a tap opens a sheet with the page, Restore and Delete Now; Restore is the swipe right, Delete Now alone the swipe left, and Restore shows EST-0017 restored with Show.

### Running total in the line sheet (December 18, Requirements 1.75, Technical Design 1.67, Styling Guidelines 0.56)

Decided on the canvas "Line sheet: line count and running total" (https://claude.ai/artifact/P4oxEMcSGNB77e7z9jNM88): option C, with every suggestion. The line sheet shows the document total (Estimate total $680.00) in secondary text under the line amount, live as the user types, with the keyboard up or down; hidden while the open line is the only line. It reads the page band's own `EditorModel.totals`, so the two never disagree. Why: the sheet covers the page's total band, so the user couldn't see the total while pricing a line. Rejected: the old summary strip (B) and a line count (D).

### No business name (December 18, Requirements 1.74, Technical Design 1.66, Styling Guidelines 0.55)

Decided on the options page "No business name: when to ask and what to call it" (https://claude.ai/artifact/SGn6WxC6um9psMwwLoT4Qy): 1 B and 2 B, with every suggestion.

- **The rule:** the sender is identified when the profile has a business name, a logo, an address, a phone number or an email. Finalize asks about the business only when none is present, and the editor's Add Your Business Name placeholder follows the same rule, so they agree. In code it is `SenderIdentity` in OutLoudDomain.
- **What doesn't count:** a website alone, ID numbers alone, payment instructions. They rarely say who you are.
- **Why the question stays for an empty header:** it exists to stop an anonymous document. Before, it asked at every finalize for anyone billing under their own name with only contact details, and since Don't Mention It Again went (December 15) the only way out was typing a name.
- **Wording:** Finalize EST-0019 without your business details? with Finalize and Add Business Details; Finalize EST-0019 without your business details or a customer? with Finalize and Add Them First. The customer-only question is unchanged.
- **The name field** on Company is Business Name, with the hint Or your own name; the screen stays Company and the Settings row Company Profile. The Settings row still reads Add Your Business Name with no name and no logo, whatever the contact details, since that is where a name is added.
- **Setup isn't built yet** (PROF-06): when it is, its name field takes the same label and hint (Steps still to do, Round 23).

### Unfinished lines (December 18, Requirements 1.73, Styling Guidelines 0.54)

Decided on the options page "Unfinished line bubbles: outline or not" (https://claude.ai/artifact/FohMTJC9wusVzsCb13G4iH), option C (not C+).

- **The decision:** an unfinished line (VAL-04) on the editor page gets a 1.5 pt ochre outline (`Palette.due`) and the pale ochre fill (`Palette.dueFill`) on its rounded row, with its ochre note as before. Behavior doesn't change: nothing blocks, and there is no alert, sound or icon.
- **The owner's reason:** a price of 0 is a price and is never noted, so a blank really is unfinished, and a line with blanks has no value on a document that is sent.
- **Which wins:** too large (red), then open (blue), then the ochre note, then the plain hairline. The blue tint draws over the ochre fill. Check this number (VOICE-49) gets the same outline and fill: ochre words on a line always come with them. In code, `LineRowLook` (OutLoudDomain) makes the choice from one "noted" input, whichever note it is.
- **Dark mode:** the editor page forces light colors, so the ochre and red show their light values on the white page in dark mode too; no paper-only colors were needed.
- **Known trade-off, accepted by the owner:** ochre #7A5410 and red #B42318 are almost the same lightness (1.03:1), so for people with red-green colour blindness an unfinished line and a too-large line look alike in outline and fill. The words under each still differ (Needs a price, This amount is too large). Check with a colour-blind tester or iOS Color Filters in M11 (Steps still to do, Round 22).

### Replace with New Version wording (December 18, Requirements 1.72, Styling Guidelines 0.53)

Decided on the options page "Replace with New Version: wording" (https://claude.ai/artifact/M2cDRHy713ZerYMna7e1Re), option C with suggestions. The old message told people to send the new version, which the app can't know (it does not record sending, SEND-06), fell back to "your customer" with no customer, and its "until then" was unclear.

- **The rule:** messages state what happens and what stays the same; they never tell people what to do with their own business (no "need to", "needs to", "make sure", "remember to", "don't forget"). Styling Guidelines section 3; `Scripts/lint.sh` checks the String Catalog and the app's string literals.
- **One message per state**, never naming the customer, in the same order: the original and when it changes, what v2 starts as, copies already shared.
  - Paid: INV-0041 stays Paid until you finalize v2. v2 then starts as Unpaid. Any copy you've already shared stays as it was.
  - Accepted: EST-0018 stays Accepted until you finalize v2. v2 then starts as Open. Any copy you've already shared stays as it was.
  - Declined: EST-0018 stays Declined until you finalize v2. v2 then starts as Open. Any copy you've already shared stays as it was.
  - Any other status: INV-0042 stays as it is until you finalize v2. Any copy you've already shared stays as it was.
- Unchanged: the title and buttons, the editor banner, the finalize note, the Finalized card (Ready to send is a state) and Start Another Invoice's message.
- `NewVersionQuestion` lost its customer name: only this message read it.

### Editor fixes 2 (December 17, Requirements 1.71, Technical Design 1.64, Styling Guidelines 0.52)

Decided on the canvas "Estimate editor: fixes and ideas" (https://claude.ai/artifact/1mGJEEv6Vn94xnFDZZrR1c); the owner approved all five recommendations.

1. **Line sheet, any order, visibly saved.** People type the rate first as often as the hours, so Next goes to the next empty field, wrapping round. A status line under the label says Updates the estimate as you type, then On the estimate once the line is complete, because people weren't sure the line was kept without a Done. Add Another Line (renamed from + Another Line) is filled once the line is complete, in whichever field has focus. A checkmark after the amount replaces Hide Keyboard and closes the line in one tap, keyboard and all (changed from a two-step checkmark after the owner tried it, December 17). One test of a complete line, in OutLoudDomain, serves the Needs… note, the status line, Next and Add Another Line, so they can't disagree (LINE-02, LINE-07, LINE-08, VAL-04).
2. **Sheet height.** The sheet rests at its content's height, so dragging it up no longer shows blank space; full height only when the content needs it (LINE-01).
3. **Page fields.** No Done bar over the keyboard: a checkmark in the top bar, return, a tap on the page or a scroll ends editing (EDIT-02 to EDIT-05, EDIT-12). The phone field's own Done bar went too.
4. **Company header.** The name and details run the full page width under the logo row, so long names and emails wrap far less; a contact line never starts with a bar (EDIT-06). Editor page only.
5. **Rounded line rows.** Each line on the editor page is a rounded row with a hairline, so it reads as something you can pick up (EDIT-07). An approved exception to No card inside a card. Reorder is still the system's.

Decided after building (owner, December 17): the status line shows only for the first three completed lines on a device, because once learned it repeats what the filled checkmark and Add Another Line already say, and its row is room the fields need on a small screen.

Chosen while building, for the owner to confirm: the status line on its own full-width row under the label and amount, because beside a large amount it wrapped to two lines; on a narrow keyboard bar beside the quick amounts, Add Another Line drops its plus. The Sales Tax settings screen still has a Done bar over the keyboard: the owner decides whether it loses it too. Numbering no longer has one (December 18): its fields are in the numbering sheet, which has Cancel and Save and no Done bar (NUM-07).

### M8 questions (December 17, Requirements 1.70, Technical Design 1.63, Styling Guidelines 0.51)

Decided on the page "M8 questions: preview, tax ID wording, settings entry, duplicate, download" (https://claude.ai/artifact/FSc1aSD9KbknEz7Hn9VPNA). The mockups were drawn before the answers: where they differ, the Requirements win.

1. **Preview from Company (1B).** The top of Company is the header as it prints, live; a tap opens the full page (PROF-07). It is a crop of the real page, so it can't drift from the PDF.
2. **Tax ID wording (2C only).** A note when an ID number is shaped like a Social Security number (PROF-02). **The rewording was declined:** ID Numbers, its footer, the contact footer, the Settings line and the setup note stay as they were.
3. **Settings button (3D).** The gear stays. The logo and business name are Settings' first row (SET-05). A logo in the corner would read as a signed-in account, which the app doesn't have.
4. **Pinch to zoom (4B).** The words are gone; double-tap zooms (SEND-12). A one-time tip is kept in reserve for TestFlight.
5. **Duplicate (5B).** Duplicate as New Invoice, and "New draft copied from INV-0042". No question, paid or not (NEW-07). This replaces the December 15 "no change".
6. **The editor's More menu (6C).** Preview and Delete Draft; no Duplicate there (EDIT-02).
7. **Download (7B).** Save to Files beside Print, in the menus only (SEND-15).

Chosen while building, for the owner to confirm: the two estimate and sample lines under the Company page, and double-tap going to twice actual size where the page already fits at actual size (iPad).

### New version messages (December 16, Requirements 1.68, Styling Guidelines 0.50)

Decided on the page "Replace with New Version: every message" (https://claude.ai/artifact/TmvTnVnUDfWDbR7eYYFfh8), all five recommendations accepted.

- **Each message has one job.** The confirmation says what will change (status reset, send again); the banner says where you are; the finalize note says what happens now, and is the one place that says the original goes to Previous Versions.
- **One phrase:** "stays as it is"; "stays as sent" is retired. Banner and finalize note are unchanged.
- **The earlier-version note names printing**, since replaced versions offer Print.
- Screens 31d and 34b are out of date until redrawn (Steps still to do, Round 18).

### Draft rows (December 16, Requirements 1.64, Styling Guidelines 0.48)

Decided on the page "Draft rows: share icon" (https://claude.ai/artifact/4p7Z7wdfWi1UxZ3hWo2mqU), all four recommendations accepted (1 A, 2 A, 3 ok, 4 ok).

- **Why:** an icon must do what it shows. The share icon on a draft never shared (a draft has no number or PDF): it opened the editor, waited, then pushed Preview, and the owner saw the editor flash past.
- **What changed:** draft rows have no share icon; its 44-point room stays empty so amounts line up. Finalize in a draft's row menu goes to Preview with no wait and the editor beneath it. Drafts are never sent or printed, only previewed.
- **Accepted:** on iPhone the editor still shows for about a tenth of a second inside the slide (SwiftUI cannot push into the detail column in the same update that selects it). The owner accepted it on December 16.

### Back to top bubble (December 16, Requirements 1.61, Styling Guidelines 0.45)

Decided on the page "Back to top bubble" (https://claude.ai/artifact/Pg9QyoLHd8mgq96ZA5ybMz), all three recommendations accepted (1 B, 2 A, 3 ok).

- **Why:** the bar's Top was out of thumb reach and sat there whether or not anyone wanted it. The owner saw a back-to-top bubble in Spotify's episode lists that shows only when you scroll back up.
- **What changed:** Top left the navigation bar. A small native glass bubble (arrow.up and Top in action blue) sits centered above Search and New. The gear rule is unchanged, so the bar's leading side is empty while scrolled.
- **Rules in brief:** it shows as soon as the person begins scrolling back up past the header (about 16 points, lowered from 40 after the owner tried it; the bounce at the end of the list doesn't count), and goes on scrolling down, at the top, on a tap or after about 3 seconds of rest. It fades and never slides. The Undo message wins the spot, and it hides under the keyboard and other screens. With VoiceOver it shows whenever the header is folded. The rules live in `TopBubble` (OutLoudDomain), with unit tests.

### Sign-in, Android and Teams (December 16, Requirements 1.56)

Decided on the pages "Sign-in options" (https://claude.ai/artifact/9JWnq4bDAyY8SLjxQCM7xB) and "Teams options" (https://claude.ai/artifact/CbJaNxXADhjMhNJC2VhtAt). No code changes.

- **No sign-in in 2.0**, as built. Sync, backup and any future price all work through the person's Apple Account and iCloud. Apple's guideline 5.1.1(v) favors no login for an app with no account-based features, and "no account to create" is a lead message in the Go Live plan. Public wording says what is true today and never promises there will never be an account; the privacy policy draft now reads "You don't sign up or sign in."
- **If a later feature needs a server** (a cross-platform team workspace, card payments, customer links), sign-in is optional, Sign in with Apple first, and only for that feature (Requirements 27.1).
- **Android**, if built: a separate app with its own storage, Google's backup and Play Store pricing; documents move by export and import only.
- **Teams: on hold.** Routes in order if resumed: crew seats through Apple Group Purchases (no server; needs a subscription price), Send to the Boss by document file, a shared iPhone and iPad workspace through iCloud sharing, and only for a real market of Android crews a server with sign-in. Storage cost was checked and is small; the real costs of a server are security, uptime, support and a privacy-label change for the whole app.

## 4. How the owner likes to work

- **Show options before applying anything.** Mock options on a separate page (not the canvas), let the owner pick, then apply. Don't change documents or screens first.
- **List every affected screen before a shared change**, and wait for an OK.
- **Raise conflicts; don't guess.** When a screen and a document disagree, ask which side changes. Then update everything together: the canvas board, the golden PNG (same file name), the Markdown docs, and CLAUDE.md if a rule changed.
- **Answer the owner's numbered questions point by point.** The owner replies "1 ok, 2 B, 3 ok with suggestion". Apply only what was approved. If something wasn't answered (for example a bookkeeping fix), ask before doing it.
- **Keep screen numbers stable.** New screens get a letter suffix (05b, 20c).
- **Keep replies short.** Say what changed (screens, documents) and what is still open.
- **Everything goes into the requirements.** The owner wants every decision captured comprehensively, with acceptance checks and a change-history line.
- **Start fresh sessions** for new rounds of work; long sessions get heavy.

---

## 5. The design canvas

The canvas (https://claude.ai/artifact/7T9MW4xcC8HCBLGuRUZT7k, titled "Out Loud Invoicing design canvas") is a Claude Design artifact. It holds every screen as an editable board, and the golden PNGs are renders of these boards.

### How it is laid out

- **Top half: exploration history.** Everything above the "Every screen" title at about y = 8,900 is history: early editor options, color directions, color guides, the first golden screens, the Feel board, the thumbnail grid and add-line options. Blue "Moved to Every screen below" stickies mark boards that moved down. Don't treat this area as current.
  - The Feel board (`MoodBoard.dc.html`) and the color tokens board (`S00Tokens.dc.html`) are still used as references.
- **Bottom half: "Every screen".** The current golden screens, one row per section, each with a title sticky at the left and a note sticky after the main screens:

| Row (y) | Section | Screens |
| --- | --- | --- |
| 10,226 | Getting started | 01–04, then 01b, 01c, 01d, 01e, 01f, 02b, 03b |
| 11,320 | Documents list | 05, 05b, 06–09, 05c, 05d, 05e, 08b, 05f, 06b, 05h |
| 12,414 | Creating and editing | 10–18, then 16b, 16c, 12b, 11b, 12c, 14c, 14d, 11c, 14e, 10b, 15b, 14f, 17b |
| 13,508 | Describe the job | 19–23, then 19b, 20b, 20c, 20d, 19c, 20e, 20f, 19d, 19e, 19f, 20g, 20h, 20i, 21b, 21c, 22b |
| 14,602 | Preview and send | 24–26, then 24b, 25b–25g, 24c |
| 15,696 | Finished documents | 27–34, then 33b, 34b, 27b, 28b, 27c, 27d, 31b, 31c, 31d |
| 16,790 | Settings | 35–42, then 37b, 35b–35g, 41b–41e, 39b, 40b, 39c, 35h, 35i, 35j |
| 18,600 | Dark mode and iPad | 43–46, then 46b |

- **Screens with letters sit after the row's note sticky,** in the order they were added. Boards are spaced 470 points apart horizontally, are 844 tall (35 is 1,560; 46 is 1,180 × 820), with a 40-point corner radius.
- **iOS system screens** (26 Share sheet, 41b Save to Files) draw Apple's UI for context only. A blue sticky under each says not to rebuild them.

### Files inside the artifact

- `project/canvas.json` holds the layout: each board's position, size and title, plus the sticky notes. Always read it fresh before adding or moving boards.
- `project/<Name>.dc.html` is one board per screen. Board file names are historical and don't match screen numbers (for example `S15fConfirmRevisionPaid.dc.html` is screen 25f). Use this mapping:

| Screen | Board file | Screen | Board file |
| --- | --- | --- | --- |
| 01 | S01SetupCompany | 24 | S14Preview |
| 02 | S02SetupICloud | 24b | S14bPreviewMenu |
| 03 | S03ListEmpty | 25 | S15FinalizeConfirm |
| 04 | S04SampleEstimate | 25b (retired December 16) | S15bFinalizedSheet |
| 05 | GoldenThumbList | 25c (to redraw, no button on the card) | S15cShareCard |
| 05b (to redraw: Top bubble, no bar Top) | S05bListScrolled | 25d | S15dConfirmNoCustomer |
| 05c | GoldenThumbList2Currencies | 25e | S15eConfirmDatePassed |
| 05d | GoldenThumbList2CurrenciesOpen | 25f | S15fConfirmRevisionPaid |
| 06 | S05ListRowMenu | 26 | S16ShareSheet |
| 07 | S06ListDrafts | 27 | S17EstimateOpen |
| 08 | S07ListSearchEmpty | 27b | S17bEstimateAccepted |
| 09 | S08ListMarkedPaid | 28 | Golden4Invoice |
| 10 | S09NewSheet | 29 | S18InvoiceUnpaidMenu |
| 11 | S10ChooseEstimate | 30 | S19InvoiceOverdue |
| 12 | S11EditorEmpty | 31 | S20InvoicePaid |
| 12b | S11bCustomerSuggestions | 32 | S21InvoiceVoid |
| 13 | S12EditorJobDetails | 33 | S22VoidConfirm |
| 14 | Golden2Editor | 33b | S22bVoidConfirmPaid |
| 14b | S12bEditorDatePicker | 34 | S23PreviousVersions |
| 15 | AddLineB | 34b | S23bPreviousVersionOpen |
| 16 | AddLineB2 | 35 | S26Settings |
| 16b | AddLineOtherFlat | 35b–35g | S26b–S26g (template picker, preview, invoices due, estimates valid, currency, paper size) |
| 16c | AddLineOtherEach | 36 | S27CompanyProfile |
| 17 | Golden3LineSheet | 37, 37b | S28LogoCropper, S28bLogoCropperWide |
| 18 | S13Validation | 38 | S29TaxSettings |
| 19 | Voice1Listening | 39, 39b | S30Numbering, S30bNumberingTooLow |
| 19b | Voice1bListeningLong | 40 | S31ICloud |
| 20 | Voice2Review | 41, 41b–41e | S32Export, S32b–S32e |
| 20b | Voice2bReviewLong | 42 | S33RecentlyDeleted |
| 20c | Voice1cTalkMore | 43 | S34ListDark |
| 20d | Voice2cReviewMore | 44 | S35EditorDark |
| 21 | Voice3Added | 45 | S36InvoiceDark |
| 22 | S24VoiceTyping | 46 | S37IPad |
| 23 | S25VoiceBasicReader | 11b | S10bChooseEstimateInvoiced |
| 12c | S11cEditorNoBusiness | 25g | S15gConfirmNoBusiness |
| 40b | S31bICloudDeviceOnly | 05e | S05eListOwed |
| 08b | S07bListSearchLine | 14c | Golden2bEditorMenu |
| 14d | Golden2cEditorVersionTax | 19c | Voice1dListeningLimit |
| 20e | Voice2dReviewInterrupted | 28b | Golden4bInvoiceShareFailed |
| 46b | S37bIPadVoice | 39c | S30cDuplicateReissue |
| 11c | S10cChooseEstimateDraft | 14e | Golden2dInvoiceFromDraft |
| 27c | S17cEstimateMenu | 01b | S00bSetupTerm |
| 01c | S00cSetupTermQuote | 35h | S26hEstimateOrQuote |
| 35i | S26iTermSwitch | 05f | S05fListQuotes |
| 10b | S09bNewSheetQuotes | 27d | S17dQuoteOpen |
| 15b | AddLineBKeypad | 20f | Voice2eReviewParts |
| 06b | S05gListRowMenuPaid | 31b | S20bInvoicePaidMenu |
| 31c | S20cInvoiceMarkedUnpaid | 31d | S20dReplaceConfirmPaid |
| 01d | S00dSetupTermTwoStep | 01e | S00eSetupTermQuoteTwoStep |
| 01f | S01bSetupCompanyTwoStep | 02b | S02bICloudAskedLater |
| 03b | S03bStoreError | 05h | S05hListDownloading |
| 17b | Golden3bLineSheetTaxable | 24c | S14cPreviewTax |
| 21b | Voice3bNoCharges | 21c | Voice3cPickUp |
| 22b | S24bVoiceMicOff | | |

### How a board is built

- Each board is `<x-dc>` with a `<helmet>` style block, the screen's HTML, and a `data-dc-script` class whose `renderVals()` supplies data for `{{...}}` values and `<sc-for>` loops. Most boards are plain static HTML; list boards and some voice boards use `renderVals`.
- Fonts are the system font. Colors are the Coastal Deep tokens (navy #0B2033, action blue #1B5D8C, tint #E0EAF3, background #EEF2F6).

### How to change a screen

1. Read the board and `canvas.json` with `read_file`, passing `paths`. The owner sometimes edits the canvas by hand, so always start from the current version.
2. Render the board as it is with `tools/canvas/render_board.py` and compare it with the golden PNG. Every check so far has been pixel-identical.
3. Edit, render and look.
4. Publish with `publish_files`, `mode: "patch"`, `base_version` = the version you read. Add new boards to `canvas.json` (position, size, title, and the `order` list).
5. Write the PNG over the golden file in `Golden Screens/` (iPhone, iPad and iPhone Duo, each with Light mode and Dark mode; see its README), and update the docs.

### Shared parts and the screens they touch

Check these before changing any shared part:
- **List header (Owed to you):** 03, 05, 05b, 05c, 05d, 05e, 06–09, 08b, 43, 46.
- **Document row and card:** 05, 05b, 05c, 05d, 05e, 06, 07, 08b, 09, 11, 11b, 34, 42, 43, 46.
- **Editor page and the Add line item button:** 12, 12b, 12c, 13, 14c, 14d, 14, 14b, 18, 21, 22, 44, 46.
- **Line sheet fields, categories and actions:** 15, 16, 16b, 16c, 17, 18, 46.
- **Finalize confirmation:** 25, 25d, 25e, 25f, 25g, 25h (25h to be drawn).
- **Golden Screens folder (reorganized December 13):** moved out of Design to the top level, split into iPhone, iPad and iPhone Duo, each with Light mode and Dark mode. iPhone light is the complete reference set (112 files). iPhone dark (113) is a first pass made by swapping colors. iPad (18 per mode) and iPhone Duo (24 per mode: 16 open and held wide, 6 folded, 2 open and held tall) hold only the screens whose layout differs, composed from the iPhone designs; the folder README lists the rules and the rough spots. All of them are also on the canvas as boards, below the light set: an iPhone dark section in the same layout (boards named `Dark<board>`), then iPad light, iPad dark, iPhone Duo light and iPhone Duo dark (boards named `IPad<board>`, `IPadDark<board>`, `Duo<board>`, `DuoDark<board>`, `DuoFolded<board>`, `DuoFoldedDark<board>`, `DuoTall<board>`, `DuoTallDark<board>`). These boards are generated from the light iPhone boards, so after changing a light board, regenerate its dark and wide-screen boards and pictures.
- **iPhone Duo (December 13):** the docs now follow Apple's two iPhone Duo guides. Build with the iOS 27 SDK or later (PLAT-02). Folded is compact width with the system's side bar; open is regular width both ways; half folded and Split View are covered (ADAPT-01 to ADAPT-03). New ADAPT-05: layout depends only on size classes and safe areas, standard containers only, every toolbar button has a symbol and a title, and the system wins over a picture. The iPhone Duo screens were drawn from Apple's text without its diagrams or a device, with estimated sizes; redraw them from a real build in M10.
- **New Describe the job screens (December 13):** 19d getting voice ready, 19e hard to hear, 19f nothing heard, 20g Check this number, 20h discard question, 20i Send this description (test builds only). Screen 23 is renamed `23 Describe the job - missing value`. Screen 35 (Settings) gained the Voice row and footer, in every device folder. A dark-mode fix made the What you said text readable on screens 20 to 20i.
- **Labor or Time screens (December 13):** every screen that names the first category now reads Labor (line sheets, editors, Check the lines, sales tax, Settings, the Compact template thumbnail, and their dark, iPad and iPhone Duo versions). New: 35j Labor or Time (board S26jLaborOrTime) and 14f Estimate editor with Time chosen (board Golden2eEditorTime). Screen 15 is renamed `15 New line item - labor`. Golden screens stay in Labor; draw Time only on a screen about the setting.
- **Page on screen (December 13):** every screen that shows a PDF now draws a true page: paper proportions, scaled as one piece, fitted to the width up to actual size, centered (SEND-12; it was numbered SEND-11 until Requirements 1.27). Redrawn: 04, 24 to 34b and 45 on iPhone, light and dark, and all iPad and iPhone Duo screens. The editor page is capped at the page's width on wide screens (EDIT-01). In the boards, the page is a 350 by 453 card inside a `data-page-fit` wrapper with a CSS scale; the iPad and iPhone Duo generators rescale it for the pane.
- **Document row cards (fixed December 13):** screens 05, 05c, 05d, 05e, 05f, 08b, 10, 10b and 39c still drew rows as a flat list with dividers; they now use separate white cards with a 6 pt gap, as LIST-02 and Styling Guidelines 4.1 already said. Every screen with document rows now matches.
- **Document look (changed December 13):** PDFs, previews, thumbnails and the editor page are plain black on white in Arimo (first Helvetica Neue, replaced later the same day) with a Stone (#ECEAE6) total band, bold normal-case labels and vertical bars. The blue chambray rule and pale blue band are retired, because the owner felt the old pages looked AI-generated. That open item is closed: Arimo is bundled. The three comparison pages (looks, Plain business with blue, colours) are separate artifacts.
- **PDF page header with the Brindle Falls logo:** 04, 24–33, 45; also the profile on 36 and the cropper on 37 and 37b.
- **Dark mode keeps the document page white,** because it's what the customer receives.

---

## 6. Golden screens

- 309 PNGs in `Golden Screens/` (iPhone, iPad and iPhone Duo, each with Light mode and Dark mode; see its README), named `<number> <title>.png`. The names use only letters, digits, spaces, dots and hyphens.
- **Sample business:** Brindle Falls Woodworks, 65 Millrace Ln, Brindle Falls, IA 51734, Lic. 104-2231, (515) 555-0163, hello@brindlefalls.example. All sample names, addresses, phone numbers and websites are invented: Brindle Falls, IA 51734 is not a real town or ZIP code, 555-01xx numbers are reserved for fiction, and .example domains are reserved for examples. Replaced Cedar Line Carpentry and Morgan Ruiz on December 13 because the old address and town could be real. Other customers listed here are first names plus surnames with no addresses; Hollis Property is generic.
- **Sample customers:** Rosa Kettering (INV-0042, $820, Unpaid; v2 at $880 on 34), Pat Lindqvist (INV-0039, $640, Overdue), Dana Whitfield (EST-0018, $4,310, Open; Accepted on 27b), José Ortega (EST-0019 draft, $2,950), Hollis Property (INV-0041, $1,265.50, Paid), Ray Okafor (INV-0040, $1,480, Paid).

---

## 7. Open items

1. **The undefined requirements list** (`Requirements/Requirements still undefined.md` and the Claude Doc). All 24 gaps are decided. Inconsistencies 1 to 6 are fixed; 7 (Word copies) was done on December 13; 8 (screen 23) is fixed by changing VOICE-03.
2. **Subtotal on PDF screens.** Subtotal and Tax now show only when tax applies (EDIT-11, PDF-03). The PDFs on 04, 24–33 and 45 and the template images on 35b and 35c still show Subtotal. Update them with the template design work.
3. **Screen 23:** done. The owner chose to change VOICE-03 to match the screen.
4. **Screen 09 title:** decided, keep it as it is.
5. **No screen shows an invoice's due date being picked** (DATE-02). Add one if wanted.
6. **Change history:** done. Both documents run to 1.8 (1.6 is the earlier December 12 work).
7. **Rebuild the Word copies** whenever the Markdown changes (`tools/docx/`). Last rebuilt December 13, after the 1.28 edits (Requirements 1.28, Technical Design 1.28, Styling Guidelines 0.26).
8. **The owner's list from the December 13 review** (`Claude outputs/Out Loud Invoicing items waiting for the owner.md`): decisions, outside tasks and screen redraws.
9. **Golden screens show the old capitals.** Labels on the pictures still use the old sentence case (Mark paid, New estimate, Add line item) until they are redrawn. Capitalization moved to Apple's convention on December 14: title-style for what you tap or what names a screen, sentence-style for what you read. Until the redraw, Styling Guidelines section 3.3 wins over the picture for capitalization only. Listed for redraw in the owner's list and Steps still to do.

## 8. Deferred on purpose

- App icon and logo mark.
- Monetization and payments, including partial payments.
- Teams (on hold December 16) and Android (separate app if built); see Requirements 27.1.
- A Mark paid button on list rows.
- Spanish (after 2.0).
- Old canvas boards above "Every screen" are history; don't update them.
