## 28. Decision log

| Decision | Outcome |
| --- | --- |
| PDF templates | Classic (columns), Compact (detail line, one-row header) and Statement (Amount due and due date at the top); chosen from the template comparison page |
| Logo shapes | Square and 3:1 Wide, printed at the same 36 pt height (PROF-04) |
| Centered letterhead header | Not offered in any template; headers keep the logo at the left or in a compact row |
| PDF typeface | Arimo, bundled with the app and embedded in every PDF, decided December 13 in place of Helvetica Neue (chosen in 1.21; Inter before that), because the licence to embed a system font in shared PDFs could not be confirmed. Arimo is open-licensed (SIL Open Font License 1.1 for the bundled version 1.33; it was first recorded here as Apache 2.0, the licence of earlier releases) and keeps the plain business look. TeX Gyre Heros was the other candidate; changing later means a new TemplateSpec value and new snapshots. San Francisco was not used for the same licence reason |
| PDF accent and footer | No accent color: black with a Stone (#ECEAE6) total band; Page X of Y only, no app branding; user color and footer line deferred (27.1) |
| Overdue mark on PDFs | None; the page stays as sent |
| Print | In the finished document's More menu and row menu and in the share sheet (not on the Finalized sheet, removed the same day); never on a draft (Print Draft removed later that day, SEND-14 retired); the same PDF as Share; Command-P prints (owner, December 16; Print options page, https://claude.ai/artifact/7ztkuyAMxhGRzNDwwdcaJX; SEND-07) |
| Sharing replaced versions | Allowed from Previous Versions; the exact stored PDF, never stamped (LIFE-09) |
| Rebuild or refactor v1 | Rebuild; keep money math, frozen PDFs, accessibility habits |
| Home screen | Thumbnail document list with search and filters is home |
| Paid tracking | In: Mark Paid and Mark Unpaid, Unpaid and Overdue status, Owed to you |
| Styling | Quiet status text instead of pills; Describe the Job label; Stone total band on documents; sample job; external style guide partly adopted (Styling Guidelines 0.4) |
| New flow | One New sheet: New Estimate, New Invoice, Invoice from an Estimate |
| Estimate acceptance | Marked by the user, or automatically when an invoice made from the estimate is finalized (LIFE-10); accepted and declined estimates never expire |
| Finalize and share | Finalize with one confirmation, then the finished document with a Finalized card (no button) at the top; no Finalized sheet and no pop-up; the share sheet never opens on its own (owner, December 16, Finalize flow page, https://claude.ai/artifact/7MB1CNm4rhyNdiDv417RSr; SEND-02, SEND-09) |
| Back to the top | A small Top bubble above Search and New that appears only when scrolling back up, replacing the bar's Top button (owner, December 16, Back to top bubble page, https://claude.ai/artifact/Pg9QyoLHd8mgq96ZA5ybMz; LIST-13) |
| Draft rows | No share icon, its space kept so amounts align; Finalize from the row slides straight to Preview (owner, December 16, Draft rows page, https://claude.ai/artifact/4p7Z7wdfWi1UxZ3hWo2mqU; LIST-10, SEND-01) |
| Editor | Page shaped like the PDF; editing in a sheet |
| Versions | A finalized document changes only through a new version: same number, labeled v2, v3; the first is the Original; earlier versions read Replaced |
| Line categories | Labor, Materials, Other. Labor is the default word; a business can choose Time in Settings › Documents, and the app never prompts for it (TERM-10 to TERM-15). Decided December 13, replacing the earlier rename to Time |
| Line model | Units replace flat and unit modes; categories Labor, Materials, Other; charge-by choices follow the category, and labor adds Days |
| Adding lines | One line sheet over the page for new and existing lines: Add Line Item adds an empty row and opens the sheet on it; nothing has to be tapped to keep a line and there is no Cancel; Add Another Line; an untouched row is dropped (owner, December 16, replacing the full-height New Line Item sheet; reworked December 17, Editor fixes below) |
| Unfinished lines | A line missing its description, quantity or price never blocks Preview or Finalize; ochre note, Preview strip, one question at Finalize, printed with blanks and counted as 0; red only for amounts too large (owner, December 16) |
| Voice flow | Live text with highlighted values and lines building while talking; Check the Lines, where each line shows how it was read; Undo after adding |
| Thumbnails | Adobe Scan style mini pages drawn from the real document, list layout (not grid), status line under the job |
| Job fields | Customer name visible; job details collapsed and optional |
| Palette | Coastal Deep (navy-forward Chambray Coastal), custom status colors |
| Tax | Optional, off by default, one rate, taxable per line |
| Due dates | Field with default terms; drives Overdue |
| Deposits | In Notes for now |
| Numbering | EST-0001 and INV-0001, assigned at finalize, starting number setting |
| Voice | Review step kept; the app's own trained reader on every device, the Apple model as a checked second opinion, no cloud |
| iCloud sync | Automatic by default per Apple guidance; one-time choice at first launch; changeable in Settings without restart |
| Devices | iPhone, iPad and iPhone Duo |
| Markets | US first, built for Spanish later |
| Profile | Phone, email, two ID Numbers with editable labels (Lic. and Tax ID by default), payment instructions; logo cropper; templates |
| Estimates | Accepted, Declined, valid-until |
| Changing finalized documents | Replace with New Version: same number, v2, v3 labels (the action was called New version until 1.16) |
| Deleting | Void for finalized invoices; Recently Deleted for 30 days |
| Not in 2.0 | Sent status, line autocomplete, discounts, photos |
| Export | Folder of PDFs plus CSV saved to Files; Share as zip for sending |
| Analytics | None; Apple crash reports only |
| Monetization | Deferred |
| Backup with Only on this device | Plain warning, device backup noted, Last export in Settings; restorable backup deferred (SYNC-05) |
| Invoicing from drafts and invoiced estimates | A draft estimate asks once, then is finalized and accepted when the invoice draft is made, with Undo; the picker (option F, December 15) lists estimates you can bill and those with an invoice draft, which reopens that draft; estimates already invoiced sit behind a collapsible Already Invoiced button and ask with Open or Start Another Invoice; empty states for nothing to invoice and no estimates (NEW-04) |
| Turning tax off | Removes tax from drafts at once with no alert; finished documents keep theirs; tax stays off by default (TAX-01) |
| No business name | Add Your Business Name placeholder in the editor and a finalize question, only when nothing identifies the sender; never blocks (EDIT-06, SEND-10) |
| ID Numbers | Two rows with editable labels replace the contractor license number (PROF-02) |
| Duplicate numbers | Reissue with a new number: void the duplicate and finalize a copy; never renumber a finished document (NUM-05) |
| Deleting finished invoices | Not in 2.0: Void and Replace with New Version cover typos, wrong customers and test invoices; storage is small (PERF-07); void deletion and yearly archive deferred (27.1) |
| Estimate or Quote | A required first setup step and a Settings row named Estimate or Quote; the prefix follows (EST or QUO) unless customized; one number sequence; finished documents keep their word; drafts follow; two words only (TERM) |
| Owed to you | Tapping it shows only unpaid and overdue invoices; no fifth filter (LIST-06) |
| Search | Also matches line descriptions and notes, and says what matched (LIST-08) |
| Duplicate | A fresh draft dated today with default end date; no version or link (NEW-07) |
| Tax on new versions | Keeps the original's rate, with an offer to use the current setting (LIFE-04) |
| Tax-exempt customers | Per line; no exemption switch in 2.0 (TAX-03) |
| Partial payments | Deferred; Mark Paid means paid in full (27.1) |
| Describe the job limits | 3 minutes with a 30-second countdown; interruptions stop and keep the words (VOICE-02) |
| Describe the job: main reader (December 13) | The app's own reader on every device; the Apple model only as a checked second opinion where it measures better (VOICE-06, VOICE-65) |
| Describe the job: how the reader is built | A trained word-labelling model from the first voice round; a rule labeller only as yardstick and emergency fallback (VOICE-90) |
| Describe the job: training and grading | Generated examples train it; at least 200 real descriptions grade it (VOICE-83) |
| Send This Description | In TestFlight builds only, opt-in each time (VOICE-88) |
| Older iPhones (11, SE 2nd generation) | They can talk, using the dictation speech engine (VOICE-05) |
| Doubtful numbers | Marked Check this number; the line stays checked (VOICE-49) |
| When the Apple model's lines differ | Basic reader's lines at once; replaced in one step within about 5 seconds if they pass the checks and the user has touched nothing (VOICE-64) |
| Discounts, deposits, customer and notes said aloud | Lines only in 2.0; discounts and deposits kept as unchecked description lines (VOICE-44) |
| The words on the device | A device-only file, never synced (VOICE-72) |
| Describe the job quality bars | Adopted as proposed; not yet measured (VOICE-84, VOICE-85, VOICE-16) |
| Release | One App Store launch with Describe the job included, after two waves of TestFlight testing (VOICE-91) |
| Two-wave testing details (confirmed December 13) | Preview stays in place in core builds with the left side empty; internal testers first, then 5 to 15 outside users; voice goes to internal testers first while outside testers stay on core builds; test builds show Core test or Full test beside the version; phases end on conditions, not dates (VOICE-87, VOICE-89, VOICE-91) |
| App lock | None in 2.0; iOS Require Face ID (PRIV-05) |
| iPad sheets | Centered form sheets; Preview replaces the document pane (ADAPT-02) |
| Right-to-left | Not in 2.0; layouts use leading and trailing (L10N-03) |
| Finalizing and sync (December 13 review) | Finalizing wins over edits and later finalizes from another device, as void does (SYNC-06) |
| Editor page and the PDF | The editor is its own native page with the same content and totals; only the preview and the PDF share a layout (EDIT-01, ENG-03) |
| Release candidate | The App Store build goes to testers for a week first, and that exact build is submitted (VOICE-91) |
| Production CloudKit schema | Deployed before the first TestFlight build, so the model is final by then (DATA-03) |
| No iCloud account at first launch | Two setup steps; the iCloud question is asked once when an account first becomes available (SYNC-05) |
| Real test set | Voice memos of real jobs from 10 to 20 working owners, recorded outside the app with consent, plus tester reports (VOICE-83) |
| Test devices | One device of each kind in 12.1 is obtained and one of each is held on iOS 26 (VOICE-86) |
| Support in the app | Help and Support, Share Diagnostics and Acknowledgements in About; a screen when the documents cannot be opened (SET-04, ERR-06) |
| Describe the job on iPad | At the bottom of the document pane beside Preview, as on iPhone (VOICE-01) |
| Windows on iPad | One window in 2.0; a second window deferred (27.1) |
| Swipe actions on document rows | None in 2.0 (LIST-10) |
| Prices written in digits by the speech engine | Not marked Check this number for their form alone (VOICE-31) |
| Price and countries | Free, no purchases; United States only at launch (PLAT-06) |
| First public version number | 2.0 |
| Crash tooling | TestFlight and Apple's opt-in reports only; nothing added in 2.0 |
| Sign-in and accounts | None in 2.0: individuals use the device and their own iCloud; a later server feature may add optional Sign in with Apple for that feature only (December 16, https://claude.ai/artifact/9JWnq4bDAyY8SLjxQCM7xB) |
| Teams | On hold (December 16); routes and recommended order recorded in 27.1 and on https://claude.ai/artifact/CbJaNxXADhjMhNJC2VhtAt |
| Android | Not in 2.0; if built, a separate app with its own storage, pricing and no sign-in (December 16) |
| Recently Deleted and currency (December 17) | One row per deletion, and Restore refuses a version draft whose original can't take one, saying why; the PDF shows the currency code when a document's currency isn't the Currency setting (not the device region); a duplicate keeps its original's currency (Settings edge cases page, https://claude.ai/artifact/DjfVGx1fU4DM1hi2Fq2uJ2) |
| New version messages | Each message has one job (confirmation: what changes; banner: where you are; finalize note: what happens now); the confirmation drops the Previous Versions sentence; "stays as it is" is the one phrase (owner, December 16, Replace with New Version: every message page, https://claude.ai/artifact/TmvTnVnUDfWDbR7eYYFfh8) |
| M8 questions (December 17) | A live letterhead and full page on Company (PROF-07); a Social Security note and no rewording of ID Numbers, its footer, the Settings line or the setup note (PROF-02); the gear stays and the business leads Settings (SET-05); double-tap to zoom and no zoom words (SEND-12); Duplicate as New Invoice with no question (NEW-07); Preview, not Duplicate, in the editor's More menu (EDIT-02); Save to Files in the menus, with no download button (SEND-15) (M8 questions page, https://claude.ai/artifact/FSc1aSD9KbknEz7Hn9VPNA) |
| Editor fixes (December 17) | All five recommendations on the canvas Estimate editor: fixes and ideas (https://claude.ai/artifact/1mGJEEv6Vn94xnFDZZrR1c): the line sheet's fields in any order, with Next to the next empty field, a status line (Updates the estimate as you type, then On the estimate), a filled Add Another Line once the line is complete, and a checkmark in place of Hide Keyboard (LINE-02, LINE-07, LINE-08); the sheet rests at its content height (LINE-01); no Done bar over the keyboard for page fields, a top-bar checkmark instead (EDIT-02 to EDIT-05, EDIT-12); the company name and details at the full page width (EDIT-06); each line a rounded row on the editor page (EDIT-07, EDIT-08). Not built: an explicit Add sheet, folded company details, flat rows with a darker handle, a compact sheet with menus |
| Running total in the line sheet (December 18) | Option C, the total under the line amount (LINE-02); rejected the old summary strip (B) and a line count (D) (https://claude.ai/artifact/P4oxEMcSGNB77e7z9jNM88) |
| Duplicate for the same customer or a new one (December 18) | Option C: Duplicate as New Invoice offers For [customer] and For a New Customer, which keeps the job and lines and clears the customer's name, phone, email and address (NEW-07; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv) |
| Order of Settings › About (December 18) | Option B: Privacy, Acknowledgements, Help and Support, Share Diagnostics, Version; nothing more is needed for App Review (SET-04; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv) |
| Top bubble timing (December 18) | Option B: it leaves about 1.5 seconds after the list comes to rest, and a finger on the list holds it (LIST-13; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv) |
| Sales Tax example (December 18) | Option B: the example shows its labor and materials lines, taxed or not taxed (new TAX-07; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv) |
| Order of Invoices Due and Estimates Valid For (December 18) | Option C: the choice that isn't a number of days first and Custom last in both; no separate group for Custom (option B) (SET-03; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv) |
| Recently Deleted (December 18) | Option D: a tap opens a sheet with Restore and Delete Now; Restore is the swipe right, Delete Now alone the swipe left (LIFE-08; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv) |
| Email domain buttons (December 18) | Option B: up to four domain buttons over the keyboard on Customer Email and Company's Email until an @ is typed, recent domains first (new EDIT-16; https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j) |
| Address entry before typing (December 18) | Option C: keep the letter keyboard; the empty Address shows up to three recent addresses, this customer's last first (EDIT-05, PRIV-01; https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j) |
| Line sheet checkmark and Taxable (December 18) | Option A: no change; the checkmark stays at the trailing confirm position, aligned with Add Another Line, and Taxable under the price (LINE-02; https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j) |
| Company contact fields (December 18) | Option C: labels above full-width values like Job Details, and one address suggestion card for Company and Job Details (PROF-02, EDIT-05; https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j) |
| Top of Documents (December 18; the large title and the owed size were reversed the same day, see Documents back at the top) | Options C and D: no large title; the bar's inline title names the filter and is a native title menu, and at rest the owed total leads as the largest text. Rejected: hiding the filter in a smaller bar (B) and pinning the filter control (E) (LIST-06, LIST-07; https://claude.ai/artifact/13V1onnGBEYq9js7YzRE8v) |
| Keyboard bar buttons (December 18) | Option D: every helper (quick amounts, Next, email domains) is a neutral capsule; Add Another Line is the one filled button. Rejected: plain text (A), outlined (B), tinted (C) and all filled (E) (LINE-02, LINE-03, EDIT-16; https://claude.ai/artifact/4KWA2K1rUqjHR3A3T3sdqS) |
| Glass (D1, December 18) | Banned in content and required in bars; replaces the old blanket ban on glass (new VIS-04, PLAT-05; Styling Guidelines section 11; https://claude.ai/artifact/TPKvK52v9dA3pDUNicGsdn) |
| iOS comes first (D2, December 18) | Where the styling guide and current iOS disagree about a bar, sheet, menu, alert or the keyboard, iOS wins. Order of authority: iOS, the requirements, the styling guide, the golden screens (Styling Guidelines section 1) |
| Bottom bars (D3, December 18) | The editor's Describe the Job and Preview, and Preview's Finalize, are glass buttons in a bar the app pins, with no background or divider; Preview and Finalize are full width and at least 52 pt tall, and Preview has no symbol. Option B, the system bottom toolbar, was built and seen the same day and turned down: the buttons were too small and left no room for Describe the Job. New on Documents stays in the system toolbar, where the 52 pt minimum does not apply (EDIT-01, VOICE-01, SEND-02) |
| Share on a finished document (D4, December 18) | No change: the outlined Share beside the main action and the small Share in the top bar both stay (SEND-04) |
| Shadows (D5, December 18) | The paper shadow on thumbnails, the editor page, the preview page and the Company letterhead is unchanged; the rule now covers only shadows the app draws, not the one iOS draws under its glass (Styling Guidelines section 11) |
| Color on glass (D6, December 18) | The one main action in a bar is tinted action blue with a white label; other labelled buttons on glass keep action-blue labels; keyboard helpers stay Ink (Styling Guidelines 5.1) |
| Top-bar icons (D7, December 18) | Back, More, Share and the gear take the system's color; the app sets no tint on them (Styling Guidelines 5.1) |
| Describe the Job sheet buttons (D8, December 18) | The pinned actions are a bar: Type Instead and Talk More are glass buttons with action-blue labels, Done Talking and Add (n) Lines the tinted main action, and Cancel the system's cancel button (Styling Guidelines 4.5) |
| Keyboard bar and glass (D9, December 18) | The color and order rules stay; the ban on shadow is dropped for anything iOS draws; trying the system's keyboard toolbar for the helpers is decided after it is seen on a device (Styling Guidelines 4.4.1) |
| Styling guide tidy-ups (D10, December 18) | Keyboard hex values deleted; no card inside a card reworded as don't nest containers by default; the glass accessibility settings added to the checklist (A11Y-03); button labels fit on one line in place of three words; clear icon variant (VIS-03); the guide's change history moved to its own file |
| Quick amounts for counted units (December 18) | +½ and +1 for Each, Ft and Sq Ft as for Days, on Materials and Other lines; +¼ stays with Hours only; none with Flat (LINE-03) |
| Company address keyboard (December 18) | An empty Address on Company opens on the numbers keyboard, with ABC one tap away; Job Details' address keeps the letter keyboard and its recent addresses (PROF-02, EDIT-05) |
| Done beside Add Another Line (December 18) | Option B: on a complete line the keyboard bar shows a neutral Done capsule immediately before Add Another Line; it does what the sheet's checkmark does. Reverses the December 17 rule that no bar button reads Done (LINE-14, LINE-02; https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL) |
| Documents back at the top (December 18) | Option B: the system large title Documents returns and the owed total goes back to its 1.70 size; scrolled, the title stays Documents with the title menu, and the subtitle names the filter and what is owed. Reverses 1.78's removal of the large title and its 40 pt owed total; 1.78's title menu stays (LIST-06, LIST-07; https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL) |
| New-line tint fades as the sheet closes (December 18) | Option B: the fade starts when the sheet starts to close and takes about 1 second, with no hold; with Reduce Motion the tint stays 1 second and goes (EDIT-10; https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL) |
| Unfinished lines go straight to ochre (December 18) | Option B: a line unfinished when the sheet closes shows its ochre outline, fill and note at once, with no blue tint and no fade (EDIT-10, VAL-04; https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL) |
| Documents search edge (December 18) | Option E, the app-drawn capsule with a hairline Field Edge, was built and turned down: system search opened at the top of the screen, not above the keyboard, and the toolbar showed the capsule only at a fixed width. Fallback G shipped: iOS's own field on a hard bottom scroll edge; no Field Edge color (LIST-08, VIS-04; https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL) |
| Add Your Business Details (December 18) | The finalize question's button says your, so it is not taken for Job Details (SEND-10) |
| Numbering: soft floor, edit sheet (December 18) | A printed number is never issued twice; apart from that Next Number is free, higher or lower, and finalizing skips used numbers. The owner's reason: "the last thing I want is users getting stuck on this, it's supposed to be ease of generating documents." Numbering is edited in a sheet with Cancel and Save (option C). Not chosen: a hard floor of any kind, a floor for each prefix, Start Over in the shipping app, an Undo for a plain finalize, a strict mode for VAT countries, documents with no prefix (NUM-02 to NUM-07, TERM-04, SET-01, NEW-04, VOICE-92; https://claude.ai/artifact/KvUH6P1naUag2AzhsAPL8T) |
| App-wide edge cases (December 18) | The recommended handling for the 58 cases on the page is built or recorded. Cases the page marks Not checked were tested first and fixed only where the test failed; cases about features not built yet (sync, Describe the Job, export) are written into the Technical Design for their milestones. Built: document dates as calendar days, written in the Gregorian calendar; Paid On…; text limits and clean-up at save; only a failed save offers Try Again; a finished document with no PDF says so; the small recovery screen; the notes on an invoice draft about its estimate's tax and newer version; the date note at finalize; search by several words, number forms, phone digits and totals; the rule for model changes from the first tester build. Four points wait for the owner's word: the name and place of Paid On…, a new version printing today's business details, the limits' numbers, and a Not saved yet mark on the editor page, which is not built (DATE-05, DATE-06, LIFE-11, VAL-05, ENG-07 and the requirements amended in 1.84; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj) |
| Start Invoice from an expired estimate (December 18) | Asks nothing, by design; a declined estimate asks (NEW-04, NEW-06; App-wide edge cases, case D6) |
| Choose from Contacts (December 18) | Takes the mobile number, or the first number when there is no mobile, and the first email. Left as it is (EDIT-03; App-wide edge cases, case E7) |
| Finalize without a customer (December 19) | Finalize and Don't Ask Again is a third button on the customer-only question; it finalizes and turns Remind If No Customer off at the tap, then says Won't ask again. Change it in Settings › Documents. Not on the business details or both-missing questions (SEND-10, SET-03; board A · Button on the sheet; https://claude.ai/artifact/Mxx12R6PNyixoFRs353vc7) |
| Address and customer suggestions (December 19) | Separate bubbles with no heading: pale blue with a clock for the user's own documents, white with a hairline for Apple's; the typed part of the street bold; four on the page, three where four don't fit above the keyboard; customer-name suggestions are bubbles too. Replaces the December 18 suggestion card (EDIT-03, EDIT-05, PROF-02; board B · Bubbles; https://claude.ai/artifact/1KhrV9Hq4KsjyRkvB7nuGp) |
| Editor Address keyboard (December 19) | Opens on numbers while empty, as Company's does; never changes under the cursor. Reverses the December 18 letter keyboard (EDIT-05) |
| Done on the keyboard bar (December 19) | At the far left when Done and Add Another Line are the only two on the bar; after the quick amounts when there are some (LINE-14) |
| Paid On… range (December 19) | Any day up to today, days before the invoice's date included; only a day after today is refused. Replaces the limit to the issue day (LIFE-11) |
