# Out Loud Invoicing Product Requirements

_Version 2.0 · iPhone, iPad and iPhone Duo_

- **Document version:** 1.84 (draft)
- **Date:** December 18, 2026
- **Status:** Draft for review
- **Replaces:** Blue Collar Billing requirements baseline 1.0 and design guide 1.0
- **Companion documents:** Out Loud Invoicing Technical Design v2; Out Loud Invoicing Styling Guidelines; v1 code review (Claude Doc titled “BenchSeat v1 code review”); the design canvas
- **Source of truth:** This Markdown file. The .docx next to it is a review copy.
- **Change history:** 1.1: iCloud sync follows Apple guidance (SYNC-01, SYNC-05, PROF-06); Coastal Deep palette (VIS-01). 1.2: quiet status line (LIST-02, LIST-04, LIST-05), Describe the job (VOICE-01), empty states (LIST-11), templates and line table (PDF-01, PDF-04), new SAMPLE-01, PDF-09, PDF-10. 1.3: Adobe Scan style thumbnails and list row layout (LIST-02, LIST-03, LIST-04); New line item sheet (EDIT-09, new EDIT-15); charge-by choices per category and labor Days (LINE-02 to LINE-04, LINE-07, LINE-08, new LINE-11); Describe the job redesign (VOICE-02 to VOICE-04, VOICE-14, new VOICE-17 to VOICE-19). 1.4: SAMPLE-01 allows an example number on the sample; category named Materials; LINE-02 actions corrected. LIST-05: Mark Paid from the row menu and invoice screen; row button deferred. LIST-05: Undo message after Mark paid. LIST-06: header shows the count line and folds into the bar on scroll. LIST-06: No invoices yet vs All invoices paid. DATE-02, DATE-04: per-document date picker on the page. VOICE-18 retired; VOICE-03 asks no questions. 1.5: DATE-01: the document date is fixed metadata, not editable; the valid-until and due dates are the editable dates. DATE-02, DATE-04: calendar footer shows the default as 30 days (your default) and becomes Reset to 30 days once the user picks another date. DATE-02, DATE-04: a date still following the default is worked out again at finalize; a picked date is kept (new endDatePickedByUser). VOICE-03: What you said card caps at about five lines with Show all. DATE-01, DATE-02, DATE-04: a draft shows today's date and dates following the default from today, matching the preview. VOICE-02: live text keeps the oldest words at the top, capped at about six lines with Show all. VOICE-19, PRIV-03: transcript kept in memory only while Undo shows; Undo reopens Check the lines. New SET-02: Describe the job status rows and footers. Section 14: Data group moved after Documents. LIFE-04: revision drafts; new LIFE-09: Previous versions; sharing superseded versions decided (removed from 27.2). PROF-04: Square and Wide print at the same 36 pt height; the company name always prints; cropper opens fitted, Fit button, no pinch needed, transparent fill, JPEG/PNG/HEIC/PDF. PROF-05: Change logo menu with Remove; no placeholder when there is no logo. ERR-04: unsupported formats. Logo background removal deferred (27.1). PDF-01: third template is Statement; Template picker in Settings with full-size preview; one template for all documents; template removed from the profile screen (PROF-01); previews use the latest finalized invoice, then estimate, then the sample job; row tap opens the preview, Use selects; previews follow paper size. EDIT-11, PDF-03: Subtotal and Tax only when tax applies. MONEY-03: currency set from region at first launch, no Automatic. New SET-03: document default screens. PDF-02: no Automatic paper size; set from region at first launch (Letter list of 12 countries). Net wording removed (DATE-02). DATE-02: due date changeable on drafts and revision drafts only. LIFE-06: void is final and wins sync conflicts, paid-invoice wording, revision draft discarded, estimate reusable (NEW-04). EXP-01: Save to Files writes a folder; Share as zip is secondary; range by issue date, what is included, empty state, file names and collisions, progress and failure. EXP-02: row set and order. NUM-02 to NUM-04: next-number input, in-place explanation (39b), prefix rules; new NUM-06: highest number used, gaps, sync. Superseded versions: Share and Duplicate only (9.2, LIFE-09, screen 34b); only the current version can be revised (LIFE-04); deleting a revised estimate moves its whole chain (LIFE-07); voiding marks only the current version (LIFE-06). Section 14: Contact support removed from About. MONEY-03: currency fixed per document at creation, kept by conversions and revisions, code shown on PDFs when not the region's; EDIT price field honors zero-decimal currencies; NEW-05 copies currency; SAMPLE-01 uses current currency. LIST-06: Owed to you per currency, main currency rule, +n currency expands in place (option A). LIST-02: amount moves under the name when both do not fit. 1.6: Rebrand to Out Loud Invoicing (short name Out Loud): positioning rewritten (2.1 to 2.3), PLAT-04 display name; all names, examples and export folder names updated. Finalize and share split: SEND-02 is Finalize only; new SEND-08 Finalized sheet, SEND-09 share card, SEND-10 confirmation notes (no customer, passed date, revision), SEND-11 Back goes to Documents; SET-03 Remind if no customer switch (screen 35); LIFE-05: a finalized revision of an accepted or declined estimate starts as Open; SEND-10 zero-total note; SEND-01 preview redraws on a synced change and closes the confirmation; SEND-02 finalize failure alert; SEND-08 iPad presentation; SAMPLE-01 no Finalize; A11Y-02 VoiceOver starts on the Finalized heading and the share card; LIFE-03: Undo after Mark Accepted or Declined, today's date only, Mark Open again in the More menu, accepted and declined never expire, later change wins (screen 27b); new LIFE-10: finalizing an invoice marks its estimate Accepted; NEW-04: declined estimates ask before invoicing; LINE-11: Other described, screens 16b and 16c; category naming added to 27.2; Description renumbered LINE-12 (it shared LINE-11); EDIT-07 unit abbreviations; EDIT-08, LINE-09 Line deleted · Undo; LINE-07 Add + another keeps category and charge-by; new LINE-13 Duplicate a line (screens 17, 18, 46); LINE-10 amount limit; Labor renamed Time everywhere (LINE-02, LINE-04, LINE-11, EDIT-07, TAX, VOICE, data model; screens 14 to 22, 38, 44, 46); category-name open item closed; EDIT-09: Add line item is a full-width tinted button (screens 12 to 14b, 18, 21, 22, 44, 46); LIST-02: document rows are separate cards with a small gap (screens 05 to 09, 11, 34, 42, 43, 46); LIFE-09: v2 in Replaced · by v2 is tappable and returns to the current version (screen 34b); Revision renamed version everywhere: Rev 2 is now v2, the first version has no label (Original), Revise is now New version, Superseded is now Replaced (Replaced · by v2 on date); screens 25, 25d to 25f, 06, 28, 29, 34, 34b; SEND-05: no type in file names, number alone without a customer, accented letters kept; VOICE-03: Talk more keeps staged lines and adds new ones below, tinted (screens 20c, 20d); edits redo only that description; lines start checked, Needs a price, circle-only toggle, dimmed left-out lines, Check all, Add lines disabled when none checked; EDIT-03 customer name suggestions fill phone and email (not address), with Choose from Contacts first (screen 12b); EDIT-04 phone formatting and Check this email; Site address renamed Address everywhere (screens 12, 13); EDIT-05 suggests the user's earlier addresses first, then Apple's; works offline without suggestions from Apple; Preview More menu is Delete draft only and row-menu Finalize opens Preview (SEND-01); screens 24b and 25b to 25f. 1.7: SYNC-05: Only on this iPhone warns that deleting the app deletes documents (screens 02, 40) and, when chosen, Settings shows Last export with Export documents and notes the device backup (new screen 40b); EXP-01 records the last export date on the device; a restorable backup is deferred (27.1). NEW-04, NEW-05, LIFE-10: a draft estimate can be invoiced but is not linked (no Re: line, never marked Accepted). NEW-04, NEW-06: an estimate with an invoice that is not void shows the invoice in the picker and asks first, with Open INV-0042 or Start another invoice (screen 11, new screen 11b). TAX-01: turning tax off removes it from drafts at once with no confirmation, finished documents keep theirs, and lines keep their Taxable setting (screen 38). EDIT-06, SEND-10, PROF-06: with no company name and no logo, the page shows Add your business name (never printed) and the finalize confirmation adds a note with Add business name (new screens 12c, 25g). PROF-02, PDF-03, data model: the contractor license number is replaced by two ID numbers with editable labels, defaulting to Lic. and Tax ID (screen 36). 1.8: LIST-06, LIST-07: tapping Owed to you shows only unpaid and overdue invoices with Showing 3 unpaid · Show all (new screen 05e). LIST-08, PERF-03: search also matches line descriptions and notes, and says what matched (new screen 08b). NEW-07: a duplicate is a fresh draft (today's date, default end date, same currency, no version or link) with Copied from · Undo. EDIT-02: the editor's More menu is Delete draft only (new screen 14c). TAX-03: tax-exempt customers handled per line; no exemption switch in 2.0. LIFE-04, TAX-05, TAX-01: a new version keeps its original's tax rate and label, with an offer to use the current setting (new screen 14d). 27.1: partial payments deferred. PROF-02, PDF-03, data model: optional website. VOICE-02, VOICE-13: listening stops at 3 minutes with a 30-second countdown (new screen 19c), and an interruption stops listening and opens Check the lines with the words kept (new screen 20e). A11Y-02: VoiceOver announces each new line once while listening, never live words. New PRIV-05: no app lock in 2.0; iOS Require Face ID is pointed to. ADAPT-02: iPad presentation of Describe the job, the New sheet, Preview and Settings (new screen 46b). ADAPT-04: Command-P, Shift-Command-S, Shift-Command-D and Command-D. New PERF-08 to PERF-10 for long documents. L10N-03: right-to-left not supported in 2.0. New ERR-05: share cannot be prepared (new screen 28b). PDF-03: total labels are Estimate total and Amount due, matching PDF-09 and the golden screens; Quote or estimate added to 27.2. Section 2 scope table and 27.1: only line autocomplete is deferred; customer and address suggestions are in 2.0. Change history renumbered: the December 12 work earlier filed under 1.5 is now 1.6. 1.9: Section 14 and SET-01: Remind if no customer is listed in the Documents group and syncs across devices. VIS-01: Replaced uses secondary text. NUM-05: the later duplicate offers Reissue with a new number, which voids it (estimates go to Recently Deleted) and opens a copy that takes the next number at finalize (new screen 39c); LIFE-06 records Reissued as. VOICE-03: a line with a missing value starts unchecked with the problem in red, matching screen 23; complete lines start checked. 1.10: NEW-04, NEW-05, LIFE-10, PDF-03: choosing a draft estimate asks first, then finalizes it and marks it Accepted when the invoice draft is made, linked with Re: (new screen 11c); the invoice opens with EST-0019 finalized and accepted · Undo, and Undo removes the invoice draft, returns the estimate to a draft and skips the number (new screen 14e). Replaces the copy-but-don't-link rule from 1.7. 1.11: LIFE-03: Mark accepted and Mark declined move from buttons on the estimate screen to its More menu and the row menu, so Start invoice is the only button (screen 27, new screen 27c). 1.12: New TERM-01 to TERM-09: users choose Estimate or Quote in a required first setup step (new screens 01b, 01c) and in Settings › Documents › Estimate or Quote (screens 35, new 35h and 35i); the word names documents, the prefix (EST or QUO), totals and copy; one number sequence continues across a switch; finished documents keep the word they were finalized with; drafts follow the new word; versions keep their number (new screens 05f, 10b, 27d). PROF-06: setup has three steps, and the business step mentions ID numbers. SET-03, NUM-02 to NUM-04, LIFE-04, SAMPLE-01, EXP-01, EXP-02, LIST-07, NEW-04, PDF-03, PDF-09 follow the word. The Quote or estimate open item moves into 2.0; Spanish words are decided later. 1.13: VOICE-07, VOICE-12: halves, quarters, three quarters, and a half, and minutes are understood; minutes convert to hours and the detail shows what was heard, for example 0.75 hr (45 min) (new screen 20f). EDIT-07, PDF-04: quantities drop trailing zeros and never show fractions. LINE-10: up to 3 decimals kept. EDIT-15, LINE-03: the bar above the number pad offers +¼, +½, +1 for hours (+½ day, +1 day for days) (new screen 15b). 1.14: New PDF-11: a paid invoice's PDF is shown, shared and exported with a green PAID stamp, no date, on top of the stored bytes (screen 31); SEND-04, EXP-01 and LIFE-09 refer to it. Deleting finished invoices stays out of 2.0; void deletion and yearly archive deferred (27.1). 1.15: Mark unpaid defined (LIST-05, screens 06b, 31b, 31c): in the paid invoice's More menu and the paid row's long-press menu, no confirmation, Undo message, paid date cleared and restored by Undo; SYNC-03 and A11Y-02 cover it; "Mark paid" and "Mark unpaid" in sentence case throughout. 1.16: The New version action is renamed Replace with new version in every menu, so it is not mistaken for Duplicate (LIFE-04; screens 06, 06b, 27c, 29, 31b); versions, v2, Original, Previous versions and Replaced keep their names. LIFE-05: the confirmation is written and drawn (new screen 31d). 1.17: LIST-09 defines recent activity: what moves a document to the top and what does not, drafts move when the editor closes, Undo restores the place, synced moves never under the finger, the same order in every filter and in search, ties by newer number; LIST-06 notes overdue invoices are not pinned. List screens 05, 05b, 05c, 05d, 05f, 06, 06b, 09, 43, 46 and 46b reordered to match. 1.18: PDF templates specified: Inter embedded in every template, fixed action-blue accent, Statement block and Compact detail styling (PDF-01); three-line company header in a fixed order, Invoice in sentence case, Payment before Notes, Page X of Y as the only footer, Due on receipt in the due date's place (PDF-03, DATE-02); thin continuation header with the logo on page 1 only (PDF-05); overdue invoices never marked, Statement's block unchanged under PAID (PDF-11). Page headers on screens 04, 24 to 34b and 45 show the ID numbers on their own line; 35b and 35c show the new pages. User accent color and footer line deferred (27.1). 1.19: SEND-04: unpaid and overdue invoices show Share as an outlined button beside Mark paid, and estimates and quotes beside Start invoice (screens 27, 27b, 27c, 27d, 28, 28b, 29, 30, 31c, 45); the top-bar share button stays; SEND-09 hides it while the share card shows; LIFE-03, A11Y-02 and ADAPT-01 follow. 1.20: The sample identity is now invented throughout: Brindle Falls Woodworks, 65 Millrace Ln, Brindle Falls, IA 51734, (515) 555-0163, and customer Rosa Kettering, 803 Sorrel Ct (SAMPLE-01, search, customer and address suggestion tests, phone formatting, website, payment instructions, file names, export and the end-to-end walkthrough); every screen with the old sample redrawn. 1.21: Documents get a plainer look (PDF-01, PDF-09, VIS-01): Helvetica Neue in place of Inter, black text and rules, bold normal-case labels, vertical bars in place of middle dots, a rule under the header, and one warm gray (Stone, #ECEAE6) band for the total; the blue rule above the totals and the pale blue band are removed. PDF-09 is renamed The total band. The editor page follows the same look. Screens 03 to 14e, 18, 21, 22, 24 to 34b, 35b, 35c, 39c and 42 to 46b redrawn. 1.22: The product is always called Out Loud Invoicing; the short name is retired for trademark reasons (2.1, PLAT-04, SET-02, SYNC-05, PRIV-05, 27.1). The Home Screen display name is Out Loud Invoicing, which iOS may shorten with an ellipsis. Screen 02 updated. Document rows on screens 05, 05c to 05f, 08b, 10, 10b and 39c redrawn as separate cards (LIST-02). 1.23: iPhone Duo follows Apple's published guidance (Designing for iPhone Duo; Preparing your app for iPhone Duo). The app is built with the iOS 27 SDK or later (PLAT-02). A folded iPhone Duo is compact width with the system's side bars (ADAPT-01); an open one is regular width in both directions (ADAPT-02); half-folded, held-tall and Split View poses are covered (ADAPT-03, scenario I). New ADAPT-05: follow the system layout and never design for one device. iPhone Duo golden screens redrawn and extended. 1.24: Describe the job rewritten from the standalone Describe the job requirements and the ten decisions of December 13 (section 12, now 87 requirements; section 28). The app's own trained reader is the main reader on every device and the Apple model is a checked second opinion (VOICE-12, VOICE-06); older iPhones can talk (VOICE-05); every number must be heard in the words and doubtful numbers are marked Check this number (VOICE-08, VOICE-49); the words stay in a device-only file and never sync (VOICE-72, PRIV-03); quality bars, test builds and launch gate (VOICE-84, VOICE-91). VOICE-10, VOICE-11, VOICE-13 retired. EDIT-10 label, SET-02, PRIV-02, PRIV-03, PERF-06 and scenario E updated. 1.25: The first line category is Labor again. A Labor or Time setting in Settings › Documents, default Labor, lets a business call it Time; it is never a setup step and the app never prompts for it (new TERM-10 to TERM-15; SET-03, section 14, PDF-04, the data model and the decision log updated; examples throughout now read Labor). Screens showing the category redrawn; new screens 35j and 14f. 1.26: A PDF on screen is always shown as a page with the paper's proportions, scaled as one piece, fitted to the width up to actual size and centered (new SEND-11; SEND-01, PDF-02, ADAPT-02). The editor page is never wider than the real page on wide screens (EDIT-01). Screens 04, 24 to 34b and 45 redrawn, with the iPad and iPhone Duo screens. 1.27: Clean-up after the December 13 review of gaps and inconsistencies. PLAT-04: the short name that is never used alone is Out Loud (a find-and-replace had overwritten it). The page on screen is renumbered SEND-12; SEND-11 stays Leaving a finished document (the number was used twice). SET-02: a leftover copy of the old table and footers removed. New SYNC-06: finalizing wins over edits and later finalizes from another device. DATA-03: the production CloudKit schema is deployed before the first TestFlight build. EDIT-01, ENG-03: the editor page is its own native page that shows the same content and totals as the PDF; only the preview and the PDF share a layout. EDIT-02: Preview is at the bottom of the editor. LIST-02, LIST-04, LIST-07: row labels match the golden screens (INV-0042, Estimate draft, Draft · Today, No customer yet, the Drafts footer). Section 9.2: summary label and status detail on a finished document. DATE-03: statuses update when the day changes. SAMPLE-01: banner and button. VOICE-03, VOICE-04: typing sheet buttons. VOICE-22: typed text is read as English. VOICE-70, PRIV-01: address suggestions go to Apple. VOICE-87: no speech download in core builds. VOICE-88: share-sheet fallback and report retention. VOICE-91: release-candidate round. A11Y-03: 7:1 for body text and amounts. ADAPT-05, ERR-05: confirmations use the standard iOS presentation on iPhone too. DATA-01: device-only files listed. PLAT-03: framework list completed. Section 25 points to the Technical Design schema; the transcript attribute is removed. Stale wording fixed in LIST-03, VOICE-77, VOICE-91, ENG-02, ENG-05, L10N-04,  section 14, section 27.2 and scenarios A and F. 1.28: The owner's ten decisions from the December 13 review. SYNC-05, PROF-06: with no iCloud account, setup has two steps and the iCloud question is asked once when an account first becomes available. PDF-01, PLAT-03, VIS-02: documents use Arimo, an open-licensed face bundled with the app, in place of Helvetica Neue; About gains Acknowledgements. VOICE-83: how the real descriptions and recordings are collected. New SET-04 Help and support and Share diagnostics in About; new ERR-06 when the documents cannot be opened. VOICE-01: on iPad, Describe the job and Preview stay at the bottom. 27.1: a second window on iPad deferred. LIST-10: no swipe actions on document rows. VOICE-31, VOICE-49: a price the speech engine wrote in digits is not marked doubtful by its form alone. New PLAT-06: free, no purchases, United States at launch. 1.29: The owner's monetization decisions of December 13 recorded in 27.1 (free first, pricing possibly later; Pro tier, card payments and teams deferred). 1.30: The owner's go-to-market decisions of December 13: the audience leans only lightly toward tradespeople (section 2); new PLAT-07, asking for an App Store rating with Apple's own prompt. 1.31: LINE-10 number entry follows the device's Region setting, as iOS apps do (owner, December 13): the example now uses Spain, because Mexico writes decimals with a point. 1.32: Owner's decisions after milestone M3 (December 13): an open estimate reads Open · Valid until (date), never Until; an invoice paid today reads Paid · Today (LIST-04, LIST-05); duplicating a draft with no number says Copied from draft (NEW-07); the save-failure message is Couldn't save that change with Try Again and Cancel (ERR-01); the Estimates and Invoices filters show an empty list, with no message, when nothing matches (LIST-11). 1.33: Milestone M4 (PDF-03): the customer and job print as two labelled columns, as on screen 35c; the tax row adds the taxed amount when only part of the subtotal is taxed, as on screen 24c; a draft that cannot be numbered yet prints Draft. These follow the golden screens. The owner confirmed all three on December 13. 1.34: Arimo's licence corrected: the bundled version (1.33) is under the SIL Open Font License 1.1, not Apache 2.0. 1.35: Owner's decisions (December 13): the tax row keeps the taxed amount when only part of the subtotal is taxed, and a document with tax on but no taxable line still prints Subtotal and a zero tax row (PDF-03, EDIT-11). 1.36: Owner's decision (December 13): the empty Job details row shows the hint from the golden screens, not None added (EDIT-04); the new line sheet's discard question is worded, and swiping down with something typed keeps the sheet open (LINE-08). 1.37: a draft that cannot be previewed yet opens in the editor (new SEND-13); Couldn't prepare the PDF names the device, iPhone or iPad (ERR-05). 1.38: SET-04 adds a Privacy policy row under About, which App Store guideline 5.1.1 requires inside the app. 1.39: as built in M8: Custom takes 1 to 365 days (SET-03); a tax rate has at most 2 digits before the decimal point (TAX-02); a refused prefix or next number is explained under its group, not in an alert (NUM-03, NUM-04); Change logo lists Photos and Files under Choose new logo (PROF-05); the term question's wording with one draft or none (TERM-03); the ID numbers footer adds Tap a label to change it (PROF-02); Settings is pushed from the document list, and the company profile opened from a document is a sheet with Done (SET-05, new; ADAPT-02 follows); Currency lists the currencies in use today (MONEY-03). 1.40: About has one Privacy row, which opens the privacy policy on the Driftwood Studios website; the separate Privacy policy row and the in-app privacy summary are removed, and the Require Face ID sentence moves to the footer under About (SET-04, PRIV-05). 1.41: the Drafts list no longer ends with Drafts get a number when you finalize them (LIST-07). 1.42: the Estimates and Invoices filters gain empty states with a start button, reversing the December 13 decision (LIST-11). 1.43: a sample invoice for the same sample job, opened by View sample invoice on the Invoices empty state; Settings › About reads View sample document and opens the sample invoice (SAMPLE-01, SET-04, LIST-11). 1.44: the two pages pictured on Paper size choose the size when tapped (SET-03). 1.45: the Settings gear sits in the list's header beside Owed to you and scrolls away with it, instead of staying in the navigation bar (SET-05). 1.46: new LIST-13, a Top button in the navigation bar while the list is scrolled; LIST-06 points to it. 1.47: a paid invoice's row reads Paid with no date; the invoice's own screen keeps Paid · (date) (owner, December 14; LIST-04, LIST-05). 1.48: the Remind if no customer footer reads without a customer name (section 14). 1.49: the first-launch card and the empty Drafts filter offer View sample invoice in place of View sample estimate; only the Estimates filter keeps the sample estimate (owner, December 14; LIST-11, SAMPLE-01). The Estimates and Invoices filters include drafts of their type, which also stay under Drafts (LIST-07). Their empty cards read Estimates appear here. (Quotes appear here.) and Invoices appear here. (LIST-11). A line the user adds fades from tinted to plain about three seconds after the page is back in view (EDIT-10). New VAL-04: a line still missing its quantity or price is noted in ochre on the page at once (Needs hours and a price), with no alert; Preview still marks it red (VAL-02). 1.50: capitalization follows Apple's convention (owner, December 14; Styling Guidelines 3.3): every quoted button, menu item, title, Settings row and field label is title-style (Mark Paid, Replace with New Version, Start Invoice, View Sample Invoice, Add Line Item, Remind If No Customer); messages, status lines, notices, placeholders and everything printed on documents keep sentence case. TERM-07 and TERM-13 state the two forms of the chosen word. The editor's field labels are title-style; its printed labels are not. No ID changed. ERR-06: the recovery screen shows only Try Again; Share Diagnostics moves to its ••• menu, for support to point to (owner, December 14). NEW-01: the New sheet stays at half height. SET-05: the gear is back in the navigation bar, shown only while the list is at its top. NEW-07: Undo after Duplicate returns to the original's screen. 1.51: SEND-10 finalize notes for a missing business name or customer become one question with two buttons (Finalize, and Add Business Name, Add Customer or Add Them First), presented as a sheet with no Cancel and asked before the passed-date question; Finalize and Don't Mention It Again removed; SET-03 footer reads Asks when you finalize a document without a customer.; new screen 25h (owner, December 15). 1.52: Settings › About drops View Sample Document (SAMPLE-01, SET-04); Replace with New Version opens the draft with a banner and Discard instead of asking (LIFE-05, screen 31d); Delete Draft deletes at once with Undo, and a finalized estimate keeps its question pending the owner (LIFE-07); one miniature page on every empty-state card (LIST-11); taxed lines and the Duplicate and Replace menus stay as they are (owner, December 15). 1.53: Choose an Estimate (NEW-04) shows estimates you can bill and those with an invoice draft, which it reopens, with estimates already invoiced behind a collapsible Already Invoiced button; search across both groups; empty states for nothing to invoice and no estimates (LIST-11); NEW-06 names its own cases (owner, December 15). 1.54: owner's editor decisions, December 16. One line sheet for new and existing lines: Add Line Item adds an empty row to the page and opens the sheet on it; there is no Done, Cancel, Add Line or Add + Another; the line is kept when the sheet closes, the user taps another row or + Another Line, and an untouched new row is dropped (EDIT-09, EDIT-13, LINE-01, LINE-02, LINE-07, LINE-08, LINE-09); the keyboard bar has Next, then + Another Line and Hide Keyboard; EDIT-15 retired, its quick amounts move to LINE-03. Unfinished lines (no description, quantity or price) never block Preview or Finalize: only an amount or total too large does (VAL-01, VAL-02, VAL-04, SEND-13); Preview shows an ochre strip with Show (SEND-01); Finalize asks Finalize EST-0019 with 1 unfinished line? first, with Finalize and Fix Them First (SEND-10, SEND-02); unfinished lines print blanks and count as 0 (PDF-04, EDIT-07, EXP-02). The new-line tint is drawn inside the row, holds 2 seconds and fades over 0.8 once the sheet has closed, with a light haptic and a VoiceOver announcement (EDIT-10, A11Y-02). The customer name is 16 pt and Choose from Contacts is a button in the field (EDIT-03). The Job Details row shows its filled fields in page ink with a Job Details capsule, or Add Job Details when empty, reversing 1.36's hint; open, the fields sit in one pale box with Hide (EDIT-04). Regular width and the hardware keyboard follow (ADAPT-02, ADAPT-04). 1.55: Undo or ask first (owner, December 16). Every action that changes something gets one of four treatments: Undo, Explain, Warn or Nothing (section 9.2, Styling Guidelines 8.1). Replace with New Version asks first whenever it would make a new draft, with Start New Version and Cancel and a message that says what the original keeps; an existing version draft opens with no question (LIFE-05, reverses 1.52 for this action; LIFE-04, section 9.2, screen 31d). Start Invoice on an estimate that already has an invoice states it in the title and adds a message with that invoice's status and stored amount (NEW-04, NEW-06, screen 11b). The declined-estimate question adds When you finalize the invoice, EST-0018 is marked Accepted. (NEW-04, NEW-06, LIFE-10). Mark Open Again shows EST-0018 marked open · Undo (LIFE-03, LIST-09, A11Y-02). Deleting a finalized estimate goes at once with EST-0018 deleted · Undo, closing Requirements still undefined item 25 (LIFE-07, LIST-09, section 9.2, A11Y-02). Remove Logo shows Logo removed · Undo (PROF-05), also over the company profile sheet opened from a document (owner, December 16). Undo right after a delete puts the row back in its place (LIST-09). 1.56: owner's decisions on sign-in, Android and Teams (December 16; pages "Sign-in options" and "Teams options"). 2.0 keeps no sign-in (section 2 unchanged). Section 27.1: if a later feature needs a server, sign-in is optional, Sign in with Apple first, and covers only that feature; Android, if built, is a separate app with its own storage and pricing, with documents moved only by export and import; Teams is on hold with four routes recorded; card payments split from teams. Section 28 gains Sign-in and Teams rows. 1.57: Settings › About drops its footer about Require Face ID; the app still has no lock of its own (PRIV-05, owner, December 16). 1.58: Print (owner, December 16; Print options page, https://claude.ai/artifact/7ztkuyAMxhGRzNDwwdcaJX): Print in the finished document's More menu and the row menu, on the Finalized sheet and in the share sheet; Print Draft in Preview with a DRAFT mark and no number; the same PDF as Share; Command-P prints (SEND-07 rewritten and now Must, new SEND-14, SEND-08, section 9.2 and the Undo or ask first table, LIST-10, LIFE-09, PDF-02, PDF-06, PDF-11, ERR-05, SAMPLE-01, A11Y-02, ADAPT-04, 27.1, 28). 1.59: Finalize flow (owner, December 16; Finalize flow page, https://claude.ai/artifact/7MB1CNm4rhyNdiDv417RSr): the Finalized sheet of 1.6 is removed and SEND-08 retired; confirming opens the finished document directly with a Finalized card that has no button, so the screen's own buttons never change (SEND-09 rewritten and renamed, replacing the card's Share button). Also SEND-02, SEND-04, SEND-06, SEND-07, SEND-10, SEND-11, ADAPT-02, A11Y-02, section 9.2, scenario A and section 28. 1.60: coming back to the editor with Show or Fix Them First closes Job Details (owner, December 16; EDIT-04, SEND-01, SEND-10). 1.61: Back to top bubble (owner, December 16; https://claude.ai/artifact/Pg9QyoLHd8mgq96ZA5ybMz): a small Top bubble above Search and New, shown only while the list is scrolled back up, replaces the bar's Top button of 1.46 and the gear-for-Top swap of 1.50; the gear still shows only at the top of the list (LIST-13 rewritten, LIST-06, SET-05, A11Y-02, ADAPT-02, ADAPT-04, ADAPT-05, section 28). 1.62: the Drafts empty card no longer offers View Sample Invoice (owner, December 16; LIST-11, SAMPLE-01). 1.63: drafts never print (owner, December 16): Print Draft, its DRAFT mark and Command-P on a draft are removed, and SEND-14 of 1.58 is retired (SEND-07, SEND-14, LIST-10, SAMPLE-01, section 9, section 9.2, ADAPT-04, A11Y-02, ERR-05, section 28). 1.64: Draft rows (owner, December 16; https://claude.ai/artifact/4p7Z7wdfWi1UxZ3hWo2mqU): draft rows show no share icon, its 44-point room kept empty so amounts line up; Finalize in a draft's row menu goes straight to Preview with the editor beneath it, with no wait (LIST-02, LIST-10, SEND-01, SEND-13, A11Y-02, section 9, section 28). 1.65: the Top bubble appears as soon as the person begins to scroll back up (about 16 points, not 40), anywhere in the list, and the bounce at the end of the list no longer brings it (owner, December 16; LIST-13). 1.66: Numbering fixes (December 16): the too-low next number explanation names the highest number used (NUM-03), and an Estimate or Quote switch never gives estimates the invoice prefix (TERM-04, NUM-04). 1.67: Settings edge cases (December 16; Settings edge cases page): the editor's company header shows the PDF's contact lines (EDIT-06); settings screens save only what changed on them (SET-01); Recently Deleted uses the user's word, restored drafts follow the tax setting, Undo after Delete Now or Restore is quiet, and the 30-day removal also runs on returning to the app (LIFE-08); the Estimate or Quote confirmation describes finished estimates by their own word and prefix and doesn't count version drafts (TERM-03); a version draft shows its original's word in the editor, list and Preview (TERM-05); rotated PDF logos (PROF-04); the logo error without a logo (ERR-04). 1.68: New version messages (owner, December 16; https://claude.ai/artifact/TmvTnVnUDfWDbR7eYYFfh8): the Replace with New Version confirmation is trimmed to what will change, with no Previous Versions sentence and "stays as it is" as the one phrase (LIFE-05); the earlier-version note says it can be printed (LIFE-09); decision log row. 1.69: owner's answers on the Settings edge cases page (December 17): Recently Deleted shows one row per deletion, Delete Now and Restore act on that row only, and a discarded version draft whose original can't take one is refused with a reason (LIFE-08); the PDF currency code follows the Currency setting, and a duplicate keeps its original's currency, settling MONEY-03 against itself and NEW-07; decision log row. 1.70: M8 questions (owner, December 17; https://claude.ai/artifact/FSc1aSD9KbknEz7Hn9VPNA): new PROF-07 (a live letterhead at the top of Company, and the full page from it); the Social Security note on ID numbers, with no existing words changed (PROF-02); the logo and business name lead Settings (SET-05); double-tap and VoiceOver zoom, and no words about zooming (SEND-01, SEND-12, PDF-01); Duplicate names its result and has new messages (NEW-07); Preview in the editor's More menu (EDIT-02); new SEND-15, Save to Files; decision log row. 1.71: editor fixes (owner, December 17; https://claude.ai/artifact/1mGJEEv6Vn94xnFDZZrR1c): the line sheet's fields in any order, Next to the next empty field, a status line, Add Another Line (renamed from + Another Line) filled once the line is complete, a checkmark in place of Hide Keyboard (LINE-02, LINE-05, LINE-07, LINE-08, VAL-04, ADAPT-04); the sheet rests at the height of its content (LINE-01); no Done bar over the keyboard for the page's fields, a checkmark in the top bar instead (EDIT-02 to EDIT-05, EDIT-09, EDIT-12, EDIT-13); the company name and details run the full page width (EDIT-06); each line a rounded row on the editor page (EDIT-07, EDIT-08); accessibility (A11Y); decision log row; the status line only for the first three completed lines (LINE-02; owner, December 17); one tap of the line sheet's checkmark closes the line, keyboard and all (LINE-02, LINE-08; owner, December 17); phone extensions (EDIT-04) and the company's phone, email and address like the customer's (PROF-02; owner, December 18). 1.72: the Replace with New Version message states facts and never tells the user to send; one message per state, the same with or without a customer (LIFE-05; owner, December 18; https://claude.ai/artifact/M2cDRHy713ZerYMna7e1Re). 1.73: an unfinished line, and a line marked Check this number, has an ochre outline and the pale ochre fill on the editor page; behavior does not change (VAL-04, VAL-02, EDIT-07, EDIT-10, VOICE-49, VOICE-62; owner, December 18, option C; https://claude.ai/artifact/FohMTJC9wusVzsCb13G4iH). 1.74: Finalize asks about the business only when nothing identifies the sender (a name, logo, address, phone or email), with Finalize EST-0019 without your business details? and Add Business Details; the editor's Add Your Business Name follows the same rule; the profile's name field is Business Name with the hint Or your own name (SEND-10, EDIT-06, PROF-02, PROF-06, SET-03; owner, December 18; https://claude.ai/artifact/SGn6WxC6um9psMwwLoT4Qy). 1.75: the line sheet shows the document total under the line amount, live as you type, hidden while the open line is the only line (LINE-02, LINE-05, A11Y; owner, December 18; https://claude.ai/artifact/P4oxEMcSGNB77e7z9jNM88). 1.76: round of six (owner, December 18; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv): Duplicate offers For [customer] and For a New Customer, which clears the customer's name, phone, email and address (NEW-07, LIFE-09, ADAPT-04); About reads Privacy, Acknowledgements, Help and Support, Share Diagnostics, Version, and needs nothing more for App Review (SET-04, section 14); the Top bubble leaves about 1.5 seconds after the list comes to rest, and a finger holds it (LIST-13); new TAX-07, the Sales Tax example shows its labor and materials lines with taxed or not taxed; Estimates Valid For lists No end date first and Custom last, matching Invoices Due (SET-03, section 14); Recently Deleted opens a sheet on tap with Restore and Delete Now, Restore is the swipe right and Delete Now the swipe left (LIFE-08, section 9.2, A11Y-02). 1.77: keyboards and the line sheet (owner, December 18; https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j): new EDIT-16, domain buttons over the keyboard on email fields, also on Company (PROF-02); the empty Job Details Address shows up to three recent addresses before typing, this customer's last address first (EDIT-05, PRIV-01); the line sheet's checkmark stays at the trailing edge and Taxable under the price, recorded with reasons (LINE-02, Styling Guidelines 4.4); Company's contact fields stack their labels like Job Details, and both use one address suggestion card with a Suggested addresses heading (PROF-02, EDIT-05). 1.78: the top of Documents (owner, December 18; https://claude.ai/artifact/13V1onnGBEYq9js7YzRE8v): no large Documents title; the bar's inline title names the current filter (All Documents, Estimates or Quotes, Invoices, Drafts, or Unpaid Invoices) and is a native menu to switch filter; at rest the owed total leads as the largest text; scrolled, the owed line stays as the subtitle (LIST-06, LIST-07, SET-05, A11Y-02, ADAPT-02). 1.79: keyboard bars (owner, December 18; https://claude.ai/artifact/4KWA2K1rUqjHR3A3T3sdqS): every helper above the keyboard (quick amounts, Next, email domains) is a neutral capsule with ink text, 44 pt; Add Another Line is the only filled button on a bar; helpers scroll sideways with a fade when they don't fit (LINE-02, LINE-03, EDIT-16, A11Y-02, Styling Guidelines). 1.80: UI modernization (owner, December 18; UI modernization; https://claude.ai/artifact/TPKvK52v9dA3pDUNicGsdn): system bars are iOS's own with its glass, and content has no glass, blur or material effect (new VIS-04, PLAT-05); Preview and Finalize are full-width tinted glass buttons in a bar with no background or divider, with Describe the Job as a glass button beside Preview; they stay where they were, after the system bottom toolbar was tried in a build and its buttons were too small (EDIT-01, SEND-02); bar buttons stay readable with Reduce Transparency, Increase Contrast and Tinted glass (A11Y-03); the app icon has a clear variant (VIS-03); decisions D1 to D10 in the decision log (section 28). 1.81: quick amounts and Company's address keyboard (owner, December 18): +½ and +1 over the keyboard for Each, Ft and Sq Ft as well as Days, so Materials and Other lines have them; +¼ for Hours only (LINE-02, LINE-03, A11Y-02); an empty Company Address opens on the numbers keyboard (PROF-02). 1.82: fluid editing, the Documents title and search (owner, December 18; https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL): Done on the line sheet's keyboard bar beside Add Another Line once the line is complete (new LINE-14, LINE-02, LINE-07), which reverses the December 17 rule that no bar button reads Done: the bar then had Hide Keyboard as well, and one neutral Done beside the one filled action is no clutter; a complete new line's tint fades from the moment the sheet starts to close, about 1 second, with no hold (EDIT-10); a line that closes unfinished shows its ochre outline, fill and note at once, with no new-line tint and no fade (EDIT-10, VAL-04); Documents is the system large title again and the owed total is back at its 1.70 size, which reverses 1.78's removal of the large title and its 40 pt owed total, while 1.78's title menu stays and the scrolled subtitle names the filter (LIST-06, LIST-07, SET-05); the Documents search field stays iOS's own, on a hard scroll edge, after the app-drawn capsule with a hairline edge was tried and turned down (LIST-08, VIS-04); the finalize question's button reads Add Your Business Details (SEND-10). 1.83: numbering (owner, December 18; Numbering; https://claude.ai/artifact/KvUH6P1naUag2AzhsAPL8T): a soft floor in place of the highest-number rule: a printed number, prefix and number together, is never issued twice, and apart from that Next Number can be set higher or lower at any time; finalizing takes the first number at or above Next Number that is not used and skips used ones without a question (NUM-02, NUM-06, renamed A number is never used twice); the one value not accepted for Next Number is a number already used with that prefix, which stays in the field with the next free number offered, and Next Number has 1 to 7 digits, not 9 (NUM-03); prefixes are filtered as typed, a prefix of only digits has up to 4, DRAFT, VOID and PAID are not accepted, nor a prefix the other type has used, and a prefix change leaves Next Number alone (NUM-04); a duplicate is the same type, prefix and number (NUM-05, TERM-04); Numbering is two read-only rows and is edited in a sheet with Cancel and Save, the one settings screen that does not save when a field is left (new NUM-07, SET-01); Undo after Start Invoice finalized a draft estimate frees the estimate's number and puts Next Number back, which reverses 1.10's skipped number (NEW-04); in sync, Next Number merges by the later change and the remembered numbers of removed documents by union (NUM-06, section 25); Reset Test Data in tester builds (new VOICE-92); the 1.39 rule that a refused prefix or number is explained under its group stands, and the place is now the sheet. 1.84: app-wide edge cases (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj): a document's own dates (issue, due, valid until, paid, accepted, declined) are calendar days that never move with the time zone (new DATE-05), and every date is written in the Gregorian calendar with the user's locale (new DATE-06, L10N-02); Paid On… changes a paid invoice's paid day, with Undo (new LIFE-11, LIST-05, section 9.2); text fields have length limits, one-line fields stay on one line and blank lines around a block of text go at save (new VAL-05), which ends LINE-12's description of any length: it holds 500 characters; from the first tester build a model change needs a migration stage or a stated reset (new ENG-07, beside DATA-03); only a failed save offers Try Again, an action that can no longer be done ends quietly, an Undo that no longer applies says That Undo is no longer available., and a save that fails for lack of space names the cause (ERR-01, ERR-02, section 9.2); a finished document whose PDF is not on the device says so in place of the page, with Share, Print and Save to Files disabled and no retry question (LIFE-02, ERR-05); the small recovery screen is built: Try Again makes the store again with no restart, and the diagnostics file works with no store (ERR-06, SET-04); the finalize question notes a device date earlier than the newest finalized document of the same type (SEND-10); a draft in a currency other than the setting says so under the total (MONEY-03); an invoice draft whose tax differs from its finalized estimate's shows both and offers the estimate's tax, and names a newer version of its estimate (NEW-05, TAX-05); the version banner says when today's business details differ from the ones the original printed (LIFE-05); the editor closes when its document is no longer a draft (SYNC-06); tax switched on with no rate adds no tax, and the label holds 24 characters (TAX-02); a negative price reads Prices can't be negative. Discounts aren't supported yet. (LINE-10, VAL-02); a rate keeps the decimals typed, up to three (EDIT-07, PDF-04); a grouping separator counts only before exactly three digits, and digits of other scripts are read (LINE-10); search finds every word in any order, a number without its hyphen or zeros, a phone by its digits and a finished document by its total (LIST-08, LIST-12 with its measurement); the Undo message stays 15 seconds with VoiceOver or Switch Control (A11Y-02); Preview is drawn again when the day changes (DATE-03); Recently Deleted follows the device's date, recorded as a known limit (LIFE-08); decision-log rows for the round, for Start Invoice from an expired estimate and for Choose from Contacts.

## Contents

- [1. About this document](#1-about-this-document)
- [2. Product overview](#2-product-overview)
- [3. Platforms and technical baseline](#3-platforms-and-technical-baseline)
- [4. Document list (home)](#4-document-list-home)
- [5. Creating documents](#5-creating-documents)
- [6. The editor](#6-the-editor)
- [7. Money, tax and dates](#7-money-tax-and-dates)
- [8. Numbering](#8-numbering)
- [9. Document lifecycle](#9-document-lifecycle)
- [10. Preview, finalize and share](#10-preview-finalize-and-share)
- [11. PDF documents](#11-pdf-documents)
- [12. Voice and text input](#12-voice-and-text-input)
- [13. Company profile](#13-company-profile)
- [14. Settings](#14-settings)
- [15. Data, sync and export](#15-data-sync-and-export)
- [16. Layout on iPad and iPhone Duo](#16-layout-on-ipad-and-iphone-duo)
- [17. Language and regions](#17-language-and-regions)
- [18. Accessibility](#18-accessibility)
- [19. Visual design](#19-visual-design)
- [20. Performance](#20-performance)
- [21. Privacy and security](#21-privacy-and-security)
- [22. Errors and recovery](#22-errors-and-recovery)
- [23. Engineering standards](#23-engineering-standards)
- [24. Acceptance scenarios](#24-acceptance-scenarios)
- [25. Data model](#25-data-model)
- [26. Changes from Blue Collar Billing v1](#26-changes-from-blue-collar-billing-v1)
- [27. Deferred and open items](#27-deferred-and-open-items)
- [28. Decision log](#28-decision-log)

---

## 1. About this document

This document specifies what Out Loud Invoicing 2.0 must do. It replaces the Blue Collar Billing requirements baseline 1.0 and design guide 1.0, which described the unreleased v1 after the fact. This document is written forward, from product decisions made on December 8, 2026, and records the reason for each decision where the reason affects how it should be built.

### 1.1 How to read a requirement

Each requirement has a permanent ID, a short title, a priority, a statement of behavior and acceptance checks. IDs never change once published. A retired requirement keeps its ID and is marked Retired in the change history; a new behavior gets a new ID.

| Priority | Meaning |
| --- | --- |
| Must | Required for the 2.0 release. The release does not ship without it. |
| Should | Expected in 2.0. Can slip to a point release only with an explicit decision. |
| Could | Desirable. Built if time allows, otherwise deferred without a separate decision. |

Acceptance checks are written as observable outcomes a tester can reproduce on a device. Where a requirement depends on a setting, the check states the setting.

### 1.2 Sources

- Blue Collar Billing requirements baseline 1.0 and design guide 1.0 (December 8, 2026), and the v1 source at commit 22fc1ed.
- v1 code review (Claude Doc titled “BenchSeat v1 code review”), including the product decisions recorded there.
- the design canvas: document list, editor (sheet option), voice flow and color directions.

### 1.3 Terms

| Term | Meaning |
| --- | --- |
| Document | An estimate or an invoice. Both share one model and one editor; the type drives labels, numbering and available actions. |
| Draft | A document that has not been finalized. Drafts are editable, have no number and autosave. |
| Finalize | The action that assigns a number, freezes the content and stores the exact PDF. A finalized document is never re-rendered. |
| Line | One charge on a document: description, category, unit, quantity, price and (when tax is on) a taxable flag. |
| Page | The editor view that shows the document laid out like its PDF, with no text fields for lines. |
| Line sheet | The sheet that slides up to edit an existing line with large fields. |
| Charge By | How a line is priced: Hours, Days, Each, Ft, Sq Ft or Flat. The choices offered depend on the category. |
| Job Details | The collapsible group of optional fields under the customer name: job name, address, customer phone, customer email. |
| Version | An editable copy of a finalized document that keeps its number and adds a version label (v2, v3). The first version has no label and is called the Original. |
| Replace with New Version | The menu action that starts a version. It replaces the document only when the version is finalized. Distinct from Duplicate, which makes a separate document with a new number. |
| Void | The final state of a finalized invoice that was cancelled. It is kept, marked Void and excluded from totals. |
| Estimate or Quote | The user's word for documents sent before a job; it names them, their prefix (EST or QUO) and their copy (TERM-01). |
| Company Profile | The business identity printed on documents: name, logo, contact details, ID Numbers (such as a license or tax number) and payment instructions. |
| Transcript | The text produced by talking or typing in the voice flow, before it is turned into lines. |

---

## 2. Product overview

### 2.1 What Out Loud Invoicing is

Out Loud Invoicing is a mobile-first, document-focused invoicing app for iPhone and iPad, where **the document is the product**. Small business owners and sole proprietors use it to write estimates and invoices, send them from their phone and see who still owes them money, without maintaining a customer database.

**The document is the product.** In practice that means:

- **Documents are home.** The app opens on a list of the user's estimates and invoices, and each row shows a thumbnail drawn from the real page, so the user recognizes a job at a glance. The thumbnails are a key differentiator (LIST-03).
- **Owed to you comes from the documents.** What the user is owed is worked out from their unpaid invoices and shown at the top of the list (LIST-06), so the app works as their complete professional invoicing tool with nothing else to keep up to date.
- **The documents leave with the user.** Everything can be shared one document at a time or exported as PDFs plus a spreadsheet (SEND, EXP).
- **No CRM and no tedious data entry.** There are no customer records, price books or job trackers to maintain. A new invoice can be started straight from an estimate (NEW-04 to NEW-06).

**What makes it different:**

- **Describe the job.** The user says, or types, what they did, and the app turns it into line items on the document for them to check before anything is added (VOICE). This is the modern edge and the lead feature: it should be the easiest, most comfortable way anyone has ever written an invoice, and it is what opens the app to people well beyond the trades.
- **The editor looks like the document.** The user edits on a page that looks like the PDF their customer will receive, so they see exactly what they are making as they make it (EDIT, ENG-03). Screen 14 shows this:

  ![Screen 14: the estimate editor, which looks like the finished document](../Golden%20Screens/iPhone/Light%20mode/14%20Estimate%20editor.png)

- **Native sharing.** Documents go out through the iPhone's own share sheet, by email, text or any app the user already has set up, using their existing iPhone preferences (SEND).
- **Simple and intuitive creation.** A new document needs only a customer name and one line; everything else is optional and out of the way until wanted.

**Name.** The product is Out Loud Invoicing (three words). The full name is used everywhere, including the Home Screen, iOS Settings and the app's own text; the short form "Out Loud" is never used alone (PLAT-04). It is the second version of an unreleased app first called Blue Collar Billing and then BenchSeat, rebuilt from the ground up; the earlier names are not used anywhere in the product.

### 2.2 Product principles

These principles settle questions this document does not answer. When a proposed feature conflicts with them, the principle wins unless the product owner decides otherwise.

- The document is the product. The app is a stack of documents, and everything (what is owed, what was sent, what can be exported) comes from them. There is no customer database, job tracker, price book or inventory to maintain.
- Bare bones on purpose. The goal is not to out-feature competitors. Every field beyond the customer name and one line is optional, and optional things stay out of sight until wanted.
- Mobile first. Everything works one-handed on a phone, with work gloves, in a truck. Targets are large, typing is minimized and voice is a first-class way in.
- What you see is what the customer gets. The editor looks like the PDF, the preview is the exact PDF, and a finalized document never changes.
- No accounts. Data lives on the device and in the user's private iCloud. Nothing is sent to servers the user did not choose.
- Never a dead end. If a feature is unavailable (no microphone, no Apple Intelligence, no iCloud), the user can still finish the job another way.

### 2.3 Users

The users are small business owners and sole proprietors who need to quote, estimate and invoice with ease and do not want to maintain a CRM.

The app leans lightly toward tradespeople and people who work with their hands, without ruling out any other market: carpenter, plumber, electrician, painter, landscaper, handyman, hauler. They prepare paperwork between jobs, often on site, often on an older iPhone, and they bill a mix of hourly time, materials and fees. Some charge sales tax and many do not. Some work in Spanish. Designing for them (gloves, glare, one hand, little time) keeps the app simple for everyone.

Describe the job is meant to widen that audience to any small business or sole proprietor who bills for their time and materials. Nothing in the app should assume the user is in a trade: wording, examples and defaults stay general enough for, say, a dog groomer, a tutor or a photographer.

### 2.4 Scope of 2.0

| In scope | Out of scope for 2.0 |
| --- | --- |
| Estimates and invoices on iPhone, iPad and iPhone Duo | Monetization (subscription, paywall, purchase) |
| Document list with thumbnails, search and filters | Customer list or contact management |
| Page-style editor with line sheet | Autocomplete for line descriptions and prices (customer names and addresses are suggested: EDIT-03, EDIT-05) |
| Voice and text input with review step | Automatic Sent status or pre-filled recipients |
| Sequential numbering, versions, void | Discount feature (a separate discount line type) |
| Paid, unpaid, overdue tracking and Owed to you | Deposit field (deposits go in Notes) |
| Estimate accepted, declined and valid-until | Photos attached to documents |
| Optional sales tax and due dates | Payment processing or payment links |
| Company Profile, logo cropper, PDF templates | Cloud AI or any app-owned server |
| iCloud sync, export, Recently Deleted | Android, Mac, Apple Watch |
| English (US) at launch, built for Spanish | Spanish release (planned after 2.0 is stable) |

---

## 3. Platforms and technical baseline

#### PLAT-01 · Supported devices

**Priority:** Must

Out Loud Invoicing runs on iPhone, iPad and iPhone Duo from one universal app.

**Acceptance**

- [ ] The app installs and runs on a current iPhone, a current iPad and iPhone Duo.
- [ ] iPhone Duo shows the compact-width layout when folded and the regular-width layout when unfolded, with toolbars where iOS places them (see ADAPT).

#### PLAT-02 · Minimum operating system

**Priority:** Must

The minimum version is iOS and iPadOS 26. The app is always built with the current SDK (iOS 27 or later), because an app built with an earlier SDK does not fill the iPhone Duo displays. Features that need newer systems (for example iPhone Duo APIs in iOS 27) are used only when available.

**Acceptance**

- [ ] The app builds with a deployment target of 26.0 and runs on an iOS 26 device without crashing.
- [ ] Code that uses iOS 27 APIs is guarded by availability checks.
- [ ] The app is built with the iOS 27 SDK or later and fills both iPhone Duo displays.

#### PLAT-03 · Native frameworks only

**Priority:** Must

The app uses Apple frameworks: SwiftUI, SwiftData with CloudKit, PDFKit, Foundation Models, the Speech framework, Natural Language, AVFoundation, MapKit (address suggestions), ContactsUI (the contact picker), PhotosUI and Core Transferable. No third-party SDKs are included. The one bundled file that is not Apple's or the app's own is the open-licensed font used on documents (PDF-01), listed under Acknowledgements in Settings › About.

**Acceptance**

- [ ] The project has no third-party package dependencies.

#### PLAT-04 · New identity

**Priority:** Must

Out Loud Invoicing uses a new bundle identifier and a new iCloud container. Its display name, shown on the Home Screen and in iOS Settings, and its App Store name are both Out Loud Invoicing. The name is never shortened to Out Loud, for trademark reasons; iOS may cut the name off with an ellipsis under the Home Screen icon, which is accepted. Nothing is shared with or imported from Blue Collar Billing or BenchSeat, neither of which shipped.

**Acceptance**

- [ ] The bundle ID and CloudKit container contain no Blue Collar Billing or BenchSeat name.
- [ ] The Home Screen, iOS Settings and Spotlight show the app as Out Loud Invoicing (the Home Screen may shorten it with an ellipsis), no screen, permission prompt, PDF or file name says Out Loud alone, and none says BenchSeat.
- [ ] The app contains no legacy import, Quote handling, PDF-text matching or archive indexing code.

#### PLAT-06 · Price and availability

**Priority:** Must

Out Loud Invoicing 2.0 is free, with no in-app purchases, subscriptions or advertising (monetization is deferred, 27.1). At launch it is offered on the App Store in the United States only. Other countries are added by a later decision; nothing in the app is limited to the United States, and currency, paper size, dates and English voice regions keep working as specified (MONEY-03, PDF-02, L10N-02, VOICE-22).

**Acceptance**

- [ ] The App Store listing shows the app as free with no in-app purchases, available in the United States.

#### PLAT-07 · Asking for an App Store rating

**Priority:** Should

The app may ask for an App Store rating, using Apple's own rating prompt and no screen of its own. It asks when the user returns to Documents after finalizing a document, once they have finalized at least three, and at most once for each version of the app. It never asks in the editor, in Describe the job, in Preview, while sharing, or in a session where an error message was shown. iOS decides whether the prompt appears and limits how often. The app does not learn or store whether the user rated; it keeps only the version it last asked in, on the device.

**Acceptance**

- [ ] With three finalized documents, returning to Documents after a finalize requests the prompt once; a fourth finalize in the same version does not request it again.
- [ ] No request is made from the editor, the Describe the Job sheet, Preview or the share sheet, or after an error in that session.
- [ ] Nothing about the prompt or its result is logged or synced.

#### PLAT-05 · Look and feel

**Priority:** Must

The app uses native iOS 26 components (navigation, toolbars, sheets, lists, search) and adopts the system design language. Custom drawing is limited to the document page, thumbnails and the status line.

**Acceptance**

- [ ] No screen hides the system navigation bar to draw its own header.
- [ ] No bar has a custom background; bars are drawn by iOS (VIS-04).
- [ ] The app supports light and dark appearance on every screen except the document page and PDF, which are always white paper.

---

## 4. Document list (home)

The document list is the app's home screen. It merges v1's Home and Documents screens: the app opens straight onto the user's documents, in the thumbnail style of Adobe Scan that v1 users liked.

#### LIST-01 · Home is the document list

**Priority:** Must

Launching the app shows the document list titled Documents, with an Owed to you summary, a search field, type filters, the documents and a New button.

**Acceptance**

- [ ] Cold launch lands on the document list with no intermediate screen.
- [ ] There is no separate Home screen, hero banner or Recent Documents list.

#### LIST-02 · Row content

**Priority:** Must

Each document appears as its own card, with a small gap between cards and no dividers (Styling Guidelines 4.1). Each row has: a page thumbnail; the number in secondary text (for example INV-0042; the prefix says the type), or on a draft the type and the word draft (Estimate draft, Invoice draft); the customer name; a second line with job name or address; the status line (LIST-04) under the job line; the total, right-aligned at the top of the row; and, at the far right, a 44-point area that holds the share button on a finished row and stays empty on a draft, so every row's amount lines up in one column (LIST-10). Keeping the amount alone on the right leaves the middle column room for long customer and job names. When the amount and the customer name do not both fit on one line at the current text size (for example a long foreign-currency amount such as MX$12,500.00), the amount moves under the customer name, left-aligned in the middle column, so the name and job are never cut off for the amount's sake; other rows are unaffected (screen 05c).

**Acceptance**

- [ ] A finalized unpaid invoice row shows its thumbnail, INV-0042, the customer, the job line with Unpaid · Due Dec 18 under it, $820.00 at the right, and a share button.
- [ ] José Ortega's draft row has no share button, and its amount lines up with the finished rows' amounts.
- [ ] A finished document with no customer shows the type and number as its title, for example Estimate · EST-0019; a draft with no customer shows No customer yet (screen 07).
- [ ] A draft row shows Estimate draft (or Invoice draft) in place of the number and Draft · Today under the job line.
- [ ] A row for Lucía Ramírez, MX$12,500.00, shows the full name with the amount on the line below it; a $820.00 row keeps its amount on the right.

#### LIST-03 · Thumbnails

**Priority:** Must

Every row shows a thumbnail of the document's first page, in the Adobe Scan style: a small white page (about 58 points wide) drawn from the real document, so the company header, customer name, its own line rows, and on finished documents the total band are visible in miniature. Two documents with different numbers of lines look different. The page has a soft layered paper shadow; this is the only shadow in the list. Finalized documents use a thumbnail generated once at finalize and stored with the document. Drafts show a thumbnail of their live page, regenerated in the background after edits. Draft thumbnails have a dashed outline and a paler band.

**Acceptance**

- [ ] A six-line estimate and a two-line invoice have visibly different thumbnails.
- [ ] Only finished documents show the full-strength total band in their thumbnail; a draft's band is paler.
- [ ] Scrolling a list of 1,000 documents performs no PDF parsing or file writes during row rendering.
- [ ] Editing a draft and returning to the list shows an updated thumbnail within two seconds.

#### LIST-04 · Status line

**Priority:** Must

Each row shows one status as quiet text on a line under the job line: the status word in its status color, followed by a detail in secondary text. No pills, dots or outlined badges in lists. The forms are: Draft · (when it was last edited: Today, Yesterday, then the date); Open · Valid until (date); Expired · (date); Accepted · (date); Declined · (date); Unpaid · Due (date) or Unpaid · Due on receipt; Overdue · (n) days; Paid, with no date (the invoice's own screen keeps the paid date, section 9.2); Void · (date). An open estimate always reads Valid until, never the shorter Until that some golden screens still show. Colors and treatment follow the Styling Guidelines section 7.

**Acceptance**

- [ ] An unpaid invoice due December 18 shows Unpaid · Due Dec 18, with only Unpaid in ochre.
- [ ] An invoice 12 days past its due date shows Overdue · 12 days, with only Overdue in rust.
- [ ] A paid invoice's row reads Paid alone, with Paid in green, whatever day it was paid.
- [ ] Every status line is announced by VoiceOver with its full meaning.

#### LIST-05 · Mark Paid and Mark Unpaid

**Priority:** Must

Unpaid and overdue invoice rows offer Mark Paid in their long-press menu, and the invoice screen has it as its main button. Tapping it marks the invoice paid with today's date. After marking paid, a brief message (for example INV-0042 marked paid · Undo) shows for about five seconds; Undo restores the previous status and total. A Mark Paid button directly on the row is a possible future enhancement (section 27.1), not part of 2.0.

A paid invoice offers Mark Unpaid first in the invoice screen's More menu (screen 31b) and second, after Share, in the paid row's long-press menu (screen 06b); Share stays the paid invoice's main button. Mark Unpaid happens at once, with no confirmation, and shows INV-0041 marked unpaid · Undo for about five seconds (screen 31c). The status is worked out again from the due date: Unpaid · Due (date), or Overdue · (n) days if the due date has passed. The total goes back into Owed to you immediately, in the invoice's own currency (MONEY-03). The paid date is cleared; Undo restores Paid with the original date and the previous total, and marking paid again later records that day. The PAID stamp is no longer drawn on the screen or the next share (PDF-11); copies already sent are not mentioned. Only the current version of a paid invoice offers Mark Unpaid: not void invoices (Void is final, LIFE-06), replaced versions (LIFE-09) or drafts. It is allowed while a new version of the invoice is a draft, and the draft is not changed.

The day Mark Paid recorded can be changed afterwards with Paid On… (LIFE-11), which comes directly after Mark Unpaid in both menus.

**Acceptance**

- [ ] Choosing Mark Paid from the menu changes the status line to Paid and lowers Owed to you by the invoice total, immediately.
- [ ] Tapping Undo on the INV-0042 marked paid message within five seconds restores Unpaid and the previous Owed to you total, with no confirmation.
- [ ] On December 12, choosing Mark Unpaid on INV-0041 (paid Dec 1, due Dec 5) shows no question, changes the status to Overdue · 7 days, makes Mark Paid the main button, adds $1,265.50 back to Owed to you and shows INV-0041 marked unpaid · Undo.
- [ ] Tapping Undo on that message restores Paid · Dec 1, 2026 and the previous Owed to you total.
- [ ] Mark Unpaid on a paid invoice due December 18, on December 12, gives Unpaid · Due Dec 18.
- [ ] A paid row's long-press menu shows Share, Print, Save to Files, Mark Unpaid, Paid On…, Replace with New Version, Duplicate as New Invoice and Void Invoice; void invoices and replaced versions never offer Mark Unpaid.

#### LIST-06 · Owed to you

**Priority:** Must

The top of the list shows the sum of all unpaid and overdue invoice totals, and the count of those invoices. Drafts, estimates, paid and void invoices are excluded. The header shows Owed to you, the total, and a line with the count and how many are overdue (2 unpaid invoices · 1 overdue). When nothing is owed, that line reads No invoices yet if the user has not finalized any invoice yet (drafts do not count), or All invoices paid if they have invoices and every one is paid or void. The list's title is the system's large title, Documents, with the gear (SET-05) (owner, December 18, second part; https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL; this reverses 1.78, which had no large title and a 40 pt owed total). Under it, in order: Owed to you, its total in the Title text style, semibold, with tabular figures, the count line, the filter control (LIST-07) and the rows. When the list is scrolled, the header scrolls away and the bar reads Documents with a line of small text under it: on All, Owed to you, the total and the overdue count (Owed to you $1,460.00 · 1 overdue); on a filter, the filter's name first (Invoices · Owed $1,460.00 · 1 overdue; Unpaid Invoices in the owed view). The part about overdue is left out when nothing is overdue, and the owed part when nothing is owed, so a filter with nothing owed shows its name alone and All shows nothing. Only the overdue count is colored. Scrolling back to the top restores the header. At rest there is no subtitle, since the header shows the same figures. While the header is folded, scrolling back up brings a Top bubble near the bottom of the list that goes back there (LIST-13).

Overdue invoices are not pinned in the list (LIST-09); the overdue count here and this view are how they are found. Tapping the total or its count line (not +1 currency) narrows the list to what is owed: the Invoices filter is selected and only unpaid and overdue invoices show, in every currency, oldest due date first, under a line reading Showing 2 unpaid · Show All (screen 05e). Show All, tapping the header again, or choosing any filter returns to the full list. The owed view is not remembered between launches. When nothing is owed, tapping the header does nothing.

Totals are kept per currency and never converted (MONEY-03). The large total and its count line are for the main currency: the current currency setting if anything is owed in it, otherwise the currency with the most unpaid invoices (ties go to the larger total). When other currencies are also owed, the count line ends with a blue +1 currency (or +2 currencies, and so on). Tapping it expands the header in place with one line per other currency, each showing its total and its count (MX$12,500.00 · 1 unpaid invoice), most invoices first, under a hairline, followed by Show Less. The header starts collapsed every time the list opens, and the folded navigation-bar form always shows the main currency only. With one currency, the header is exactly as above.

**Acceptance**

- [ ] With unpaid invoices of $820 and $640, Owed to you shows $1,460.00 and 2 unpaid invoices.
- [ ] With $1,460.00 owed in USD and one MX$12,500.00 invoice, the header shows $1,460.00 and 2 unpaid invoices · 1 overdue · +1 currency; tapping +1 currency shows MX$12,500.00 · 1 unpaid invoice and Show Less; no figure is converted.
- [ ] With the setting USD, nothing owed in USD, and 2 MXN and 1 EUR unpaid invoices, the large total is the MXN total and the count line ends with +1 currency.
- [ ] Leaving and returning to the list shows the header collapsed again.
- [ ] At the top the large title reads Documents, with the gear, and the owed total is under it; there is no subtitle.
- [ ] Scrolled on All, the bar reads Documents with Owed to you $1,460.00 · 1 overdue under it; on Invoices the line reads Invoices · Owed $1,460.00 · 1 overdue.
- [ ] With nothing owed, the scrolled bar shows no owed line.
- [ ] Scrolling to the top shows the header in full again.
- [ ] With no finalized invoices (drafts do not count), it shows $0.00 and No invoices yet.
- [ ] With invoices that are all paid or void, it shows $0.00 and All invoices paid.
- [ ] With 3 unpaid invoices, tapping Owed to you selects Invoices and shows only those 3, oldest due first, with Showing 3 unpaid · Show All; Show All returns to every invoice.

#### LIST-07 · Type filters

**Priority:** Must

A segmented control filters the list: All, Estimates (or Quotes, TERM-06), Invoices, Drafts. Estimates and Invoices show every document of that type in every status, drafts and Void included, so an estimate draft is under Estimates and an invoice draft under Invoices. Drafts shows drafts of both types, so a draft is also there (owner, December 14; before that the Estimates and Invoices filters left drafts out). The Drafts list has no closing note about numbering (removed in 1.41; screen 07 still draws it).

The owed view (LIST-06) is a temporary narrowing of Invoices, not a fifth filter.

**The bar's title is a second way to choose the filter** (owner, December 18; https://claude.ai/artifact/13V1onnGBEYq9js7YzRE8v; the title's words changed the same day, https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL). The title reads Documents whatever the filter. Once the list is scrolled it is iOS's own title menu, with the system's small chevron after the word: tapping it lists the four filters in the control's order, All Documents, Estimates (or Quotes, from TERM-07), Invoices and Drafts, with a checkmark on the current one (Invoices in the owed view, which is not an item). Choosing one does exactly what its segment does, from anywhere in the list: the rows swap in place without sliding, the choice is remembered, the owed view ends, and with search text it filters the results. The segments and the menu are one state. Once the control has scrolled away, the line under the title names the filter (LIST-06). VoiceOver reads the large title as Documents, heading.

**Acceptance**

- [ ] Each filter shows exactly the documents described, combined with any search text.
- [ ] José Ortega's estimate draft shows under All, Estimates and Drafts, and not under Invoices.
- [ ] The selected filter is remembered on that device between launches.
- [ ] Choosing Invoices in the control makes the bar read Invoices; choosing Drafts from the title's menu shows the drafts, the bar reads Drafts and the control shows Drafts.
- [ ] With Quote chosen, the title menu says Quotes.
- [ ] Choosing Invoices from the title menu selects the Invoices segment, and the title still reads Documents.
- [ ] After tapping the owed total the title reads Unpaid Invoices; All Documents from its menu returns to the full list.

#### LIST-08 · Live search

**Priority:** Must

Search filters the list as the user types. It matches, in part and ignoring case and accents: customer name, job name, address, customer phone, customer email, document number, line descriptions and notes. When a document matches only in a line description or its notes, its status line shows what matched in place of the status (Line: Exterior screws and hardware, or Notes: and the matching words) (screen 08b). Documents that match in the customer, job, address, phone, email or number come first.

**Words, numbers, phones and totals** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). What is typed is split into words, and a document matches when every word is found, in any order and across fields: rosa stair finds Rosa Kettering's Back stair repair. One word that is not found means no match. A document comes first when every word is in its customer, job, address, phone, email or number; otherwise its row names the first line or note that holds one of the words. A number is also found without its hyphen or its leading zeros: INV0042 and INV42 find INV-0042. A phone is found by its digits however it was typed or stored: 5155550163 and 515 555 0163 find (515) 555-0163. A finished document is also found by its total, as plain digits with the currency's decimals (820 and 820.00 find $820.00); a draft is not, and a total never puts a document first. Choose an Estimate searches the same way (NEW-04).

**Acceptance**

- [ ] For customer Rosa Kettering at 803 Sorrel Ct, typing ros, SORREL or 0042 finds the document after each keystroke.
- [ ] Typing jose finds a customer named José.
- [ ] Search applies within the selected filter.
- [ ] Typing screws finds INV-0042 and EST-0017, whose lines read Exterior screws and hardware, and each row's status line reads Line: Exterior screws and hardware.
- [ ] Typing deposit finds a document whose notes mention a deposit, with Notes: in its status line.
- [ ] Tapping the search field brings up the keyboard, and typing Rosa finds Back stair repair.
- [ ] Typing rosa stair, or stair rosa, finds Back stair repair; rosa porch finds nothing.
- [ ] Typing rosa screws finds it too, with Line: Exterior screws and hardware in its status line.
- [ ] INV0042 and INV42 find INV-0042.
- [ ] 5155550163 and 515 555 0163 find a customer whose phone reads (515) 555-0163.
- [ ] 820.00 finds a finished document totaling $820.00, and not a draft with the same total.

#### LIST-09 · Sort order

**Priority:** Must

The list is sorted by recent activity: the document the user last did something to is on top (screen 05). The things that move a document to the top are creating it, finalizing it, Mark Paid or Mark Unpaid, marking it accepted, declined or open again, Void, finalizing a new version (the new version takes the place at the top), restoring it from Recently Deleted, and leaving a draft's editor after changing it. Things that just happen do not move it: becoming Overdue or Expired as dates pass, opening or previewing it, sharing it, and sync that brings no change.

A draft moves once, when the user leaves its editor after a change, not on each autosave; on iPad, with the list beside the editor, its row stays where it is until the editor closes. Undo after Mark Paid, Mark Unpaid, marking accepted, declined or open again, deleting a draft or an estimate, or making an invoice from a draft estimate puts the row back where it was. Changes made on another device move rows by when the change was made, with a short animation, and never while the user's finger is on the list; the list never scrolls by itself. When two documents have the same time, the newer number comes first, so every device shows the same order.

The All, Estimates, Invoices and Drafts filters and search results all use this order. The Owed to you view keeps oldest due date first (LIST-06). Overdue invoices are not pinned to the top; the header's overdue count and the Owed to you view cover them.

**Acceptance**

- [ ] Marking an older invoice paid moves it to the top (screen 09).
- [ ] Editing José Ortega's draft and going back to Documents shows it at the top; typing in it does not move it while the editor is open.
- [ ] An invoice that becomes Overdue overnight stays where it was.
- [ ] Opening, previewing or sharing INV-0041 does not move it.
- [ ] Tapping Undo on INV-0042 marked paid returns it to its earlier place.
- [ ] Finalizing INV-0042 v2 puts INV-0042 v2 at the top.
- [ ] Marking INV-0041 paid on an iPad moves it to the top on the iPhone after sync, without moving rows under a finger on the list.
- [ ] The Invoices filter and a search for Rosa list matching documents in the same relative order as All.

#### LIST-10 · Row actions

**Priority:** Must

Tapping a row opens the document: a draft opens in the editor and a finalized document opens its PDF view. A long press or menu offers the actions allowed for that document's state (see section 9). On a finished row Print comes right after Share (SEND-07), then Save to Files (SEND-15); a draft's row menu has neither, because a draft never prints and is never saved as a file. A finished row has a share button at its right that sends the finished PDF without opening the document. A draft row has none, because a draft has no number or PDF to send: its space is kept, empty and not tappable, so the amounts line up; nothing takes its place (owner, December 16; option A on the Draft rows page, https://claude.ai/artifact/4p7Z7wdfWi1UxZ3hWo2mqU). A draft is only previewed, from the editor or Finalize in its row menu (SEND-01). Document rows have no swipe actions in 2.0; lines in the editor keep swipe to delete (EDIT-08).

**Acceptance**

- [ ] Tapping a draft opens the editor; tapping a finalized document opens its PDF view.
- [ ] A finished row's share button opens the share sheet with the finalized PDF without opening the document.
- [ ] A draft row shows no share button; its amount lines up with the finished rows' amounts.
- [ ] INV-0042's row menu shows Share, Print, then Save to Files; José Ortega's draft row menu has none of the three.

#### LIST-11 · Empty states

**Priority:** Must

Empty states explain the current view in one line and offer the next action, in the space where content would appear, using the wording in the Styling Guidelines section 9: first launch (No documents yet, with New Estimate, New Invoice and View Sample Invoice), no drafts, no finished estimates, no finished invoices, no search results (No documents match "text"), and Choose an Estimate with nothing to invoice from (No estimates without invoices, or No estimates yet, with New Estimate and New Blank Invoice; NEW-04). The Estimates filter with nothing finished shows No estimates yet, Estimates appear here., and a New Estimate button (No quotes yet, Quotes appear here., New Quote when Quote is chosen, TERM-07). The Invoices filter shows No invoices yet, Invoices appear here., and a New Invoice button. Both use the same white card as first launch, with one miniature page above the title; the Estimates card has View Sample Estimate under its button and the Invoices card has View Sample Invoice (SAMPLE-01). Each button starts that document directly. The Drafts filter with no drafts uses the same card with one miniature page: No drafts, Estimates and invoices you start but don't finish appear here., New Estimate and New Invoice, with no sample link (owner, December 16). (Owner, December 14, replacing the December 13 decision that these two filters stay blank.)

**Acceptance**

- [ ] A fresh install shows the first-run empty state, not an empty table.
- [ ] Searching for text that matches nothing shows No documents match with the search text quoted.
- [ ] With no finished estimates, the Estimates filter shows No estimates yet and New Estimate; with no finished invoices, Invoices shows No invoices yet and New Invoice; with no drafts, Drafts shows No drafts with New Estimate and New Invoice, and no View Sample Invoice.
- [ ] Every empty-state card (first launch, Drafts, Estimates, Invoices, and Choose an Estimate's two) shows one miniature page (owner, December 15).
- [ ] Choose an Estimate with nothing to invoice from shows No estimates without invoices, or No estimates yet with no estimates at all, each with New Estimate and New Blank Invoice (NEW-04).

#### SAMPLE-01 · Sample Estimate and sample invoice

**Priority:** Could

The Estimates empty state offers View Sample Estimate (View Sample Quote when Quote is chosen, with the title and labels to match, TERM-07), which opens the Styling Guidelines sample job (Brindle Falls Woodworks, Rosa Kettering, Back stair repair, $820.00) as a read-only document with its PDF preview, shown in the user's current currency with the same figures. Sample documents are never added to the user's list and never synced. A sample may show an example number for display (for example EST-0017), but it never uses or advances the user's numbering; this is the only document that shows a number without being finalized. Its preview has no Finalize button, and the sample has no Print (SEND-07). The sample opens under a banner reading This is an example. It isn't saved to your documents and never gets a number., and its one button is Start Your First Estimate (Start Your First Quote), which closes the sample and opens a new estimate (screen 04). Once the user has documents of their own, the button reads New Estimate (New Quote).

**Acceptance**

- [ ] View Sample Estimate on the empty Estimates filter opens the sample job; the document count stays unchanged.
- [ ] View Sample Invoice on the first-launch card or the empty Invoices filter (never Drafts, LIST-11) opens Sample Invoice for the same job at $820.00, numbered INV-0017, with Start Your First Invoice.
- [ ] Settings › About has no sample row.
- [ ] Sample Invoice offers no Print.

**Sample Invoice (added in 1.43).** The same sample job is also offered as an invoice: same business, customer, job, lines and $820.00 total, shown as INV-0017, dated December 8, 2026 and due 15 days later, under the title Sample Invoice with the heading Amount due and the same banner. Its one button is Start Your First Invoice (New Invoice once the user has documents), which closes the sample and opens a new invoice. The first-launch card and the Invoices and Drafts empty states offer it as View Sample Invoice (LIST-11); its Start Your First Invoice opens a new invoice. Only the Estimates empty state keeps View Sample Estimate (View Sample Quote). The sample is reached only from these empty states; Settings has no sample row (owner, December 15). The sample invoice follows every rule above: never saved, never synced, never uses a number, no Finalize.

#### LIST-13 · Back to the top

**Priority:** Should

A small Top bubble takes the list back to its top (owner, December 16; option B on the Back to top bubble page, https://claude.ai/artifact/Pg9QyoLHd8mgq96ZA5ybMz, after the pattern in Spotify's episode lists). It replaces the Top button that sat in the navigation bar; the bar's leading side is now empty while the list is scrolled, and the folded title and Owed to you line stay as they are (LIST-06).

- **Look:** a native floating button in iOS's own glass material, the same family as the bottom bar that holds Search and New, with the arrow.up symbol and the word Top in the action blue, semibold. Never filled, never the arrow alone.
- **Where it can appear:** only on the Documents list, only while the list is scrolled past the Owed to you header (folded into the bar, screen 05b).
- **When it appears:** as soon as the person begins to scroll back up, wherever they are in the list, about 16 points of upward movement (owner, December 16, after trying it: it seemed to show only at the bottom). Small wobbles don't count, scrolling down never shows it, and the list bouncing back on its own from its end is not scrolling up.
- **When it leaves:** when the person scrolls down again, when the list reaches the top, when it is tapped, or about 1.5 seconds after the list comes to rest (owner, December 18, option B; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv). The count starts when the list stops moving, once coasting ends, not when the finger lifts; it matches the rhythm of iOS's scroll indicator and still gives a thumb that just flicked time to reach it. A finger touching the list holds the bubble, and any upward scroll restarts the count. The time is one constant, tuned between 1 and 2 seconds on a real iPhone. The scroll a tap starts does not bring it back.
- **Motion:** it fades in and out in about 0.2 seconds, like the Undo message, and never slides. With Reduce Motion it appears and goes at once.
- **Tapping it** stops a list that is still coasting and scrolls to the true top, so the Owed to you header and the Settings gear (SET-05) show in full. It only scrolls: the filter, the search text, the Owed to you view and any selection stay as they are. With Reduce Motion the list jumps.
- **Where it sits:** centered in the list's column, just above the bottom bar, clear of the home indicator. On iPad and iPhone Duo it sits at the bottom of the list column, never in the document column. It is placed by the safe area and the bar, never by device measurements (ADAPT-05).
- **The Undo message wins** the same spot: while one shows, the bubble is hidden and doesn't appear.
- **Search:** hidden while the keyboard is up; once it is down, the same rules apply to the results.
- **Other screens:** hidden whenever the list is not the screen in view (the New sheet, Settings pushed over the list, a document open in compact width). Choose an Estimate, Previous Versions and Recently Deleted have no Top control.
- **VoiceOver:** direction means little there, so while VoiceOver is running the bubble shows whenever the header is folded away. Its label is Scroll to top, and it comes after the rows and before the bottom bar. Voice Control answers to Top and Scroll to top.
- Tapping the status bar still scrolls the list to the top, as iOS does by default.

**Acceptance**

- [ ] Scrolling down the Documents list shows no Top bubble.
- [ ] Scrolling partway down the list, past the Owed to you header but short of the end, and then starting back up shows the Top bubble above Search and New.
- [ ] Reaching the end of the list and letting it bounce back shows no bubble.
- [ ] Tapping it shows the Owed to you header and the gear in full, and the bubble goes.
- [ ] Scrolling down again hides it.
- [ ] After the list stops coasting, the bubble goes about 1.5 seconds later.
- [ ] While a finger rests on the list, it stays.
- [ ] At the top of the list there is no bubble.
- [ ] While an Undo message shows, the bubble doesn't.
- [ ] Tapping it doesn't change the filter, the search text or the Owed to you view.
- [ ] Tapping the status bar also scrolls the list to the top.
- [ ] With VoiceOver on, the bubble is available whenever the header is folded away, labeled Scroll to top.

#### LIST-12 · Scale

**Priority:** Must

The list stays responsive with 5,000 documents.

Measured with 5,000 documents on the test Mac, not on an iPhone (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj): a search that narrows the list answers in 7 to 27 ms, with several words, a number form or a line description. A word that every document holds takes about 190 ms, which is what loading the whole list costs; nothing is narrowed, so there is nothing for search to save. The measurement on an iPhone 13-class device is still to be made (PERF-03).

**Acceptance**

- [ ] With 5,000 documents, search results update within 100 ms of each keystroke on an iPhone 13-class device.

---

## 5. Creating documents

#### NEW-01 · New button

**Priority:** Must

A prominent New button on the document list opens a sheet with three choices: New Estimate, New Invoice and Invoice from an Estimate, plus Cancel. The sheet opens at half height and cannot be dragged taller, since the choices fit; it grows to full height only for the list of estimates (NEW-04). (Owner, December 14.)

**Acceptance**

- [ ] Tapping New shows the three choices, each with a one-line explanation.
- [ ] Cancel closes the sheet and creates nothing.

#### NEW-02 · Blank estimate or invoice

**Priority:** Must

New Estimate and New Invoice open the editor on a new, empty document of that type.

**Acceptance**

- [ ] The editor opens with the company header, an empty customer field and no lines.

#### NEW-03 · No empty records

**Priority:** Must

A new document is saved only once the user enters something meaningful (a customer, a job detail, a note or a line). Leaving a new document untouched creates nothing.

**Acceptance**

- [ ] Opening New Invoice and leaving immediately leaves the document count unchanged.
- [ ] Entering only a customer name and leaving creates one draft.

#### NEW-04 · Invoice from an Estimate

**Priority:** Must

Invoice from an Estimate (Invoice from a Quote when Quote is chosen, TERM-06) opens a Choose an Estimate list (Choose a Quote) with its own live search (owner, December 15, option F). Each row shows customer, job, number or Draft, total and status.

- **Two groups.** The main list holds the estimates the user can bill now, plus those whose invoice is still a draft. Estimates already invoiced sit behind an Already Invoiced button at the end of the list, styled like a list row: the label in action blue, the count and a chevron. Tapping it opens the group in place, like a folder, with its estimates under it; tapping again closes it. It starts closed every time the picker opens and is hidden when its count is 0. It uses the native collapsible section and respects Reduce Motion.
- **Which estimate goes where.** Only the current version of each estimate is considered. An invoice counts when it is linked to any version of that estimate number; a live invoice is any that is not void (and not deleted). With no live invoice, or only void ones, an estimate is in the main list with its usual status line (Open · Until Dec 31, Expired · Dec 1, Accepted · Nov 18, Declined · Nov 30, Draft · Today) and choosing it creates an invoice draft and opens it. When its only live invoice is a draft, it stays in the main list as Open · Invoice draft, and choosing it reopens that invoice draft in the editor where it was left: nothing is created, no question is asked and the picker closes. When it has a finalized invoice (Unpaid, Overdue or Paid), it is in Already Invoiced as Accepted · INV-0042 (Declined · INV-0042 for a declined estimate). An earlier version (Replaced), a new version still in draft (its current version is listed in its place), anything in Recently Deleted and the sample estimate never appear. Estimates move between the groups by themselves: finalizing an invoice draft moves its estimate to Already Invoiced, and voiding the last live invoice moves it back.
- **Order.** The main list is most recent first, draft estimates by last edit. Already Invoiced is ordered by the date of the most recent live invoice, newest first.
- **Search.** Search looks through both groups. While searching, the main list's matches come first, then an Already Invoiced heading with its matches, open whatever the button's state. When nothing matches, No documents match "text" shows (LIST-11).
- **Nothing to invoice from.** On the white card with one miniature page (LIST-11): with nothing in the main list but some estimates already invoiced, No estimates without invoices · Estimates you haven't invoiced appear here., with New Estimate (filled) and New Blank Invoice (secondary), the same width, and the Already Invoiced button below the card (screen 11e). With no estimates at all, No estimates yet · Make an estimate first, or start an invoice from scratch., with the same two buttons and no Already Invoiced button (screen 11f). New Estimate closes the picker and opens a new estimate; New Blank Invoice closes it and opens a new, empty invoice. With Quote chosen: No quotes without invoices · Quotes you haven't invoiced appear here. · New Quote · No quotes yet · Make a quote first, or start an invoice from scratch.
- **Unchanged.** The New sheet always offers Invoice from an Estimate, even when the picker will be empty. On iPad and iPhone Duo the picker is the same sheet, with the group opening in place.

An estimate whose earlier invoice was voided can be chosen again. Choosing a declined estimate, here or with Start Invoice (NEW-06), first asks EST-0018 was declined. Start an invoice anyway?, with the message When you finalize the invoice, EST-0018 is marked Accepted. (LIFE-10), and Start Invoice and Cancel. Declined estimates are never blocked.

A draft estimate can be chosen, and it is finalized and accepted on the way. Choosing it first shows an action sheet (screen 11c): Finalize and accept this estimate? Starting an invoice from a draft finalizes José Ortega's estimate as EST-0019 and marks it Accepted. You can still make a new version of it later., with Finalize, Accept and Start Invoice and Cancel. Confirming finalizes the estimate (number, issue date, stored PDF, as LIFE-01), marks it Accepted with today's date, and opens the invoice draft linked to it (Re: EST-0019). The invoice opens with a brief message, EST-0019 finalized and accepted · Undo, for about five seconds (screen 14e). Undo removes the invoice draft entirely (not to Recently Deleted), returns the estimate to a draft exactly as it was, and goes back to Choose an Estimate. The number EST-0019 is free again and Next Number goes back to where it was, so the next estimate finalized takes EST-0019 (NUM-06); if another estimate was finalized in between, the number is still free and Next Number is left alone. Undo is gone once the message disappears, the invoice is edited or the user leaves; after that the estimate stays finalized, and it can be marked Open again from its menu (LIFE-03). Cancel in the action sheet changes nothing.

An estimate in Already Invoiced shows its invoice in its status line, in place of the date: Accepted · INV-0042 (screens 11b and 11d). Choosing it, here or with Start Invoice (NEW-06), first shows an action sheet (screen 11b) titled EST-0017 already has INV-0042, with a message that names the invoice's status and amount, and Open INV-0042, Start Another Invoice and Cancel, in that order (owner, December 16):

| Existing invoice | Message |
| --- | --- |
| Finalized, unpaid | INV-0042 is Unpaid, $820.00. Another invoice would bill Rosa Kettering a second time for this job. |
| Finalized, overdue | INV-0042 is Overdue, $820.00. Another invoice would bill Rosa Kettering a second time for this job. |
| Paid | INV-0042 was paid on Dec 1. Another invoice would bill Rosa Kettering a second time for this job. |
| Still a draft | It isn't finalized yet. Open it to keep working, or start a separate invoice. |

When the most recent live invoice is a draft (a second invoice started after a finalized one), the title reads EST-0017 already has an invoice draft and the first button is Open Draft. With no customer name the message reads "would bill your customer a second time". The amount is the invoice's stored total in its own currency (MONEY-03, SYNC-06), and the date is written as status lines write it. With more than one invoice, the most recent is named. Open opens that invoice and creates nothing. When the estimate is also declined, only this sheet shows. A second invoice from the same estimate is allowed, for deposit and final invoices or a job billed in stages.

**Acceptance**

- [ ] The picker lists only estimates and searches them as the user types.
- [ ] EST-0017, invoiced as INV-0042 (Unpaid), is not in the main list; it appears after tapping Already Invoiced, and choosing it shows "EST-0017 already has INV-0042", "INV-0042 is Unpaid, $820.00. Another invoice would bill Rosa Kettering a second time for this job.", Open INV-0042, Start Another Invoice and Cancel.
- [ ] EST-0012, whose only invoice is a draft, is in the main list with "Open · Invoice draft"; choosing it opens that invoice draft and creates nothing.
- [ ] Finalizing EST-0012's invoice draft moves EST-0012 to Already Invoiced.
- [ ] The Already Invoiced button shows its count, starts closed each time the picker opens, opens and closes in place, and is hidden when the count is 0.
- [ ] Searching "rosa" shows EST-0017 under an Already Invoiced heading.
- [ ] With every estimate invoiced, the picker shows "No estimates without invoices", New Estimate, New Blank Invoice, and the Already Invoiced button.
- [ ] With no estimates at all, the picker shows "No estimates yet", New Estimate and New Blank Invoice, and no Already Invoiced button.
- [ ] An earlier version, a new version still in draft, a document in Recently Deleted and the sample estimate never appear in the picker.
- [ ] With Quote chosen, the empty state reads "No quotes without invoices" and the button reads New Quote.
- [ ] Choosing an estimate opens a new invoice draft in the editor.
- [ ] Choosing a declined estimate asks first and says it will be marked Accepted when the invoice is finalized; Cancel creates nothing.
- [ ] Choosing José Ortega's estimate draft shows the action sheet; Finalize, Accept and Start Invoice makes it EST-0019, Accepted · today, and opens an invoice draft with the same lines and Re: EST-0019.
- [ ] Undo on EST-0019 finalized and accepted removes the invoice draft, shows José Ortega's estimate as a draft again, and the next estimate finalized is EST-0020.
- [ ] After the message is gone, EST-0019 stays finalized and Accepted even if the invoice draft is deleted.
- [ ] Open INV-0042 in that action sheet opens the invoice and creates nothing.
- [ ] Start Another Invoice on EST-0017 opens a second invoice draft from it.
- [ ] After INV-0042 is voided, EST-0017 is back in the main list as "Accepted · Dec 4" and is chosen without a question.

#### NEW-05 · What converting copies

**Priority:** Must

The new invoice copies the customer name, all job details, notes, the currency (MONEY-03) and every line (description, category, unit, quantity, price, taxable flag) in order. It gets its own identity, line identities, dates and, at finalize, its own INV number. It records the source estimate. A draft source is finalized and accepted first (NEW-04).

**When the tax setting changed since the estimate** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). The invoice draft uses the current tax setting, so it can total differently from the estimate the customer accepted. When the invoice is made from a finalized estimate and the tax it would use differs from the estimate's stored rate or label, a line under the totals, never printed, shows both, with one button in action blue that switches this draft to the estimate's tax. It is the line a version draft has for its original's tax (LIFE-04), in the other direction:

| The estimate | The setting now | The line | Button |
| --- | --- | --- | --- |
| Taxed | Another rate, same label | EST-0019 was $820.00 with Sales tax (6%). This invoice uses 7%. | Use 6% |
| Taxed | Another label | EST-0019 was $820.00 with Sales tax (6%). This invoice uses IVA (7%). | Use Sales tax (6%) |
| No tax | Tax on | EST-0019 was $820.00 with no tax. This invoice uses Sales tax (7%). | Remove Tax |
| Taxed | Tax off, or on with no rate | EST-0019 was $820.00 with Sales tax (6%). This invoice has no tax. | Add Sales tax (6%) |

The amount is the estimate's stored total. The default stays the current setting. The line goes once the user chooses, and it does not show while the draft's lines differ from the estimate's (the same values in the same order), because the totals then no longer correspond. After choosing, the draft holds the estimate's tax the way a version draft holds its original's (TAX-05), and the line reads Tax rate from EST-0019, 6%. (or No tax, as on EST-0019.) with the button that goes back to the setting: Use 7%, Remove Tax or Add Sales tax (7%). Both buttons are Nothing in Undo or ask first (section 9.2): the button beside the line is the way back.

**When the estimate has a newer version** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). An invoice draft keeps the lines it was copied with. When its estimate has since been replaced by a newer finalized version, one quiet line above the page, never printed, reads EST-0019 has a newer version, v2. There is no button: the lines are the user's to change.

**Acceptance**

- [ ] Converting an estimate totaling $780.00 produces an invoice draft totaling $780.00 with the same lines in the same order.
- [ ] Changing a line on the invoice leaves the estimate and its PDF unchanged.
- [ ] The invoice PDF shows Re: EST-0012 when its source estimate has that number.
- [ ] With EST-0017 finalized with no tax and the setting now Sales tax at 7%, a new invoice draft from it shows "EST-0017 was $820.00 with no tax. This invoice uses Sales tax (7%)." and totals $841.70; Remove Tax makes the total $820.00, and the line then reads "No tax, as on EST-0017." with Add Sales tax (7%).
- [ ] With an estimate finalized at 6% and the setting now 7%, the line offers Use 6%; the draft stays at 7% until it is tapped.
- [ ] Changing a line on the invoice draft removes the line about the estimate's tax.
- [ ] After EST-0019 v2 is finalized, an invoice draft started from EST-0019 shows "EST-0019 has a newer version, v2." and keeps its lines.

#### NEW-06 · Start Invoice from a finalized estimate

**Priority:** Must

A finalized estimate's PDF view has a Start Invoice action that performs the same conversion as NEW-04 and NEW-05. It asks first for a declined estimate, or for one that already has an invoice that is not void, including an invoice still in draft: then the sheet offers Open Draft and Start Another Invoice. Both questions use the same wording as the picker's (NEW-04): the title states the case and the message says what a second invoice would do, or that a declined estimate is marked Accepted when the invoice is finalized. This is the way to start a second invoice from an estimate whose invoice is still a draft; the picker reopens that draft instead (NEW-04).

**Acceptance**

- [ ] Start Invoice and the picker produce identical drafts from the same estimate.
- [ ] Start Invoice on EST-0017 shows the same title and message as the picker; Open INV-0042 opens the invoice.
- [ ] Start Invoice on a declined EST-0016 says "When you finalize the invoice, EST-0016 is marked Accepted."

#### NEW-07 · Duplicate

**Priority:** Should

Any document can be duplicated as a new draft of the same type, copying the same fields as NEW-05, from the list row's menu (screen 06), or from the More menu of a finished document or an earlier version (LIFE-09).

The menu item names its result: Duplicate as New Invoice, Duplicate as New Estimate or Duplicate as New Quote, by the document's type and the word chosen in Settings now, because the copy is a fresh draft (TERM-05): with Quote chosen, EST-0018's menu reads Duplicate as New Quote. A void invoice's button reads the same (screen 32). This separates it from Replace with New Version, which sits beside it (owner, December 17). Duplicate in the line sheet (LINE-13) is another action and keeps its name.

It offers two choices, in a standard submenu under that title (owner, December 18, option C; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv): **For Rosa Kettering**, by the original's customer name, and **For a New Customer**. Both uses are real: repeat work for the same customer, and a priced job reused for someone new, where the old customer's phone, email and address would otherwise stay on the new customer's document. The choices are the same everywhere Duplicate appears: the row menu (screen 06), the More menu of a finished document, an earlier version's More menu (LIFE-09) and a void invoice, whose own button opens the same two choices. Long names are cut by the system with an ellipsis. When the original has no customer name there is nothing to choose: one plain Duplicate as New Invoice item, as before. Either choice acts at once, whatever the original's status, and never asks (section 9.2). Command-D duplicates for the same customer (ADAPT-04). VoiceOver reads Duplicate as New Invoice, then For Rosa Kettering or For a New Customer.

The copy is a fresh draft. For the same customer it keeps the customer, job details, notes, currency and every line with its taxable flag. For a New Customer clears the customer name, phone, email and address and keeps the rest, and the draft opens with the cursor in the customer name, suggestions ready (EDIT-03). Either takes today's date and the default due or valid-until date (DATE-02, DATE-04), never the original's picked date. It has no number, no version label, no source estimate and no link to the original. A brief New draft copied from INV-0042 · Undo message shows; Undo removes the copy and returns to what was open before: the original's screen when it was duplicated from there, or the list when it was duplicated from a row (owner, December 14). When the original is a draft with no number, the message reads Draft copied · Undo.

**Acceptance**

- [ ] INV-0042's menus read Duplicate as New Invoice; EST-0018's read Duplicate as New Estimate, or Duplicate as New Quote with Quote chosen.
- [ ] Duplicate as New Invoice on INV-0042, paid or unpaid, asks nothing and opens a new invoice draft with the same lines and no number, with New draft copied from INV-0042 and Undo.
- [ ] Duplicating a draft with no number shows Draft copied with Undo.
- [ ] Duplicate as New Estimate, the longest label, shows in full in the row menu at the largest text size.
- [ ] Duplicating INV-0042 v2, whose due date was picked as Dec 18, gives a draft dated today with the default due date, the same currency and lines, and no version label.
- [ ] Undo on New draft copied from INV-0042 removes the copy.
- [ ] Duplicating INV-0039 from its own screen and tapping Undo returns to INV-0039, not to the list.
- [ ] INV-0042's row menu shows Duplicate as New Invoice with For Rosa Kettering and For a New Customer.
- [ ] For a New Customer opens a draft with no customer name, phone, email or address, the job name Back stair repair, the same three lines and $820.00, and the cursor in the customer name.
- [ ] For Rosa Kettering opens a draft with the customer, phone, email and address kept.
- [ ] Undo after either removes the copy and returns to where it was duplicated from.
- [ ] Duplicating a draft with no customer shows one Duplicate as New Invoice item with no choices.
- [ ] Command-D duplicates for the same customer.

---

## 6. The editor

The editor shows the document as a page that looks like its PDF. Lines on the page are read-only text, exactly as the customer will see them. Tapping a line opens the line sheet, where editing happens with large fields. This keeps the document-shaped editor v1 wanted while avoiding cramped inline fields and keyboard problems.

### 6.1 The page

#### EDIT-01 · Page layout

**Priority:** Must

The editor shows a white page containing, in order: the company header; the document type, number (or Draft) and date; Prepared for (estimate) or Billed to (invoice) with the customer name; Job Details; the due date (invoice) or valid-until date (estimate); the Description and Amount table of lines; Add Line; Subtotal, Tax and Total; and Notes.

On wide screens the editor page is never wider than the real page at actual size (612 points for US Letter, 595 for A4) and is centered in its pane, so it lines up with what Preview shows (ADAPT-02, SEND-12). Its text does not scale; it is an editing surface, not the PDF.

**Acceptance**

- [ ] The page shows the same content, in the same order, with the same labels and totals as the PDF. Its layout is the editor's own (large type, Description and Amount with a detail line under each description) whichever template is chosen.

#### EDIT-02 · Top bar

**Priority:** Must

The top bar has Back (to Documents), the document type as title and the More menu. Preview is a full-width tinted glass button at the bottom of the editor, with Describe the Job as a glass button beside it (VOICE-01; screens 12 to 14).

Its More (•••) menu holds Preview, then Delete Draft in a section of its own, and nothing else (owner, December 17; screen 14c to be redrawn). Preview there does exactly what the bottom button does: it is unavailable with no line (VAL-01), and it goes to and marks a line or total that is too large (VAL-02). The bottom button stays the main way in and does not move; while a field has the cursor it makes room for the keyboard, and the menu's Preview is still there. Preview's own More menu holds only Delete Draft (SEND-01). Duplicate is in the list row's menu (NEW-07).

While a field on the page has the cursor (the customer name, the Job Details fields or Notes), a checkmark button sits in the top bar after More, drawn in the system's confirm style and read by VoiceOver as Done; tapping it ends editing, and it goes when no page field has the cursor. There is no bar over the keyboard for the page's fields, and no Done button on one; the one exception is Customer Email's domain buttons, until an @ is typed (EDIT-16). Editing also ends with the return key on single-line fields (EDIT-03, EDIT-04), a tap on any part of the page that is not a field, or scrolling the page. Tapping a line still opens it (owner, December 17, editor fixes; canvas Estimate editor: fixes and ideas).

**Acceptance**

- [ ] Preview is enabled whenever the document has at least one line.
- [ ] With the cursor in the customer name, Notes or a Job Details field, the top bar shows the checkmark and no bar sits over the keyboard; tapping it puts the keyboard away and keeps what was typed.
- [ ] Tapping the totals or the table header while typing on the page puts the keyboard away.
- [ ] The editor's More menu shows Preview and Delete Draft, in that order, in two sections.
- [ ] With no line, Preview in the menu is unavailable; with a line too large, it marks and opens that line as the button does.

#### EDIT-03 · Customer name

**Priority:** Must

The customer name is typed directly on the page in a single field. It is optional. As the user types, customer names from their own documents (drafts and finished, not deleted) that match are suggested under the field, most recently used first, up to three, without duplicates. Choosing one fills the name and, when those fields are empty, the customer phone and email from that customer's most recent document; the address is never filled, because each job may be somewhere different. The name is printed on the page at 16 points, bold, one step above the lines, with a tap target of at least 44 points. While the name field has focus, a Choose from Contacts button (the person symbol, 44 by 44 points, read as Choose from Contacts) sits at the end of the field, so it takes no space on the page otherwise; the suggestions under the field are past customers only, up to three, one line each: the name in semibold, then the job and number in gray, cut off at the end when they do not fit (owner, December 16; screen 12b to be redrawn). The button opens the iPhone's own contact picker, which needs no Contacts permission; choosing a person fills the name, and the phone (mobile first) and email where those are empty, never the address. The app keeps no copy of the user's contacts. Nothing is kept outside the documents themselves: there is no customer list (2.3). The return key reads done and ends editing; there is no bar over the keyboard (EDIT-02).

**Acceptance**

- [ ] Typing a name updates the page and the list row; leaving it blank is allowed everywhere.
- [ ] With Rosa Kettering on an earlier invoice with a phone and email, typing Ros suggests Rosa Kettering; choosing it fills the name, phone and email, and leaves the address empty.
- [ ] Choosing a suggestion never replaces a phone or email the user already typed.
- [ ] Choose from Contacts opens the system contact picker with no permission prompt; picking a contact fills name, phone and email.
- [ ] The Choose from Contacts button shows only while the name field has focus, and no Contacts row appears among the suggestions.
- [ ] Typing a name and pressing return puts the keyboard away and keeps the name.

#### EDIT-04 · Job Details

**Priority:** Must

Below the customer name, a Job Details row is collapsed by default, and the whole row is one button (VoiceOver: Job Details, Collapsed or Expanded). Collapsed with something filled in, it shows the filled fields in page ink, the job name on the first line and the address on the second (or the phone and email when there is no address), with a pale blue Job Details capsule and a down chevron on the right. Collapsed and empty, it shows only the capsule, reading Add Job Details; there is no hint text (owner, December 16, reversing the hint decided in 1.36). Expanded, the four optional fields, Job Name, Address, Customer Phone and Customer Email, sit together in one pale box headed Job details · optional, with a Hide capsule and an up chevron (screens 12, 12b, 12c to be redrawn). Coming back from Preview with Show or Fix Them First closes it even if it was left open, because the user came back for a line (SEND-01, SEND-10; owner, December 16); Edit leaves it as it was. The phone is formatted for the device region as the user types (any other characters are kept as typed). The phone keypad has no letters, so in the North American plan the digits typed past a full number are its extension, up to six: 515555016312 shows (515) 555-0163 ext. 12, and deleting them leaves the number (owner, December 18). An email that does not look like an address (no @ or no dot after it) shows Check this email under the field; nothing is blocked. The return key ends editing in Job Name, Address and Customer Email; the phone pad has no return key, so the top bar's checkmark, a tap on the page or a scroll ends it there (EDIT-02). No bar sits over the keyboard.

**Acceptance**

- [ ] With job name Kitchen remodel and address 803 Sorrel Ct, the collapsed row shows Kitchen remodel above 803 Sorrel Ct, and the Job Details capsule.
- [ ] An empty draft shows only Add Job Details; tapping it opens the box, and Hide closes it.
- [ ] Phone uses the phone keyboard and email uses the email keyboard.
- [ ] With the cursor in Customer Phone, the top bar's checkmark ends editing.
- [ ] A US phone typed as 5155550163 shows (515) 555-0163; an email without @ shows Check this email under the field and does not block preview or finalize.
- [ ] A US phone typed as 515555016312 shows (515) 555-0163 ext. 12; one that already reads ext 4 or x4 is kept as typed.
- [ ] Only filled-in fields appear on the PDF.

#### EDIT-05 · Address entry

**Priority:** Should

The Address field offers address suggestions as the user types, in a list under the field. Matching addresses from the user's own documents (drafts and finished, not deleted) come first, most recently used first and without duplicates; below them come suggestions from Apple's address search (MapKit), weighted to the device's region with no location permission. Choosing one fills the field. Typing a free-form address is always allowed. Without a network connection only the user's own addresses are suggested, and nothing shows an error. Return ends editing, as in the other Job Details fields (EDIT-04).

**Acceptance**

- [ ] Typing 803 Sor shows suggestions; choosing one fills the full address.
- [ ] With 803 Sorrel Ct used on an earlier estimate, typing 803 Sor lists it first, above Apple's suggestions.
- [ ] In airplane mode, typing still works, earlier addresses are still suggested and no error appears.

**Before typing** (owner, December 18, option C; https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j). The keyboard stays the standard letter keyboard: iOS has none that opens on numbers and then gives letters, and the street name is most of the typing. Instead, as soon as the Address field has the cursor while it is empty, it shows up to three recent addresses at once, without duplicates: first the address on this customer's most recent document (the customer name matching exactly after trimming spaces and ignoring letter case), then the most recently used other addresses from the user's documents (drafts and finished, not deleted), as above. With no addresses yet, nothing shows until typing starts. Typing switches to the list above. Choosing one fills the field. Before typing only the user's own documents are read, and nothing goes to Apple (PRIV-01).

The list uses the same suggestion card as Company (PROF-02): its own rounded card under the field with a small heading, Suggested addresses with a location symbol while typing, Recent with a clock before typing. Each row shows the street in semibold with the rest under it in secondary text; before typing, that second line also says where the address came from: Brindle Falls · Rosa Kettering, last job for this customer's own, or used Dec 2 for the others. VoiceOver announces the card when it appears: Recent addresses, 3 suggestions, or Suggested addresses, 3 suggestions.

- [ ] On a new estimate for Rosa Kettering, after an earlier document for her at 803 Sorrel Ct, tapping the empty Address shows 803 Sorrel Ct first, labeled Rosa Kettering, last job, before anything is typed.
- [ ] Typing 2 replaces the list with that text's matching suggestions.
- [ ] On a first-ever document, the empty Address field shows no list.
- [ ] With no network, the recent list still shows.
- [ ] Typing 803 Sor shows the card headed Suggested addresses; before typing it is headed Recent.

#### EDIT-06 · Company header on the page

**Priority:** Must

The company header shows the current company profile: the logo and name, then the same contact lines as the PDF in the same order (the address; phone, email and website; the ID numbers; PDF-03). Tapping it opens the company profile editor. It cannot be edited inline.

The logo (36 points high) and the document block (title; number and date; the Re: line when there is one) share the first row, the logo at the left and the document block at the right, both at the top. The company name and the contact lines run the full width of the page under that row, so a long name or email wraps far less. With no logo, the company name (or Add Your Business Name) takes the left of the first row and may wrap there; the contact lines still run the full width below. A contact line never starts with a bar: each separating bar stays with the item before it, so a long email or website moves to the next line whole. The whole block is one button that opens the company profile. Only the editor page changes; the PDF, Preview, thumbnails and the letterhead on Company keep their layout (owner, December 17, editor fixes).

When nothing identifies the sender, the header shows Add Your Business Name in action blue (screen 12c). The sender is identified when the company profile has a business name (not blank), a logo, an address, a phone number or an email address; a website, ID numbers or payment instructions alone don't count (SEND-10; owner, December 18, so the editor and Finalize agree). With a phone or email and no name, the header shows those contact lines with no placeholder. Tapping the placeholder tapping it opens the company profile editor. It is never shown in the preview or printed: there the header is empty. A logo with no name shows the logo alone, with no placeholder, because many logos carry the name.

**Acceptance**

- [ ] Changing the company name in the profile updates the header on every draft, and on no finalized document.
- [ ] With no business name, logo, address, phone or email, the editor shows Add Your Business Name, and the preview and PDF show no business header text.
- [ ] With only a phone number in the profile, the editor's header shows the phone and no Add Your Business Name.
- [ ] With a logo and no name, the editor shows the logo and no placeholder.
- [ ] A phone number in the profile shows in the editor's company header, as it does on the PDF.
- [ ] With a long company name, the header's name and contact lines are wider than 80 percent of the page, and the document block stays beside the logo.
- [ ] No contact line on the editor page starts with a bar.

#### EDIT-07 · Lines on the page

**Priority:** Must

Each line shows its description, a detail line and its amount. The detail line reads Category · quantity unit × price (for example Labor · 3.5 hr × $80.00) or Category · Flat rate. An unfinished line keeps what it has: with no price, Labor · 2 hr; with no quantity (or 0), Labor · $85.00 per hr (per day, each, per ft, per sq ft); with neither, the category word alone. Its amount is left blank and counts as 0; a typed price of 0 shows $0.00. A line with no description shows No description in gray on the page. Quantities drop trailing zeros and are always decimals in the device's style, never fractions: 1.5 hr, 0.25 hr, 2.5 days, 0.333 hr (not 1.50 hr, ¼ hr or 1½ hr). A price beside a quantity, the rate, shows the currency's decimals at least and as many as were typed, up to three, so 100 ft × $0.125 stands beside the $12.50 it multiplies out to (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj); the per forms follow ($0.125 per ft), and so do the PDF and the thumbnails (PDF-04). Amounts and totals keep the currency's decimals. Units are written the same way on the page, the PDF and the thumbnails: hr, days, ea, ft and sq ft (3.5 hr, 2 days, 8 ea, 12 ft, 120 sq ft); there are no singular forms. Where a unit stands without a quantity, such as the unit column of the export spreadsheet, it is written hr, day(s), ea, ft and sq ft. A drag handle sits at the start of each line.

On the editor page each line is a rounded row, so it reads as something to pick up: 12 point corners, a 1 point hairline, a white fill and 6 points between rows, with no dividers between lines. The open line and a newly added line fill the rounded row with the pale blue tint, and the open line also has a 1.5 point action-blue outline (EDIT-10); a line with an ochre note (Needs a price, VAL-04, or Check this number, VOICE-49) has a 1.5 point ochre outline and the pale ochre fill; a line too large is filled and outlined in the overdue colors (VAL-02). Too large wins over everything, then open, then the ochre note. The tint draws over the row's own fill, so a just-added unfinished line fades from blue to ochre, keeping its ochre outline throughout (owner, December 18). Preview, the PDF and the thumbnails keep flat lines (owner, December 17, editor fixes).

**Acceptance**

- [ ] A 3.5-hour labor line at $80 shows Labor · 3.5 hr × $80.00 and $280.00.
- [ ] A quantity typed as 1.50 shows 1.5 hr on the page and the PDF; .25 shows 0.25 hr.
- [ ] A flat material line of $500 shows Materials · Flat rate and $500.00.
- [ ] A 2-day labor line at $520 shows Labor · 2 days × $520.00; a permit line of 2 at $75 shows Other · 2 ea × $75.00.
- [ ] A labor line with 2 hours and no price shows Labor · 2 hr and no amount; one with $85 and no hours shows Labor · $85.00 per hr and no amount.
- [ ] On the editor page every line is its own rounded row with a hairline; the PDF's lines are unchanged.
- [ ] A materials line of 100 ft at 0.125 shows Materials · 100 ft × $0.125 and $12.50, on the page and on the PDF.

#### EDIT-08 · Reorder and delete lines

**Priority:** Must

Lines can be reordered by dragging the handle (or long press and drag) and deleted by swiping or from the line sheet, including lines with a note or a red reason. There is no separate Edit mode. Reordering uses the system's own list drag, lift and haptics; the rounded rows (EDIT-07) change none of it. Deleting a line either way shows a brief message, Line deleted · Undo, for about five seconds; Undo puts the line back in the same position with its content.

**Acceptance**

- [ ] Dragging line 3 above line 1 changes the order on the page, the PDF and the reopened draft.
- [ ] Swiping a line offers Delete; deleting it updates the total immediately.
- [ ] Tapping Undo on Line deleted restores the line in its place and the previous total.

#### EDIT-09 · Add Line Item

**Priority:** Must

An Add Line Item button below the last line, a full-width pale blue bar at least 44 points tall (Styling Guidelines), adds an empty row at the end of the page at once and opens the line sheet on it (LINE-02) with the description focused. The new row starts from the category, charge-by and Taxable of the last line added in this editing session, or the defaults (LINE-04). It is kept when the sheet closes, when the user taps another row, or on Add Another Line; a row still completely empty then (no description, quantity or price) is removed with no question (LINE-08). There is no separate new line sheet (owner, December 16).

**Acceptance**

- [ ] Tapping Add Line Item shows a new row on the page at once and opens the line sheet on it with the keyboard up.
- [ ] Typing in the sheet updates the row and the total as each character is typed.
- [ ] Swiping the sheet down with nothing typed leaves no row.

#### EDIT-10 · New lines and lines from a description are marked

**Priority:** Must

A line the user adds or duplicates is tinted on the page so the user sees where it landed. The tint starts to fade as soon as the sheet starts to close, whether by the checkmark, Done on the keyboard bar (LINE-14), a swipe or a tap on the page, and is gone in about 1 second, with no hold (owner, December 18; https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL; before that it held for 2 seconds after the sheet had closed and then faded over 0.8 seconds, which read as the line still being selected). A line that has to scroll into view starts its fade once it is on screen. With Add Another Line, the line being left starts to fade at that moment, and the new row is the open line, not a fading one. With Reduce Motion on, the tint stays for 1 second and goes without a fade. When the sheet closes on a new line, the page scrolls it into view, a light haptic plays, and VoiceOver says Line 4 added, $170.00. The tint is drawn inside the row, the same pale blue as the open line, over the row's own fill. A line that is unfinished when the sheet closes gets no new-line tint: its ochre outline, fill and note show at once, with no fade (VAL-04), it still scrolls into view with the same haptic, and VoiceOver says what it needs (Line 4 added, needs hours and a price). (Owner, December 14, 16 and 18; before December 14 the tint stayed until the editor was closed.) Lines added from a description, spoken or typed, are labeled FROM YOUR DESCRIPTION · CHECK IT and stay tinted until the user opens them or confirms the document at Preview.

**Acceptance**

- [ ] After a complete new line's sheet is closed, the line's tint is already fading, and about a second later it looks like every other line.
- [ ] A Labor line with only a description, closed, shows the ochre outline, fill and note at once and is never tinted blue.
- [ ] Two lines from a description stay tinted until each is opened or Preview is tapped.

#### EDIT-11 · Totals

**Priority:** Must

The page shows Subtotal and Tax only when tax applies to the document; otherwise it shows the total alone, so the same figure never appears twice. The total is recalculated on every change. The PDF and every template follow the same rule (PDF-03).

**Acceptance**

- [ ] Adding a $500 line raises the total by $500.00 immediately.
- [ ] With tax off, the page and PDF show only the total; with tax on and a taxable line, they show Subtotal, the tax line and the total.

#### EDIT-12 · Notes

**Priority:** Must

A Notes field at the bottom of the page holds free text for the customer: terms, deposits received, instructions. It is optional and prints on the PDF only when not blank. Return starts a new line; the top bar's checkmark, a tap on the page or scrolling ends editing (EDIT-02).

**Acceptance**

- [ ] Whitespace-only notes do not print.
- [ ] Two lines typed with return between them stay two lines after the checkmark or a tap on the page ends editing.

#### EDIT-13 · Autosave

**Priority:** Must

Drafts save automatically. Page fields save within one second after typing stops and when the editor closes; the line sheet saves when it closes, when the user switches lines and on Add Another Line. Saves never happen on every keystroke.

**Acceptance**

- [ ] Typing a customer name and force-quitting after two seconds preserves the name.
- [ ] Profiling shows no store save per keystroke while typing.

#### EDIT-14 · Unchanged visits

**Priority:** Must

Opening and closing a draft without changes does not change its modified date or list position.

**Acceptance**

- [ ] Opening an old draft and backing out leaves it in the same list position.

#### EDIT-15 · New line sheet

**Retired** (owner, December 16). New lines use the line sheet (EDIT-09, LINE-02); the keypad quick amounts moved to LINE-03.

#### EDIT-16 · Email domain buttons

**Priority:** Should

While Customer Email in Job Details, or Email on Company (PROF-02), has the cursor and its text has no @ yet, iOS's own keyboard bar shows up to four domain buttons, such as @gmail.com (owner, December 18, option B; https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j). iOS's email keyboard has @ and . but no .com key, and the old hold-the-period shortcut is gone; Website keeps the URL keyboard with its .com key.

- **Which.** First the domains of the customer emails on the user's own documents, most recently used first, without duplicates; on Company, the business's own email domain comes first, then those. The rest of the four places go to gmail.com, icloud.com, yahoo.com and outlook.com, in that order, for the US launch (PLAT-06; other regions in 27.2). Never more than four, so the choice stays quick.
- **Tapping one** adds @ and the domain to the typed name, keeps the cursor in the field at the end, and the bar goes, because the text now has an @. The bar also goes when @ is typed or the field loses the cursor.
- **Look** (owner, December 18; https://claude.ai/artifact/4KWA2K1rUqjHR3A3T3sdqS). Neutral capsules with semibold ink text, 44 pt tall and 8 pt apart, the same helpers as the line sheet's quick amounts (Styling Guidelines, Keyboard bar); never blue. When four don't fit at the current text size, the row scrolls sideways, and the cut-off end fades so it is clear there is more; there is no scroll bar, and the text is never made smaller than Dynamic Type sets it. A tap gives a light haptic. The page keeps the field above the bar.
- **VoiceOver** reads each as Add at gmail.com (gmail dot com).
- Check this email (EDIT-04), AutoFill and Choose from Contacts are unchanged. The domains come from the documents on the device; nothing is logged or sent anywhere.

**Acceptance**

- [ ] Typing rosa.k in Customer Email shows @gmail.com, @icloud.com, @yahoo.com, @outlook.com over the keyboard; tapping @gmail.com gives rosa.k@gmail.com and the bar goes.
- [ ] After a document with a customer email at brindlefalls.example, that domain is the first button.
- [ ] Typing @ by hand hides the bar.
- [ ] Company's Email shows the same bar, its own domain first, and Website still uses the URL keyboard with its .com key.
- [ ] Never more than four buttons.

### 6.2 The line sheet

#### LINE-01 · Opening the sheet

**Priority:** Must

Tapping a line on the page, or Add Line Item (EDIT-09), opens the line sheet for that line. The line stays highlighted on the page, and the page scrolls so the line sits above the sheet.

The sheet rests at the height of its content with the keyboard down (the header, the fields, Taxable when shown and the bottom row), so dragging it up leaves no blank space under the fields. It offers full height only when its content is taller than the room, as at the largest text sizes; that is decided from the room the screen gives, never from the device. The page stays tappable while the sheet rests (LINE-06), and the room under the last line follows the sheet's real height (owner, December 17, editor fixes).

**Acceptance**

- [ ] Tapping a low line scrolls the page so the line remains visible above the sheet.
- [ ] With the keyboard down, dragging the sheet up does not lift it above its resting height, and its bottom row stays at the bottom with no gap.

#### LINE-02 · Sheet fields

**Priority:** Must

The sheet edits a line, new or existing, over the page. It shows: a label (LINE n, or FROM YOUR DESCRIPTION); under it, a status line; the live line amount; under it, the document's total (Estimate total, Quote total or Invoice total), hidden while the open line is the only line; a round checkmark button after the amount; Description; Category as a three-part control (Labor, Materials, Other); Charge By, showing only the choices for the category (LINE-11); the quantity and price fields; Taxable (only when tax is enabled); and, along the bottom, Delete, Duplicate and Add Another Line (screens 17 and 18 to be redrawn; on iPad, the line panel on screen 46). Nothing has to be tapped to keep a line, and there is no Cancel: swiping down, tapping the page, tapping another row or the checkmark closes the sheet and keeps the line (LINE-08). The checkmark only puts the keyboard away or closes the sheet; it never decides whether a line is kept.

Fields can be filled in any order. A line is complete when it has a description, a price (0 counts) and, where its charge-by uses one, a quantity above 0: exactly when the page would show no Needs… note (VAL-04). The status line reads Updates the estimate as you type in secondary text until the line is complete, then a checkmark and On the estimate in the Paid green, semibold. The word follows the document: estimate, quote or invoice (TERM). The status line shows only until the user has completed three lines with it showing, on this device; it is there to teach that nothing has to be tapped to keep a line, and after that the room goes back to the fields (owner, December 17). A line it shows on keeps it until the sheet moves to another line, so it never disappears while the user types. A fresh install shows it again. VoiceOver reads the status with the header while it shows, and says On the estimate once, quietly, when the line first becomes complete while the sheet is open, not on every keystroke, on every line, whether the status shows or not.

The checkmark is at least 44 by 44 points and read as Done. One tap closes the sheet, keyboard and all, as swiping down does, with the keyboard up or down (owner, December 17: a checkmark reads as done, and a two-step checkmark only closed the keyboard). The bottom row (Delete Line Item, Duplicate, Add Another Line) shows whenever the keyboard is down: a complete line opens that way, and dragging the fields down puts the keyboard away. It is filled action blue with a white glyph when the line is complete, and pale blue with an action-blue glyph when it is not. The checkmark stays at the trailing edge, iOS's confirm position, aligned with Add Another Line in the bottom row; Taxable stays directly under the quantity and price (owner, December 18; https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j): on the leading edge a checkmark reads as Cancel and sits in the hardest corner to reach, and in the header Taxable would crowd the amount and total and leave the price it changes.

While a field has focus, a bar sits over the keyboard instead of the bottom row. Its helpers, the quick amounts and Next, are neutral capsules with ink text, 44 pt tall; Add Another Line is the only filled button on the bar, and the filled shape only ever means the line is done (owner, December 18; option D; https://claude.ai/artifact/4KWA2K1rUqjHR3A3T3sdqS; Styling Guidelines, Keyboard bar). On the left, only in the quantity field and never with Flat, are the quick amounts (LINE-03), scrolling sideways under a fade when they don't fit. On the right is Next, a neutral helper (read as Next field), which moves to the next empty field after the focused one, in the order Description, quantity, price, wrapping round to the start (Flat has no quantity); there is no Next when the focused field is the only empty one. Once the line is complete, Next gives way to Add Another Line, a filled action-blue capsule, in whichever field has focus; it never scrolls or shrinks, and may drop its plus symbol when space is short. There is no Hide Keyboard and no Done on the bar. Any field can still be tapped at any time, and a new row still opens with the description focused (EDIT-09). Duplicate is unavailable on a new row with nothing typed. (Owner, December 17, editor fixes; canvas Estimate editor: fixes and ideas.)

The sheet covers the page's total band whether the keyboard is up or down, so the document's total sits under the line amount, for example Estimate total $680.00. Its label is the page band's own: Estimate total, Quote total or Invoice total, in sentence case, since it is read, not tapped. Its figure is exactly the page band's, after any discount and tax, with the open line as typed; the sheet and the page never disagree. It changes on every keystroke with the line amount and the page (LINE-05), directly, with no count-up and no transition. It shows with the keyboard up and down, as part of the header. It is hidden while the open line is the document's only line, where it would repeat the line amount, and shows once a second line exists, including the new row Add Another Line opens, which is on the page: the total shows as soon as the row opens, before anything is typed (owner, December 18). It stays after the status line retires. It is secondary text, smaller than the amount, regular weight, with tabular figures, right-aligned under the amount on one line; it may scale down at large text sizes but the number is never cut off. VoiceOver reads it as part of the header right after the line amount (Line 2, $170.00, Estimate total $680.00) and never announces it on a keystroke. (Owner, December 18; option C; https://claude.ai/artifact/P4oxEMcSGNB77e7z9jNM88.)

**Acceptance**

- [ ] All fields and buttons are at least 44 points tall, and text inputs at least 52 points.
- [ ] With the cursor in the price and the description and hours empty, Next goes to the description, then the hours; with only the hours empty, Next goes to the hours.
- [ ] With the cursor in the only empty field, the bar shows no Next; on a complete line it shows Add Another Line in every field and no Next.
- [ ] The status reads Updates the estimate as you type on a new row and On the estimate once description, quantity and price are in; on a quote it says quote and on an invoice it says invoice.
- [ ] After three lines have been completed, the fourth line's sheet has no status line; the third keeps its status until the sheet moves on.
- [ ] One tap of the checkmark, with the keyboard up, closes the sheet and the keyboard, and the line is kept.
- [ ] When the line is complete, the bar shows Done beside Add Another Line. Done does exactly what the sheet's checkmark does (LINE-14).
- [ ] No button on the bar reads Hide Keyboard.
- [ ] On an unfinished line, Next is a neutral capsule at the trailing edge; on a complete line, Add Another Line is the only blue button on the bar.
- [ ] On the smallest supported iPhone, every field and the bar sit above the keyboard.
- [ ] On a $510.00 estimate, opening a new line and entering Labor, Hours, 2 × 85 shows $170.00 and, under it, Estimate total $680.00, updating as each character is typed.
- [ ] On a quote it reads Quote total; on an invoice, Invoice total.
- [ ] With tax on, the figure equals the page's total band, including tax.
- [ ] Editing the only line of a document shows no total under the amount; once a second line exists, it shows.
- [ ] On the fourth completed line, with no status line, the total still shows.
- [ ] With the keyboard up, the total shows in the header.
- [ ] VoiceOver reads the header as "Line 2, $170.00, Estimate total $680.00".

#### LINE-03 · Units replace flat and unit pricing

**Priority:** Must

Choosing Flat hides the quantity and shows one Amount field. Other choices show two fields joined by ×, labeled for the choice: Hours × Rate per Hour; Days × Day Rate; Qty × Price Each; Feet × Price per Ft; Sq Ft × Price per Sq Ft. Changing the charge-by choice never changes the entered numbers.

While the quantity field has focus with Hours chosen, the bar over the keyboard (LINE-02) also shows +¼, +½ and +1 (screen 15b); with Days, Each, Ft or Sq Ft chosen, +½ and +1, so Materials and Other lines have them too (owner, December 18). Only hours are counted in quarters. Each adds that amount to the quantity (an empty field counts as 0), and the amounts update at once, with a light haptic and no animation. They are neutral capsules at least 44 by 44 points (LINE-02), read by VoiceOver as Add a quarter hour, Add half an hour and Add one hour, with Days as Add half a day and Add one day, or with Each, Ft or Sq Ft as Add a half and Add one. They appear only in the quantity field, and not for Flat, which has no quantity. (Moved here from EDIT-15.)

**Acceptance**

- [ ] Switching a line from Hours to Flat hides Quantity and shows Amount with the same number; switching back shows the old quantity.
- [ ] With Hours at 2, tapping +½ makes it 2.5 and the amount updates; the quick amounts are gone in the price field.
- [ ] +¼, +½ and +1 are each at least 44 by 44 points.
- [ ] A Materials line charged by Each, Ft or Sq Ft, and an Other line charged by Each, shows +½ and +1 in the quantity field and no +¼; charged Flat, it shows none.

#### LINE-04 · Category defaults

**Priority:** Must

A new line defaults to Labor and Hours. Changing the category keeps the charge-by choice when the new category offers it; otherwise it switches to the category's default: Labor to Hours, Materials to Each, Other to Flat.

**Acceptance**

- [ ] On a Labor line set to Flat, tapping Materials keeps Flat.
- [ ] On a Labor line set to Hours, tapping Materials switches to Each; materials are never charged by the hour.

#### LINE-11 · Charge-by choices follow the category

**Priority:** Must

Each category offers only the choices that make sense for it. Labor: Hours, Days, Flat. Materials: Each, Ft, Sq Ft, Flat. Other, for charges that are neither time nor materials (fees, rentals, trip charges, disposal): Each, Flat, starting on Flat (screens 16b and 16c). The control is labeled Charge By and shows only the current category's choices.

**Acceptance**

- [ ] A Materials line never shows Hours or Days.
- [ ] A Labor line shows exactly Hours, Days and Flat.
- [ ] A line created by voice or an older document with a choice its category does not offer keeps its value and shows it as the selected choice until the user changes it.

#### LINE-05 · Live amount

**Priority:** Must

The sheet shows the line amount as the user types, and the page behind it updates live. The status line under the sheet's label (LINE-02) is the visible sign of it: Updates the estimate as you type, then On the estimate once the line is complete. The sheet's header also shows the document total live (LINE-02), because the sheet covers the page's total band.

**Acceptance**

- [ ] Typing 30 and 35 with unit Each shows $1,050.00 in the sheet and on the page.

#### LINE-06 · Switching lines with the sheet open

**Priority:** Must

While the sheet is open, the page above it stays interactive. Tapping another line saves the current line and switches the sheet to the tapped line.

**Acceptance**

- [ ] With line 1 open, tapping line 2 shows line 2 in the sheet and keeps line 1's edits.

#### LINE-07 · Add Another Line

**Priority:** Must

Add Another Line (with the plus symbol), at the bottom of the line sheet and on the keyboard bar once the line is complete, in whichever field has focus, keeps the current line, adds an empty row right below it and switches the sheet to it with the description focused; the sheet stays open. The new row keeps the category and charge-by of the line just kept (and its Taxable setting when tax is on); the description, quantity and price are empty. Return in the last field on a hardware keyboard does the same (ADAPT-04). On the bar it is a filled action-blue capsule and appears only when the line is complete; in the bottom row it is filled when the line is complete and a plain action-blue text button when it is not. It is never required: closing the sheet any other way keeps the line (LINE-08). On the bar, Done sits immediately before it (LINE-14). (Renamed from + Another Line, owner, December 17.)

**Acceptance**

- [ ] Entering three new lines in a row never closes the sheet.
- [ ] Add Another Line is not on the bar of an incomplete line, and is on the bar of a complete line in every field.
- [ ] After Add Another Line on a Materials · Sq Ft line, three times, the sheet is still open and shows Materials and Sq Ft with empty fields.

#### LINE-14 · Done on the keyboard bar

**Priority:** Must

Once the line is complete, by the same test that shows Add Another Line (LINE-07), the line sheet's keyboard bar shows Done immediately before Add Another Line, for new and existing lines alike (owner, December 18; https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL). The two ways to end a finished line, finish and keep going, are then both under the thumb; the sheet's checkmark stays where it is. Done is a neutral helper capsule with the checkmark symbol and the word Done, so Add Another Line stays the only filled button on the bar. It does exactly what the sheet's checkmark does (LINE-08): it closes the sheet and the keyboard and keeps the line. An unfinished line has no Done on the bar; Next leads there (LINE-02). While the quantity field has focus the order is the quick amounts (LINE-03), then Done, then Add Another Line at the trailing edge; Done scrolls with the quick amounts when they don't fit, and Add Another Line never scrolls or shrinks. VoiceOver reads Done, button, with the hint Closes the line. This reverses the December 17 rule that no button on the bar reads Done: the bar then also had Hide Keyboard, and a single neutral Done beside the one filled action is not clutter.

**Acceptance**

- [ ] On a complete line, the bar shows Done and Add Another Line; tapping Done closes the sheet and the keyboard, and the line is kept.
- [ ] On an unfinished line the bar has no Done.
- [ ] With Hours focused on a complete line, Done comes after the quick amounts and before Add Another Line.

#### LINE-08 · Closing the sheet

**Priority:** Must

The line sheet has no Cancel, and nothing has to be tapped to keep a line. Swiping it down, tapping the page, tapping another row, or the checkmark (LINE-02) keeps what was typed and closes the sheet (or switches it, LINE-06); the checkmark has the same result as swiping down. A new row with nothing in it (no description, no quantity, no price; a category or charge-by alone is not content) is removed when the sheet closes, with no question. Anything typed is kept, even a line that is unfinished (VAL-04). (Owner, December 16; replaces the discard question of 1.36.)

**Acceptance**

- [ ] Opening Add Line Item and immediately swiping the sheet down leaves no empty line.
- [ ] Typing only a description and swiping down keeps the line, with its ochre note.

#### LINE-09 · Delete from the sheet

**Priority:** Must

Delete removes the line, closes the sheet and shows Line deleted · Undo (EDIT-08). On a new row with nothing typed, Delete just closes the sheet and leaves no row. The system shake or three-finger undo gesture also restores it.

**Acceptance**

- [ ] Deleting a line and using Undo restores it in the same position.

#### LINE-13 · Duplicate a line

**Priority:** Must

Duplicate in the line sheet saves the current line, inserts a copy directly below it with the same description, category, charge-by, quantity, price and Taxable setting, and switches the sheet to the copy so it can be changed (for example a second size of the same material). The copy is tinted as a new line (EDIT-10). On a line with problems (VAL-02), the copy keeps the same values and is marked the same way.

**Acceptance**

- [ ] Duplicating line 2 inserts an identical line 3, moves the old line 3 down, opens the copy in the sheet and raises the total by the line amount.
- [ ] Changing the copy's quantity leaves the original unchanged.

#### LINE-10 · Number entry

**Priority:** Must

Quantity and price use the decimal keypad and accept the device locale's decimal separator, as set by the device's Region in iOS Settings; the app follows the system and has no number-format setting of its own. Quantity accepts up to 9 whole digits and 3 decimals and must be greater than zero unless the unit is Flat. All 3 decimals are kept and shown (0.333 hr), and display follows EDIT-07. Price accepts up to 9 whole digits and 3 decimals and may be zero; for a currency with no minor unit (for example CLP or JPY) it accepts whole numbers only. Currency symbols typed or pasted are ignored. A grouping separator is accepted only where it groups: never first, and with exactly three digits after it (1,234 and 1,234.5). Anywhere else the text is not taken as a number, so 1,5 in a region that writes 1.5 is refused, never read as 15 (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). Digits written in other scripts are read as 0 to 9 in every number field: quantity, price, tax rate, custom days and Next Number. Negative values are not accepted: a line holding a negative price is a problem line, and its reason reads Prices can't be negative. Discounts aren't supported yet. (VAL-02; discounts are deferred, 27.1). A line amount and a document total can each be at most 999,999,999.99 (999,999,999 in a currency with no minor unit). A line over the limit shows This amount is too large under its fields and counts as a problem line, so the document cannot be previewed until it is fixed (VAL-01); a total over the limit shows the same message at the total.

**Acceptance**

- [ ] Pasting $1,500.00 into Price stores 1500.
- [ ] In a Spanish (Spain) locale, 2,5 hours is accepted as 2.5.
- [ ] In a Spanish (Mexico) locale, which writes decimals with a point, 2.5 hours is accepted as 2.5 and a comma is read as a grouping separator, as in the United States.
- [ ] A price of 0 is valid; a quantity of 0 with unit Hours is invalid.
- [ ] 999,999 × 99,999 shows This amount is too large and Preview scrolls to that line.
- [ ] In a United States region, 1,5 and 1,2345 are not taken as numbers; 1,234 is 1234 and 1,234.5 is 1234.5.
- [ ] In a Spanish (Spain) region the roles are swapped: 1.5 is refused and 1,5 is one and a half.
- [ ] Digits typed in another script are read as their values in quantity, price, tax rate, custom days and Next Number.

#### LINE-12 · Description

**Priority:** Must

Description is free text of up to 500 characters (VAL-05; until December 18 it had no limit), shown on up to five lines in the sheet and in full on the page and PDF.

**Acceptance**

- [ ] A 300-character description wraps fully on the page and PDF.

### 6.3 Validation

#### VAL-01 · Required to preview

**Priority:** Must

A document needs at least one line to preview. Only two things block Preview and Finalize: a line whose amount is too large (LINE-10) and a total that is too large. A line missing its description, price or quantity is unfinished, not invalid: it is noted (VAL-04), asked about once at Finalize (SEND-10), printed with blanks (PDF-04) and counts as 0. Nothing else is required. (Owner, December 16.)

**Acceptance**

- [ ] A document with no customer, no job details and one valid line previews without any warning.
- [ ] A document whose only line has a description and no price opens Preview.

#### VAL-02 · Showing problems

**Priority:** Must

When Preview is tapped with a blocking problem, the page scrolls to the first line with one, marks every such line in red with its reason (This amount is too large), and opens the first in the sheet with the field highlighted and explained; a total that is too large is shown in red at the total. A line whose price is not accepted, a negative one, is marked the same way with the reason Prices can't be negative. Discounts aren't supported yet. (LINE-10; owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). Red is used only for these. Ochre marks an unfinished line (VAL-04), which does not block. Rows with a red reason still drag and swipe (EDIT-08).

**Acceptance**

- [ ] 999,999 × 99,999 shows This amount is too large in red and Preview opens that line.
- [ ] A labor line with hours of 0 and a line with no price open Preview; they keep their ochre notes.

#### VAL-03 · No optional-field warnings

**Priority:** Must

The app never warns about a missing customer or job details. v1's Heads up! sheet is not carried forward.

**Acceptance**

- [ ] Previewing without a customer opens the preview directly.


#### VAL-04 · Unfinished lines noted on the page

**Priority:** Must

Swiping the sheet down keeps whatever was typed (LINE-08), so a line may lack its description, quantity or price. Such a line is noted on the page under its detail text, in ochre semibold, before and after Preview: Needs a description; Needs hours, Needs days, Needs a quantity, Needs feet or Needs square feet when the quantity is missing or 0 (never for Flat); Needs a price when there is no price; or the gaps joined (Needs a description and a price, Needs a description, hours and a price, Needs hours and a price). A price of 0 is a price and is never noted. On the editor page, the line's rounded row has a 1.5 pt ochre outline and the pale ochre fill while the note shows (owner, December 18, option C). The outline, the fill and the note appear at once when the sheet closes, on a new line and an edited one alike, with no new-line tint first and no fade (EDIT-10; owner, December 18, second part): a line never turns from new to warning. A line marked Check this number follows the same rule. There is no alert, sound or icon, and nothing blocks adding, editing, Preview or Finalize. A new row still open in the sheet has no note until the sheet closes. The note goes as soon as the line is complete; the line sheet's status line, Next and Add Another Line use the same test of a complete line (LINE-02). VoiceOver reads the note as part of the line. (Owner, December 14 and 16.)

**Acceptance**

- [ ] Adding Grout sealing with Labor, Hours and both fields empty shows Labor with Needs hours and a price in ochre, and no alert.
- [ ] That line shows its ochre outline, fill and note the moment the sheet closes, and is never tinted as a new line.
- [ ] Adding Cabinet install with a price of 80 and no hours shows Labor · $80.00 per hr and Needs hours; tapping Preview opens Preview and the note stays ochre.
- [ ] A line with a price and no description shows No description and Needs a description.
- [ ] A Flat line with a price of 0 shows no note.
- [ ] An unfinished line has the ochre outline and fill; completing it returns the row to the gray hairline and white.
- [ ] A line open in the line sheet shows the blue outline and tint, not the ochre ones.

#### VAL-05 · Text length and clean-up at save

**Priority:** Must

Every text field has a longest length, counted in characters as the user sees them, never bytes (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). There is no message: at the limit, more text does not go in. Text that arrives another way (a duplicate, Describe the Job, sync) is cut to the same length when it is saved, so no route is longer than another.

| Field | Limit |
| --- | --- |
| Customer name, job name, business name | 100 |
| Address (customer and business) | 250 |
| Line description | 500 |
| Notes | 4,000 |
| Payment instructions | 1,000 |
| Phone, email, website | 100 |
| ID labels | 16 |
| ID numbers | 40 |
| Tax label | 24 |

The numbers are a starting point, not measured against real documents, and are the owner's to change (Items waiting for the owner).

When a draft or the profile is saved, the text is also tidied. This happens at save, never while typing, so the cursor is not moved.

- **One-line fields stay on one line.** A line break or tab becomes a single space in the customer name, job name, business name, phone, email, website, tax label, ID labels and ID numbers.
- **No blank lines around a block of text.** Spaces and blank lines before and after are dropped from notes, line descriptions, addresses and payment instructions; those inside stay.
- **A business name of only spaces is saved empty,** so it does not identify the sender (SEND-10).

**Acceptance**

- [ ] A customer name pasted with a line break in it is saved on one line, with a space where the break was.
- [ ] Notes saved with blank lines before and after keep only the text between them; blank lines inside stay.
- [ ] A description longer than 500 characters holds 500 once saved, whichever way it arrived; an emoji counts as one character.
- [ ] A business name of only spaces is saved empty.
- [ ] Typing past 24 characters in the tax label adds nothing and shows no message.

---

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

## 9. Document lifecycle

Every document is in exactly one state. Some statuses (Overdue, Expired) are calculated from dates rather than stored.

### 9.1 States

| Type | State | Status line | How it is reached |
| --- | --- | --- | --- |
| Both | Draft | Draft | Creating, duplicating, converting or starting a new version |
| Estimate | Open | Open, or Expired after valid-until | Finalizing an estimate |
| Estimate | Accepted | Accepted (never Expired) | Mark Accepted on an open or expired estimate, or finalizing an invoice made from it (LIFE-10) |
| Estimate | Declined | Declined (never Expired) | Mark Declined on an open or expired estimate |
| Invoice | Unpaid | Unpaid · Due date, or Overdue · n days after the due date | Finalizing an invoice, or Mark Unpaid |
| Invoice | Paid | Paid with date | Mark Paid |
| Invoice | Void | Void | Void on an unpaid or paid invoice |
| Both | Replaced | Not shown in the list | Finalizing a new version of this document |
| Both | Deleted | Shown only in Recently Deleted | Delete on a draft or estimate |

### 9.2 Actions by state

| State | Actions available |
| --- | --- |
| Draft | Edit, Preview, Finalize (opens Preview, SEND-01; then one confirmation and the finished document, SEND-02), Duplicate as New Estimate or Invoice, Delete. No Share, Print or Save to Files (LIST-10, SEND-07, SEND-15) |
| Open or Expired estimate | Share, Print, Save to Files, Start Invoice, Mark Accepted, Mark Declined, Replace with New Version (asks first, LIFE-05), Duplicate as New Estimate, Delete (at once, with Undo; LIFE-07) |
| Accepted or Declined estimate | Share, Print, Save to Files, Start Invoice (asks first when Declined), Mark Open Again (with Undo), Replace with New Version (asks first, LIFE-05), Duplicate as New Estimate, Delete (at once, with Undo; LIFE-07) |
| Unpaid or Overdue invoice | Share, Print, Save to Files, Mark Paid, Replace with New Version (asks first, LIFE-05), Void (with confirmation), Duplicate as New Invoice |
| Paid invoice | Share, Print and Save to Files (PDF shows PAID), Mark Unpaid (first in the More menu, no confirmation; LIST-05), Paid On… (with Undo; LIFE-11), Replace with New Version (asks first, LIFE-05; v2 starts Unpaid), Void (with confirmation), Duplicate as New Invoice |
| Void Invoice | Share, Print and Save to Files (PDF shows VOID), Duplicate as New Invoice |
| Replaced (an earlier version, opened from Previous Versions) | Share, Print and Save to Files (the exact stored PDF, no stamp), Duplicate as New Estimate or Invoice. Nothing else: no Replace with New Version, Void, Mark Paid, Mark Unpaid, Mark Accepted or Delete (LIFE-09) |

**Undo or ask first** (owner, December 16; Styling Guidelines 8.1). Every action that changes something gets exactly one of four treatments, and new actions follow the same rule:

| Treatment | When | What the user sees | Actions |
| --- | --- | --- | --- |
| Undo | The result is on screen and fully reversible | The action happens at once, with a message and Undo for about five seconds (15 with VoiceOver or Switch Control, A11Y-02) | Mark Paid, Mark Unpaid, Paid On… (the message is Paid date changed; LIFE-11), Mark Accepted, Mark Declined, Mark Open Again, Duplicate, Delete Draft, Delete Estimate, Discard on a version banner, Delete Line Item, Remove Logo, lines added by Describe the Job |
| Explain | Reversible, but it makes another document or changes a status later, which the button doesn't show | A standard confirmation with a title, a message that says what will happen, buttons that name the result, and Cancel; nothing destructive in style | Restore in Recently Deleted, which asks nothing and explains with a message, EST-0017 restored, and Show (LIFE-08); Replace with New Version, Start Invoice on a declined or already invoiced estimate, invoice from a draft estimate (then Undo), Finalize and its unfinished-lines and missing-name questions, Estimate or Quote in Settings |
| Warn | No way back | A confirmation with the destructive button and the words This can't be undone. | Void Invoice, Delete Now, Reissue with a New Number (NUM-05), Discard Changes? when the numbering sheet is cancelled with changes (NUM-07) and Reset Test Data in tester builds (VOICE-92) only |
| Nothing | The next screen or the control itself is the way back | No question and no message | Print (the system print panel is where people choose; cancelling it changes nothing), Save to Files (the same, with the system save screen), Start Invoice on an estimate with no invoice, the picker reopening an invoice draft, Sales tax off, Use 7% or Remove Tax on a version draft, Use 6% or Remove Tax on an invoice draft from an estimate (NEW-05), Save in the numbering sheet (NUM-07) |

Every question says what happens in its message, never in a title alone, and its buttons name the result (Start New Version, Start Another Invoice), never Yes, OK or Continue.

**When an action can no longer be done** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). Only a failed save offers Try Again (ERR-01). An Undo that no longer applies, because the document changed again or is gone, changes nothing and shows a plain message with no button: That Undo is no longer available. Any other action whose document is gone or is now in another state ends quietly, and the screen shows the document as it now is, or Documents if it is gone. Undo after Draft deleted on something already restored or removed still does nothing and says nothing (LIFE-08).

**The summary on a finished document.** Above the page, a finished document's screen shows a label, the total in the largest type on the screen, and the status line with more detail than a list row (screens 27 to 34b):

| State | Label | Status line |
| --- | --- | --- |
| Open estimate | Estimate total (Quote total) | Open · Valid until Dec 31, 2026 |
| Accepted or declined estimate | Estimate total | Accepted · Dec 9, 2026 |
| Unpaid invoice | Amount due | Unpaid · Due Dec 18, 2026 |
| Overdue invoice | Amount due | Overdue · 17 days · Was due Nov 21 |
| Paid invoice | Invoice total | Paid · Dec 1, 2026 · Was due Dec 5 |
| Void Invoice | Invoice total | Void · Dec 8, 2026 · Not counted as owed |
| Replaced version | Invoice total or Estimate total | Replaced · by v2 on Dec 9 |

Amount due is used only while the invoice is owed. An expired estimate reads Expired · Dec 31, 2026. Only the status word is colored (LIST-04).

#### LIFE-01 · Finalize

**Priority:** Must

Finalizing assigns the number (NUM-02), sets the issue date (DATE-01), freezes the content, captures a snapshot of the company profile, template, tax rate and currency, renders the PDF, stores its exact bytes and thumbnail, and sets the state to Open or Unpaid.

**Acceptance**

- [ ] After finalizing, changing the company logo does not change the stored PDF or thumbnail.

#### LIFE-02 · Finalized documents never change

**Priority:** Must

A finalized document's content and PDF are never edited or re-rendered. Status changes (paid, accepted, void) do not alter the stored PDF, except that a void invoice's PDF is shown and shared with a VOID mark added on top.

The stored bytes are the record. When a finished document's stored PDF is not on the device, for example a document that has synced before its PDF, its screen shows This document's PDF isn't on this iPhone yet. in place of the page (this iPad on an iPad). Share, Print and Save to Files are disabled, on the screen, in the top bar and in the More menu, and no retry question is shown, because Try Again could not succeed (ERR-05). The PDF is never drawn again from the document's fields. Actions that do not need the PDF, such as Mark Paid, still work (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj).

**Acceptance**

- [ ] The bytes shared for INV-0042 are identical before and after marking it paid.
- [ ] A finished INV-0042 with no stored PDF shows "This document's PDF isn't on this iPhone yet." and no page; Share and Save to Files are disabled, Mark Paid is not, and no Couldn't Prepare the PDF question appears.

#### LIFE-03 · Estimate status

**Priority:** Must

Open or expired estimates can be marked Accepted or Declined from the list row's menu or the estimate screen's More menu, where they come first, followed by Replace with New Version, Duplicate as New Estimate and Delete Estimate (screen 27c). The estimate screen itself shows Start Invoice with an outlined Share beside it (screen 27, SEND-04). The date recorded is always today; there is no date picker, as with Mark Paid. After marking, a brief message (for example EST-0018 marked accepted · Undo) shows for about five seconds, and Undo restores the previous status with no confirmation.

An accepted or declined estimate shows Accepted · Dec 9 or Declined · Dec 9 under its total, keeps Start Invoice as its main button, and its More menu no longer offers Mark Accepted or Mark Declined (screen 27b). Mark Open Again is in its More menu and in the row menu; it restores Open, or Expired if the valid-until date has passed. It shows EST-0018 marked open · Undo (QUO-0018 with Quote), and Undo restores Accepted or Declined with the original date and puts the row back where it was (LIST-09), like the other status changes (owner, December 16).

Only open estimates expire. An accepted or declined estimate keeps its status after its valid-until date.

When the two statuses are set on different devices before they sync, the later change wins (SYNC).

**Acceptance**

- [ ] Mark Accepted shows Accepted with today's date; Mark Open Again restores Open or Expired.
- [ ] Tapping Undo on the EST-0018 marked accepted message restores Open, with no confirmation.
- [ ] An accepted estimate whose valid-until date has passed still shows Accepted, not Expired.
- [ ] An open estimate's screen shows Start Invoice and Share as its buttons; its More menu starts with Mark Accepted and Mark Declined.
- [ ] An accepted estimate's More menu has Mark Open Again and no Mark Accepted or Mark Declined.
- [ ] Mark Open Again on EST-0016, declined on Nov 30, shows "EST-0016 marked open" with Undo; Undo shows Declined · Nov 30, 2026 again.

#### LIFE-10 · Invoicing marks the estimate accepted

**Priority:** Must

Finalizing an invoice created from an estimate (NEW-04 to NEW-06) marks that estimate Accepted with the invoice's finalize date, when the estimate is Open, Expired or Declined. An estimate already Accepted keeps its original date. If the estimate has had a new version since, the current version is marked. Nothing changes while the invoice is still a draft, or if the estimate was deleted. The exception is a draft estimate chosen for an invoice: it is finalized and marked Accepted when the invoice draft is made (NEW-04). Voiding the invoice later does not change the estimate.

**Acceptance**

- [ ] Starting an invoice from open EST-0018 leaves EST-0018 Open while the invoice is a draft; finalizing the invoice shows EST-0018 Accepted with that date.
- [ ] An estimate accepted on Dec 1 and invoiced on Dec 9 still shows Accepted · Dec 1.

#### LIFE-11 · Paid On…

**Priority:** Must

Mark Paid records today (LIST-05), and the money often came earlier. A paid invoice's More menu and its row's long-press menu offer Paid On…, directly after Mark Unpaid (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). It opens a sheet titled Paid On, with a calendar limited to the issue day through today that opens on the paid day now recorded, and Cancel. Choosing a day saves it, closes the sheet and shows Paid date changed with Undo; Undo puts the earlier day back. Choosing the day already recorded changes nothing, and Cancel or a swipe down changes nothing. A day before the issue day or after today is never accepted.

The invoice's own screen shows Paid · (date) with the new day, and rows still read Paid with no date (LIST-04). Mark Paid itself is unchanged: one tap, today, with no calendar. Only an invoice that is Paid offers Paid On…: not an unpaid, void or replaced one, and not a draft. The stored PDF is not changed (LIFE-02), and the paid day is a calendar day (DATE-05). Undo is refused once the invoice is no longer paid on the day the change set (ERR-01). Paid On… is an Undo action in Undo or ask first (section 9.2). The menu's name and its place after Mark Unpaid come from the handover and wait for the owner's confirmation (Items waiting for the owner).

**Acceptance**

- [ ] On December 12, INV-0041 (Paid · Dec 1, 2026) offers Paid On… in its More menu; it opens Paid On with a calendar that offers December 5 and not December 13.
- [ ] Choosing December 5 closes the sheet, shows "Paid date changed" with Undo, and the status line reads Paid · Dec 5, 2026; Undo shows Paid · Dec 1, 2026 again.
- [ ] An unpaid invoice's menus have no Paid On….
- [ ] A day before the issue day, or after today, is refused however it arrives.
- [ ] Mark Paid still marks the invoice paid today with one tap.

#### LIFE-04 · Replace with New Version

**Priority:** Must

Replace with New Version (the menu action, shown under that name in every menu so it is not mistaken for Duplicate) creates an editable copy that keeps the same number and adds the next version label (v2, v3). The original stays viewable. When the new version is finalized it replaces the original in the list, and the original becomes Replaced and is reachable from the new document's Previous Versions (LIFE-09).

While the new version is a draft, the original stays in the list exactly as it was, with its status unchanged and still counting toward Owed to you, and the new version shows under Drafts as, for example, INV-0042 v2 · Draft. A document has at most one version draft: tapping Replace with New Version on the original while one exists opens that draft instead of making another. New versions are made only from the current version; earlier versions cannot, so versions always form a single line (v2, v3), never a branch. A version keeps its original's word as well as its number, even after a switch between Estimate and Quote (TERM-05).

A new version keeps the tax rate and label its original was finalized with, even when the rate in Settings has changed or tax is now off, because a version corrects a document the customer has already seen. It is the one kind of draft that does not follow the current tax setting (TAX-05). When the current setting differs, a line under the totals, never printed, reads Tax rate from the original, 6.625%. with Use 7% in action blue, or Remove Tax when tax is off (screen 14d). Choosing it applies the current setting to that draft only. An original finalized without tax stays without it, with Add sales tax (7%) when tax is now on.

**Acceptance**

- [ ] Starting a new version of INV-0042 and finalizing it shows one INV-0042 v2 in the list; the original opens from Previous Versions.
- [ ] Abandoning a version draft leaves the original as it was.
- [ ] While INV-0042 v2 is a draft, INV-0042 still shows Unpaid in the list and v2 shows under Drafts.
- [ ] Tapping Replace with New Version on INV-0042 again opens the existing v2 draft; no second draft is made.
- [ ] An earlier version opened from Previous Versions offers no Replace with New Version.
- [ ] Every invoice, estimate and quote menu that offers it reads Replace with New Version, never New version.
- [ ] With INV-0040 finalized at 6.625% and the setting now 7%, INV-0040 v2 shows tax at 6.625% and offers Use 7%; choosing it changes only v2.
- [ ] With tax now off, INV-0040 v2 keeps its 6.625% tax and offers Remove Tax.

#### LIFE-05 · Replacing a paid invoice with a new version

**Priority:** Must

Replace with New Version asks first whenever it would make a new version draft, whatever the original's state (owner, December 16, reversing December 15). The button does not show that the original stays as it is until the new version is finalized, or that copies already shared do not change, so a standard confirmation (ADAPT-05) says so, with Start New Version (not destructive in style) and Cancel. Start New Version creates the draft and opens it in the editor; Cancel changes nothing. When the document already has a version draft, Replace with New Version opens it with no question (LIFE-04). The question's title is Replace INV-0042 with a new version?, and its message follows the original's state (v2 is the next version label, v3 for a third version). Each message has the same order: the original and exactly when it changes, then what v2 starts as, then copies already shared. It states what happens and what stays the same, and never tells the user what to do with their own business (owner, December 18):

| Original | Message |
| --- | --- |
| Paid invoice | INV-0041 stays Paid until you finalize v2. v2 then starts as Unpaid. Any copy you've already shared stays as it was. |
| Accepted estimate | EST-0018 stays Accepted until you finalize v2. v2 then starts as Open. Any copy you've already shared stays as it was. |
| Declined estimate | EST-0018 stays Declined until you finalize v2. v2 then starts as Open. Any copy you've already shared stays as it was. |
| Unpaid or overdue invoice; open or expired estimate | INV-0042 stays as it is until you finalize v2. Any copy you've already shared stays as it was. |

There is one message per state: it never names the customer, so it reads the same with and without one. The app does not record that a document was sent (SEND-06), so the message never says it has to be sent again. The unpaid and open case has no "v2 then starts as" sentence, because v2 keeps the same status. If v2 is never finalized nothing changes, which "until you finalize v2" already says. "Until then" is no longer used in this message, and "You'll edit a copy" is dropped: Start New Version and the banner already say so. The label is the next version's (v3 for a third version). Each of the three version messages has one job (owner, December 16): this confirmation says what will change; the editor banner says where you are; the finalize note (SEND-10) says what happens now, and is the one place that says the original goes to Previous Versions, so the confirmation doesn't. "Stays as it is" is the one phrase for an original that keeps its state; "stays as sent" is retired.

Numbers come from the document, so a quote reads QUO-0018. A finalized new version of a paid invoice starts as Unpaid, and a finalized new version of an accepted or declined estimate starts as Open, because the customer has not yet agreed to the new version; the finalize confirmation says so (SEND-10, screen 25f, unchanged).

Every version draft shows a banner at the top of the editor page, above the document (screen 31d). It is never printed and never in the PDF, the preview or a thumbnail. It uses the tint background (#E0EAF3), quiet text, no icon and no shadow, and it scrolls with the page. Its wording follows the original's status:

- Paid invoice: New version of INV-0041. INV-0041 stays Paid until you finalize this one.
- Accepted or declined estimate: New version of EST-0018. EST-0018 stays Accepted until you finalize this one. (Declined when declined.)
- Any other status: New version of INV-0042. INV-0042 stays as it is until you finalize this one.

When the business details on Company differ from the ones the original printed, the banner adds one more sentence: Prints your business details as they are now. (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). A new version keeps its original's tax (LIFE-04) but prints today's business name, address and contact details, as every finalize does (LIFE-01); the sentence says so only when it makes a difference. The comparison is of the written details and ignores the logo, which is not kept with the original's details, so a changed logo alone does not add the sentence. Keeping the original's details, as its tax is kept, is the alternative and waits for the owner (Items waiting for the owner).

The banner ends with Discard in action blue. Discard deletes the version draft as Delete Draft does (LIFE-07): it goes to Recently Deleted, the original opens, and the message New version discarded shows with Undo.

**Acceptance**

- [ ] Replace with New Version on a paid INV-0041 asks "Replace INV-0041 with a new version?" with the paid message, Start New Version and Cancel; Cancel makes no draft.
- [ ] Start New Version opens INV-0041 v2 in the editor, and the banner reads "New version of INV-0041. INV-0041 stays Paid until you finalize this one."
- [ ] With INV-0041 v2 already a draft, Replace with New Version on INV-0041 opens it with no question.
- [ ] The message is the same with and without a customer name; a second new version names v3.
- [ ] With Quote chosen, an accepted quote's message names QUO-0001.
- [ ] No message tells the user to send the document.
- [ ] On an accepted EST-0018 the banner reads "New version of EST-0018. EST-0018 stays Accepted until you finalize this one."
- [ ] On an unpaid INV-0042 the banner reads "New version of INV-0042. INV-0042 stays as it is until you finalize this one."
- [ ] After the business address changes, the banner of INV-0042 v2 also reads "Prints your business details as they are now."; with the details as the original printed them, it does not.
- [ ] Discard moves the v2 draft to Recently Deleted, opens the original and shows "New version discarded" with Undo; Undo brings the v2 draft back.
- [ ] The banner never appears in the preview's PDF, a shared PDF or a thumbnail.
- [ ] After finalizing, INV-0041 v2 of a paid invoice shows Unpaid, and EST-0018 v2 of an accepted estimate shows Open; marking it Accepted again is a separate action.

#### LIFE-06 · Void

**Priority:** Must

Finalized invoices cannot be deleted. Void asks for confirmation, keeps the invoice and its number, marks it Void, removes it from Owed to you and shows it under Invoices with the status Void. Void is final: there is no Unvoid, and no other status change can replace it, including one that arrives later by sync. The confirmation for an unpaid or overdue invoice reads Void INV-0039? It stays in your records with its number, marked Void, and no longer counts as owed. This can't be undone. For a paid invoice it reads INV-0041 was marked paid on Dec 1. Void it anyway? It stays in your records with its number, marked Void. This can't be undone. If the invoice has a version draft in progress, the confirmation adds that the draft (for example INV-0042 v2) will be discarded, and voiding discards it. A void made by Reissue with a new number (NUM-05) needs no separate confirmation and shows Void · Reissued as INV-0044 once the copy is finalized. Voiding an invoice made from an estimate leaves the estimate as it was, and it can be used again in Invoice from an Estimate. Voiding an invoice with newer versions marks only the current version Void; earlier versions stay Replaced and unchanged.

**Acceptance**

- [ ] Voiding INV-0007 keeps it in the list as Void and lowers Owed to you by its total.
- [ ] There is no Delete action on any finalized invoice.
- [ ] A void invoice offers no way to unvoid it; marking it paid on another device while offline and then syncing leaves it Void.
- [ ] Voiding a paid invoice shows the paid-on wording; Cancel leaves it Paid.
- [ ] Voiding INV-0042 while INV-0042 v2 is a draft says the draft will be discarded, and afterwards no v2 draft exists.
- [ ] After voiding an invoice made from EST-0017, EST-0017 keeps its status and can start a new invoice.
- [ ] An invoice voided by Reissue with a new number (NUM-05) shows Void · Reissued as INV-0044 once the copy is finalized.

#### LIFE-07 · Delete

**Priority:** Must

Drafts and estimates in any state can be deleted, and both go to Recently Deleted. Delete Draft (the editor's and Preview's More menu, and the list row's menu) deletes at once with no question, still shown red as a destructive item: the user lands on Documents, and the message Draft deleted shows at the bottom with Undo for about five seconds or until the next action. Undo puts the draft back in the list where it was (LIST-09) and does not reopen the editor. The same holds for a version draft, and for Discard on its banner (LIFE-05), whose message is New version discarded. Delete Estimate on a finalized estimate, in any state and with or without earlier versions, works the same way (owner, December 16): it goes at once to Recently Deleted with its whole version chain, the user is back on Documents if it was open, and EST-0018 deleted shows with Undo (QUO-0018 with Quote). Undo brings back the estimate and its chain, in its earlier place, without opening it. The menu item stays red, as Delete Draft does. Confirmations stay only where there is no way back: Delete Now in Recently Deleted, and Void. Deleting an estimate does not change invoices created from it. Deleting an estimate with newer versions moves its whole version chain (the current version and every earlier one) to Recently Deleted together, and Restore brings them all back together.

**Acceptance**

- [ ] Deleting EST-0012 leaves its invoice's Re: EST-0012 reference unchanged.
- [ ] Deleting EST-0018 v2 moves it and the original EST-0018 to Recently Deleted as one item; Restore returns both, with v2 current.
- [ ] Delete Draft in the editor's More menu deletes the draft with no question, returns to Documents and shows "Draft deleted" with Undo.
- [ ] Undo puts the draft back in the list with its content.
- [ ] Without Undo, the draft is in Recently Deleted with Restore.
- [ ] Delete Estimate on a finalized EST-0018 asks nothing, returns to Documents and shows "EST-0018 deleted" with Undo; Undo puts EST-0018 back in its place in the list.
- [ ] Deleting EST-0018 v2 and tapping Undo brings back v2 and the original together.

#### LIFE-08 · Recently Deleted

**Priority:** Must

Recently Deleted, reached from Settings, keeps deleted documents for 30 days with Restore and Delete Now. After 30 days they are removed permanently on all synced devices; the app checks when it opens, when it comes back to the foreground and when Recently Deleted opens. Its explanation uses the user's word (Deleted drafts and quotes stay here…). A restored draft's total follows the current tax setting (TAX-01). Undo, Restore or Delete Now on something already restored or deleted for good does nothing and shows no error. Each deletion is one row: an estimate deleted with its versions shows its newest version, but a version draft discarded earlier is a row of its own, and Restore or Delete Now acts only on the row chosen. A discarded version draft comes back only while its original could still take a new version (LIFE-04); otherwise Restore leaves it where it is and says why, with OK: INV-0042 v2 can't be restored, then INV-0042 already has a new version in progress. Keep working on that one, or delete this one. (or INV-0042 was voided, so it can't have a new version.; INV-0042 was replaced by a newer version, so this one can't be finished.; INV-0042 is in Recently Deleted too. Restore INV-0042 first.) (owner, December 17).

**Known limit** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). The 30 days are counted by the device's date. A device whose date is set 30 days or more ahead removes what is in Recently Deleted for good the next time the app checks. This is accepted as it is; Help says so in one line (SET-04).

**Tap to open, Restore on the safe side** (owner, December 18, option D; https://claude.ai/artifact/6q2PBJJDYcmdJN4ygXCoiv). Its explanation ends with Tap one to restore it or delete it now., and Finished invoices can't be deleted, only voided. is a footer under the list; both keep the user's word (Estimates or Quotes). Before, a left swipe showed Restore and then Delete Now on the same side, so reaching Restore meant swiping toward delete, and tapping a row did nothing. People expect a swipe to reveal destructive actions and rarely find others there; iOS puts destructive actions on the trailing edge and positive ones on the leading edge (Mail); Photos' Recently Deleted works by tapping an item, then Recover.

- **Tapping a row** opens a sheet (medium height, standard presentation) with the miniature page, drawn from the document as the row's is, with the paper shadow; the number (or Estimate draft, Invoice draft), the customer (or No customer yet), the job and the amount; Deleted Nov 29 · Deletes in 19 days; a filled Restore button, 52 points tall; and a red Delete Now text button under it.
- **Restore,** from the sheet, the swipe or the menu, puts the document back, closes the sheet and shows EST-0017 restored · Show, or Draft restored · Show for a draft with no number. Show opens the document. The messages that refuse a restore are unchanged.
- **Swipe right** (leading edge): Restore alone, in action blue with the arrow.uturn.backward symbol; a full swipe restores, since restoring is safe and reversible.
- **Swipe left** (trailing edge): Delete Now alone, in red with the trash symbol; no full swipe, and the Delete now? question with Delete Now and Cancel. Delete Now in the sheet asks the same question first.
- **The long-press menu stays,** with the same two actions. Selecting several is not in 2.0.
- **VoiceOver:** each row has the actions Restore and Delete Now; double-tap opens the sheet, whose heading reads the number and customer.
- **iPad and iPhone Duo:** the same sheet, presented as iOS presents it (ADAPT-05).

**Acceptance**

- [ ] Restoring a deleted draft returns it to the list with its content.
- [ ] Delete a draft, tap Delete Now in Recently Deleted, then tap Undo on the Draft deleted message: nothing happens and no error appears.
- [ ] Discard EST-0018 v2, then delete EST-0018: Recently Deleted shows two rows, and Delete Now on EST-0018 leaves EST-0018 v2.
- [ ] Discard INV-0042 v2, start another new version, then Restore the discarded one: it stays in Recently Deleted and the message says INV-0042 already has a new version in progress.
- [ ] A document deleted 31 days ago no longer appears.
- [ ] Tapping a row opens a sheet with the page, Restore and Delete Now.
- [ ] Restore in the sheet returns the document to the list and shows "EST-0017 restored · Show".
- [ ] A full swipe right restores; a swipe left shows only Delete Now.
- [ ] Delete Now asks first, from the swipe and from the sheet.
- [ ] The refusal messages still show for a version draft that can't be restored.

#### LIFE-09 · Previous Versions

**Priority:** Must

A finalized document that has earlier versions shows Previous Versions in its More menu; documents with no earlier versions do not show it. The screen explains that each version keeps the exact PDF that was finalized and that only the current version counts toward what you're owed. It lists every version newest first, as document rows with thumbnail, number and version label, customer, amount and share button: the newest is labeled Current version with its live status, earlier versions by their label (v2, v3), and the first Original, each earlier one with Replaced · (finalize date). Tapping a row opens that version's PDF. Sharing an earlier version shares its exact stored PDF, unchanged and with no stamp; the screen's Replaced label is the only marking. Replaced versions never count toward Owed to you and never appear in the document list or search. An opened earlier version is read-only (screen 34b): the back button returns to Previous Versions; above the PDF it shows the version's total, Replaced · by v2 on (date), with the version label in action blue: tapping that line (a 44-point target) goes straight back to the current version (the label names the version that replaced this one, and the link always opens the current version), and This is an earlier version. It can be shared, printed or duplicated, but not changed.; the top bar offers Share, and its More menu offers Print, Save to Files and Duplicate as New Estimate or Invoice. Print sends the version's exact stored PDF to the printer, never stamped, as Share does (SEND-07), and Save to Files writes the same bytes (SEND-15).

**Acceptance**

- [ ] INV-0042 v2 shows Previous Versions in its More menu; an invoice with only one version does not.
- [ ] Previous Versions lists INV-0042 v2 (Current version) above INV-0042 (Original, Replaced · Dec 8).
- [ ] Sharing the Original sends a PDF byte-for-byte identical to the one first finalized.
- [ ] Owed to you includes the v2 total and not the original's.
- [ ] Tapping v2 in Replaced · by v2 on an earlier version returns to the current version.
- [ ] Opening the Original from Previous Versions shows Replaced · by v2 on its date, Share, and a More menu with Print, Save to Files and Duplicate as New Estimate or Invoice only, with Duplicate's two choices (NEW-07).
- [ ] Printing the Original prints its exact stored PDF, with no PAID or VOID.

---

## 10. Preview, finalize and share

#### SEND-01 · Preview

**Priority:** Must

Preview shows the exact PDF that will be produced, as a page that zooms (SEND-12). Above it, alone on its line, is the template and paper size (Classic · Letter); no words explain how to zoom (owner, December 17). For a draft the number area shows the number it will receive, marked as provisional. The top bar has Edit (back to the editor), the title Preview and a More menu holding one action, Delete Draft, which deletes the draft at once with Undo as LIFE-07 describes (screen 24b).

Finalizing always happens from Preview, so nobody finalizes a document without seeing it: Finalize in a draft's row menu opens Preview rather than finalizing directly, in one slide with the editor beneath it, so Edit returns to the editor; there is no wait on the editor first (owner, December 16, Draft rows page). If the draft changes while Preview is open (for example an edit arriving by iCloud from another device), the preview redraws; if the finalize confirmation is open at that moment, it closes and nothing is finalized, so the user always finalizes exactly what they see. The sample estimate's preview has no Finalize button (SAMPLE-01).

When the draft has unfinished lines (VAL-04), an ochre strip sits above the page, in the app's chrome and never on the page or the PDF: 1 line is unfinished (2 lines are unfinished), with Show. It uses the ochre status color on its pale fill and no icon. Show goes back to the editor, with Job Details collapsed (EDIT-04), and opens the first unfinished line in the sheet (screen 24 to be redrawn).

**Acceptance**

- [ ] The preview PDF and the finalized PDF are identical apart from the provisional marking of the number.
- [ ] Preview's More menu shows only Delete Draft.
- [ ] Preview shows Classic · Letter and no Pinch to zoom.
- [ ] Choosing Finalize from a draft's row menu opens Preview without a wait on the editor, and assigns no number; Edit returns to the editor.
- [ ] Editing the draft on a second device while the confirmation is open on the first closes the confirmation and redraws the preview; no number is assigned.
- [ ] The sample estimate's preview shows no Finalize button.
- [ ] With one line missing its price, Preview shows 1 line is unfinished with Show; Show opens that line in the editor, with Job Details collapsed even if it was open before.

#### SEND-13 · A draft that cannot be previewed yet

**Priority:** Must

A draft that does not yet meet the rule for previewing (at least one line, and no line or total too large, VAL-01) cannot be finalized, so every way to finalize it from outside the editor opens it in the editor instead, where the user can see what is missing. This covers Finalize in the draft's row menu (LIST-10) and choosing a draft estimate in Choose an Estimate (NEW-04). No message is shown, no number is assigned and nothing is changed. A draft whose lines are only unfinished is not one of these: it opens Preview.

**Acceptance**

- [ ] Choosing Finalize in the row menu of a draft with no lines opens the draft in the editor; no number is assigned.
- [ ] Choosing an estimate draft with no lines in Choose an Estimate closes the list and opens that draft in the editor; no invoice is created.

#### SEND-12 · The page on screen

**Priority:** Must

Wherever the app shows a PDF (Preview, a finished estimate or invoice, a previous version, the sample, the template preview and the full page from Company), it is shown as a page: a white sheet with the proportions of the document's paper size (8.5 by 11 for US Letter, or A4; PDF-02), on the app background, with everything on it scaled together. It is never drawn as a card that ends where its content ends, and its text is never laid out again to suit the screen.

The page fits the width available, less the standard margins, up to actual size (one screen point for each point of paper: 612 points wide for US Letter, 595 for A4) and no larger until the user zooms. It is centered. The rest of a page that does not fit, and any further pages, are reached by scrolling. So on iPhone the page fills the width; on iPad it sits at actual size in the middle of the document pane; on an open iPhone Duo it fits the pane's width.

**Zoom** works the same on every page (owner, December 17). Pinch zooms between the fitted size and 4 times actual size. A double-tap on a fitted page zooms to actual size, keeping the spot that was tapped under the finger; a double-tap on a zoomed page returns it to fit. Where the fitted page is already at actual size (iPad, and iPhone on its side), a double-tap zooms to twice actual size, so the gesture never does nothing. While the page is at fit, dragging it moves the screen. With VoiceOver the page offers the actions Zoom In and Zoom Out. No screen explains any of this in words: people already know both gestures, and if testing shows they do not zoom, a one-time tip is the next thing to consider.

**Acceptance**

- [ ] On iPhone, an invoice with one line shows a full Letter-shaped page with the page number at its foot, not a short card.
- [ ] On iPad, the page in Preview is 612 points wide, centered, with white space only inside the page.
- [ ] With A4 chosen, the page on screen is A4-shaped.
- [ ] At every width, text on the page keeps the same size relative to the page as on the printed PDF.
- [ ] On iPhone, double-tapping a line zooms to actual size with that line in view; double-tapping again returns to fit.
- [ ] Pinch never zooms past 4 times actual size or smaller than fit.
- [ ] At fit, dragging the page in Preview scrolls the screen.
- [ ] With VoiceOver, the page has Zoom In and Zoom Out.

#### SEND-02 · Finalize

**Priority:** Must

The preview's primary action is Finalize, with a lock icon (screen 24). It is a full-width tinted glass button at the bottom of Preview, in a bar with no background or divider of its own (VIS-04). Tapping it shows one confirmation (screen 25), after the unfinished-lines and missing-name questions when they apply (SEND-10): the title names the number to be assigned (Finalize EST-0019?), the message reads This locks this version and gives it its number. You can make a new version of it later., and the buttons are Finalize and Cancel. Cancel returns to the preview with nothing changed. When a business name or customer is missing, one question comes first, and the confirmation adds a note when one applies (SEND-10). Confirming finalizes the document (LIFE-01), closes the editor and Preview, and opens the finished document with the Finalized card at the top (SEND-09). No sheet, pop-up or message follows. Finalizing and sharing are separate steps: the share sheet never opens on its own. If finalizing fails (ERR-01, ERR-02), the user stays on Preview with the alert Couldn't Finalize. Your draft is safe and no number was used., with Try Again and OK.

**Acceptance**

- [ ] From a draft, Finalize and one confirmation reach the finished document with its Finalized card; no sheet, message or share sheet opens.
- [ ] Cancel in the confirmation leaves the draft unchanged and creates no number.
- [ ] A simulated save failure during finalize shows Couldn't Finalize on Preview; the draft is unchanged and the next finalize gets the same number.

#### SEND-03 · Back to editing

**Priority:** Must

Leaving the preview without finalizing returns to the editor with the draft unchanged.

**Acceptance**

- [ ] Backing out of preview shows the same draft and creates no number.

#### SEND-08 · Finalized sheet

**Retired** (owner, December 16). The sheet with Share, Print and Done is removed: after Finalize the finished document opens directly, with the Finalized card (SEND-09).

#### SEND-09 · Finalized card

**Priority:** Must

Right after finalizing, the finished document shows a card above the summary (screen 25c, to be redrawn): a check mark, Finalized as EST-0019, and the line Ready to send to José Ortega. (Ready to send. without a customer). The number is the document's own, with its prefix and version label (QUO-0019, INV-0042, INV-0041 v2). (Owner, December 16; option A on the Finalize flow page, https://claude.ai/artifact/7MB1CNm4rhyNdiDv417RSr.)

- **The card has no button.** The screen's own buttons are the same with and without it: Mark Paid filled with Share outlined beside it on an unpaid invoice, Start Invoice filled with Share beside it on an estimate (SEND-04). There is one filled button, and nothing changes color, moves between styles or disappears when the card goes.
- **It goes away** when a share sheet for the document closes, whether the user sent it or cancelled, from the Share beside the main button or the one in the top bar; or when the user leaves the screen. It never comes back for that document.
- **Printing does not remove it**, because printing is not sending (SEND-06, SEND-07).
- VoiceOver starts on the card when the screen appears and reads it as one element (A11Y-02).
- On iPad and iPhone Duo the card sits at the top of the document's pane. If the user has opened another document there before finalizing finishes, they stay where they are and the card is not shown.
- An invoice started from a draft estimate (NEW-04) shows no card: it opens the invoice draft with EST-0019 finalized and accepted · Undo.

**Acceptance**

- [ ] Finalizing INV-0042 from Preview lands on the invoice with Finalized as INV-0042 and Ready to send to Rosa Kettering., with no sheet and no message; Mark Paid is filled and Share is outlined beside it.
- [ ] Finalizing an estimate shows the card with Start Invoice filled and Share beside it.
- [ ] Sharing from either Share, then closing the share sheet, removes the card and changes no button; the document stays finalized with its number.
- [ ] Printing from the More menu leaves the card.
- [ ] Leaving the screen and opening the document again shows no card.
- [ ] Finalizing a new version reads Finalized as INV-0041 v2.

#### SEND-10 · Notes in the finalize confirmation

**Priority:** Must

None of these blocks finalizing.

**Unfinished lines** (screen 25i, to be drawn; owner, December 16). When lines are unfinished (VAL-04), Finalize first asks Finalize EST-0019 with 1 unfinished line? (Finalize EST-0019 with 2 unfinished lines?), in the same sheet form as the missing-name question, with no message, Finalize as the filled button and Fix Them First. Fix Them First returns to the editor with Job Details collapsed and the first unfinished line open, and finalizes nothing; a swipe down returns to the preview. Its Finalize goes on to the missing-name question when one applies, then to the confirmation questions below; when nothing else applies, it finalizes. The zero-total note is not added after this question, because unfinished lines are usually why the total is 0. The word and number follow the document, as below.

**Missing business details or customer** (screens 25d, 25g, 25h; owner, December 15; the business rule revised December 18). When the sender or the customer is missing, Finalize first asks one question with no message under it. The title names only what is missing and keeps the number:

| Missing | Title | Buttons |
| --- | --- | --- |
| Both | Finalize EST-0019 without your business details or a customer? | Finalize, Add Them First |
| Sender only | Finalize EST-0019 without your business details? | Finalize, Add Your Business Details |
| Customer only | Finalize EST-0019 without a customer? | Finalize, Add Customer |

- The word and number come from the document: a quote reads Finalize QUO-0019 without a customer? (with the user's prefix), an invoice Finalize INV-0042 without a customer?. The word estimate is never hard-coded.
- The question is a sheet, by the owner's decision of December 15, not the standard confirmation (ADAPT-05 still governs the confirmation and its other notes). Finalize is its filled primary button and finalizes. There is no Cancel: swiping the sheet down returns to the preview and finalizes nothing.
- **Add Your Business Details** (your, so it is not taken for Job Details; owner, December 18) opens the company profile editor (EDIT-06); when it closes, the user is back on the preview. **Add Customer** returns to the editor with the cursor in the customer name and the keyboard up. **Add Them First** opens the company profile editor and, when it closes, the editor with the cursor in the customer name. None of them finalizes.
- The sender is identified when the company profile has a business name (not blank), a logo, an address, a phone number or an email address (owner, December 18). A website alone, ID numbers alone and payment instructions don't count: they rarely say who you are. The question about the business shows only when nothing identifies the sender, so people who bill under their own name, or no name, with a phone, email or address on the page are not asked at every finalize. EDIT-06's placeholder follows the same rule. No customer means the customer name is empty, even when an address or other customer details are filled in.
- With Remind If No Customer off (SET-03), the customer is never asked about: a document missing both gets the business details question, and a document missing only the customer gets no question.
- The empty field gets no colored mark; on the editor, ochre marks only unfinished lines (VAL-04), Check this email, and Check this number in Describe the job.

Whichever question comes last, confirming it opens the finished document with the Finalized card (SEND-09).

**Other notes.** The finalize confirmation (SEND-02) adds a note under its message when one of these applies. Two sets of choice buttons never show at once.

- **Picked date already passed** (screen 25e): when the user picked the valid-until or due date (DATE-02, DATE-04) and it is earlier than the issue date. Valid until Dec 1 has already passed. Use your default of 30 days (Jan 7, 2027) instead? Buttons: Use 30 days and finalize, which resets the date to the default worked out from the issue date, and Keep Dec 1 and finalize. Invoices read Due Dec 1 has already passed. Use your default of 15 days (Dec 27) instead?; with the default No end date or Due on receipt, the first button reads Use No end date and finalize or Use Due on receipt and finalize. A date on the issue date itself is not past. Dates still following the default never trigger this note, because they are worked out again at finalize. With a missing name, the name question comes first: its Finalize leads to this question, and the document is finalized only after this answer; its second button or a swipe down finalizes nothing, and this question does not show.
- **New version** (screen 25f): the title names the version (Finalize INV-0042 v2?) and the message replaces the standard one: This replaces the current version of INV-0042. The earlier version stays under Previous Versions. When the current version is a paid invoice it reads This replaces the current version of INV-0042, which was marked Paid. v2 will be Unpaid. The earlier version stays under Previous Versions. When the current version is an accepted or declined estimate it reads This replaces the current version of EST-0018, which was marked Accepted (or Declined). v2 will be Open. The earlier version stays under Previous Versions. (LIFE-05). When a name is also missing, the name question's title and buttons are used and this text is the sheet's message.
- **Zero total**: This estimate totals $0.00. (This invoice totals $0.00.) The buttons stay Finalize and Cancel. A finalized $0.00 invoice is allowed and counts like any other unpaid invoice until marked paid. When a name is also missing, the name question's title and buttons are used and this sentence is the sheet's message.
- **The device's date looks wrong** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj): whatever date the device shows is printed for good. When today is earlier than the issue date of the newest finalized document of the same type, the confirmation adds This iPhone's date is Dec 1, 2025, which is before INV-0042 (Dec 18, 2026). (this iPad on an iPad). The buttons do not change and nothing is blocked. It is not checked for a new version. A date set too far ahead cannot be told from a real one, so nothing is said about it.

**Acceptance**

- [ ] With no business name, logo, address, phone or email and no customer, finalizing shows "Finalize EST-0019 without your business details or a customer?" with Finalize and Add Them First, and no other text.
- [ ] With only a phone number in the profile, finalizing asks no business question.
- [ ] With only a website in the profile, the business question shows.
- [ ] With a logo but no company name and no customer, the title is "Finalize EST-0019 without a customer?".
- [ ] With a customer address but no customer name, the customer counts as missing.
- [ ] With one line missing its price and no customer, Finalize asks Finalize EST-0019 with 1 unfinished line? first; its Finalize leads to Finalize EST-0019 without a customer?.
- [ ] Fix Them First opens the first unfinished line in the editor and assigns no number.
- [ ] Add Them First opens the company profile, then the editor with the cursor in the customer name field; nothing is finalized.
- [ ] Add Your Business Details opens the company profile and returns to the preview; nothing is finalized.
- [ ] Add Customer opens the editor with the cursor in the customer name field; nothing is finalized.
- [ ] Swiping the sheet down finalizes nothing.
- [ ] With Remind If No Customer off, a document missing only the customer shows no question, and one missing both shows "Finalize EST-0019 without your business details?".
- [ ] With a missing customer and a passed date, Finalize on the first question leads to the date question; the document is finalized only after the date answer.
- [ ] A quote reads "Finalize QUO-0019 without a customer?" (with whatever the Quote numbering prefix is), never "estimate".
- [ ] An estimate draft whose picked valid-until date is Dec 1, finalized Dec 8, shows the passed-date note; Use 30 days and finalize issues it Valid until Jan 7, 2027; Keep Dec 1 and finalize issues it Valid until Dec 1, 2026 and it shows Expired.
- [ ] A draft whose date follows the default never shows the passed-date note.
- [ ] Finalizing INV-0042 v2 of a paid invoice shows the Paid and Unpaid wording.
- [ ] Finalizing EST-0018 v2 of an accepted estimate shows the Accepted and Open wording.
- [ ] An invoice whose lines all have a price of 0 shows This invoice totals $0.00. and can be finalized.
- [ ] With INV-0042 issued Dec 18, 2026 and the device's date at Dec 1, 2025, finalizing an invoice adds "This iPhone's date is Dec 1, 2025, which is before INV-0042 (Dec 18, 2026)." and the buttons are unchanged.

#### SEND-11 · Leaving a finished document

**Priority:** Must

Once a document is finalized, its editor and preview are closed. Back (or the back swipe) from the finished document always goes to Documents, never to the editor or the preview.

**Acceptance**

- [ ] After finalizing, Back from the finished document goes to Documents.

#### SEND-04 · Sharing later

**Priority:** Must

A finalized document's PDF view and list row offer Share at any time, using the stored PDF, with the VOID or PAID stamp when the invoice is void or paid (PDF-06, PDF-11).

On the document screen, Share also appears as an outlined button of equal width beside the main button: beside Mark Paid on unpaid and overdue invoices (screens 28, 30), and beside Start Invoice on estimates and quotes in any state that offers Start Invoice (screens 27, 27b, 27d). A paid invoice's single button is Share (screen 31); a void invoice's is Duplicate as New Invoice (screen 32). The pair is the same while the Finalized card shows (SEND-09). The share button in the top bar stays on every finished document. The button reads Share on overdue invoices too; the user's message makes it a reminder.

**Acceptance**

- [ ] Sharing a year-old invoice sends the original bytes.
- [ ] INV-0042 (Unpaid) shows Mark Paid and an outlined Share side by side; tapping Share opens the share sheet with the PDF.
- [ ] EST-0018 (Open or Accepted) shows Start Invoice and Share side by side.
- [ ] The top bar's share button is on every finished document.

#### SEND-05 · File name

**Priority:** Must

Shared PDFs are named with the number, the version label when there is one, and the customer, for example INV-0042 Rosa Kettering.pdf or INV-0042 v2 Rosa Kettering.pdf. The document type is not added; the number's prefix (INV, EST or the user's own) already says it. Without a customer the name is the number alone, for example INV-0042.pdf. Names keep letters of any language, including accented ones (José, Muñoz), digits, spaces, dots, hyphens and underscores; & becomes and, and every other symbol is dropped.

**Acceptance**

- [ ] A customer named O'Brien & Sons produces INV-0042 OBrien and Sons.pdf.
- [ ] A customer named José Muñoz produces EST-0019 José Muñoz.pdf.
- [ ] An invoice with no customer produces INV-0042.pdf.

#### SEND-06 · No send tracking

**Priority:** Must

The app does not record that a document was sent and does not pre-fill recipients. The Finalized card (SEND-09) goes away once the share sheet closes, sent or not; that is not a record of sending.

**Acceptance**

- [ ] Sharing changes no status.

#### SEND-07 · Print

**Priority:** Must

A finished document can be printed from its menus and from the share sheet (owner, December 16; option B on the Print options page, https://claude.ai/artifact/7ztkuyAMxhGRzNDwwdcaJX). There is no Print button on the document screen, which keeps its button pair (Mark Paid or Start Invoice, with an outlined Share). Print is never a filled button anywhere.

| Place | Shows |
| --- | --- |
| A finished document's More menu | Print, first, with Save to Files under it (SEND-15), in their own section above Mark Unpaid, Replace with New Version and Duplicate |
| A finished row's long-press menu | Print, right after Share, then Save to Files |
| Share sheet | Print, the system's own item |
| An earlier version opened from Previous Versions | Print in its More menu, with Save to Files and Duplicate, with its two choices (LIFE-09, NEW-07) |
| A void invoice | Print in its menus, with VOID on the page |
| A draft (its row menu, the editor, Preview), the sample, Recently Deleted | No Print. A draft never prints; it is printed once finalized (owner, December 16, retiring SEND-14) |

- **Same PDF as Share.** Print hands over exactly what Share sends: the stored PDF, with PAID or VOID over every page when that is the invoice's state now (PDF-06, PDF-11). An earlier version prints its exact stored bytes, never stamped (LIFE-09). A printed copy and an emailed copy never differ.
- **The system print panel only.** Print opens the iOS print panel with the PDF: a sheet on iPhone, a popover on iPad (ADAPT-05). Copies, page range, double-sided and color are chosen there; the app forces none of them. The panel is an iOS system screen and is never rebuilt or drawn on golden screens.
- **No question and no message.** Print is Nothing in Undo or ask first (section 9.2): no Print INV-0042? question, no Sent to printer message and no Undo. Cancelling the panel changes nothing.
- **Nothing is recorded.** Printing does not mark a document sent, does not move its row, does not change its status and does not remove the Finalized card (SEND-06, SEND-09, LIST-09).
- **Print job.** The job is general output (so the panel offers black and white) and is named like the shared file without .pdf (SEND-05), for example INV-0042 Rosa Kettering.
- **Paper.** The document prints at its own size, US Letter or A4 (PDF-02). On a printer loaded with the other size iOS scales it to fit; the app shows no warning.
- **Offline.** AirPrint works on the local network with no internet. Printers that work only through their maker's app are reached through the share sheet.
- **Where printing is not possible**, Print is left out of every menu (Apple's guidance on printing).
- **If the PDF cannot be prepared**, the app asks Couldn't Prepare the PDF, as for Share (ERR-05); Try Again prints. Printer errors are shown by iOS; the app adds nothing.

**Acceptance**

- [ ] Printing a Letter document to an AirPrint printer produces a full-scale page.
- [ ] INV-0042's More menu shows Print first, with only Save to Files in the same section; its row menu shows Print right after Share. Each opens the print panel.
- [ ] Printing a paid invoice prints PAID on every page; a void invoice, VOID; the Original of a replaced invoice, its stored PDF with no stamp.
- [ ] The print job for INV-0042 is named INV-0042 Rosa Kettering; for INV-0042 v2, INV-0042 v2 Rosa Kettering; with no customer, INV-0042.
- [ ] Printing, or cancelling the print panel, changes no status, no row order and asks nothing.
- [ ] A simulated failure to prepare the PDF shows Couldn't Prepare the PDF; Try Again opens the print panel.
- [ ] A draft offers no Print in its row menu, the editor or Preview, and Command-P does nothing there.

#### SEND-14 · Print a draft

**Retired** (owner, December 16). Print Draft in Preview, with its DRAFT mark, is removed: a draft never prints (SEND-07).

#### SEND-15 · Save to Files

**Priority:** Should

A finished document can be saved as a PDF file (owner, December 17). Save to Files is in the same menus as Print and nowhere else: directly under Print in a finished document's More menu, in the same section, and directly after Print in a finished row's menu. It is offered for every finished document, void invoices and earlier versions (LIFE-09) included; a draft, the sample and Recently Deleted have none. There is no button for it on the document screen or in the bar, and Share is unchanged.

- **The system's own save screen.** It opens the iOS Save to Files screen, where the person chooses the place and can change the name. It is never rebuilt (ADAPT-05).
- **Same PDF as Share and Print.** The file is the stored PDF, with PAID or VOID over every page when that is the invoice's state now (PDF-06, PDF-11); an earlier version is saved exactly as stored. It is named as a shared file is (SEND-05).
- **No question and no message.** It is Nothing in Undo or ask first (section 9.2). Nothing is recorded: no status, row order or Finalized card changes (SEND-06, SEND-09).
- **If the PDF cannot be prepared or saved**, the app asks Couldn't Prepare the PDF, as for Share (ERR-05).
- **Keyboard.** Command-S (ADAPT-04).
- It stays available where printing is not possible.

**Acceptance**

- [ ] INV-0042's More menu shows Print, then Save to Files, then the next section; its row menu shows Share, Print, Save to Files.
- [ ] Save to Files opens the system screen with INV-0042 Rosa Kettering.pdf, and the saved bytes equal the stored PDF.
- [ ] A paid invoice saves with PAID, a void one with VOID, and an earlier version with no stamp.
- [ ] A draft, the sample and Recently Deleted offer no Save to Files, and Command-S does nothing in the editor or Preview.
- [ ] Saving, or cancelling the screen, shows no message and changes nothing about the document.

---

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

## 12. Voice and text input

Describe the job is the lead feature. The user says, or types, what they did on a job. The app turns it into line items, the user checks them, and only then are they added to the estimate or invoice. v1's version was buggy mostly because the model returned prices as unchecked text; 2.0 puts the app's own reader on every device, checks every number against the words, and keeps a path forward in every situation.

The requirements in this section were merged in 1.24 from the standalone Describe the job requirements, with the ten product decisions made on December 13, 2026 (section 28). Numbers VOICE-01 to VOICE-19 keep their earlier topics; VOICE-10, VOICE-11, VOICE-13 and VOICE-18 are retired (their content is in VOICE-09, VOICE-12 and VOICE-15); VOICE-20 onward are new.

**Principles**

- It works on every supported device, offline.
- A line never shows a number the user did not say.
- Nothing the user says is lost.
- Nothing is added to a document until the user says so.
- The app never blames the user for a limit of the phone or the software.

**Terms used in this section**

| Term | Meaning |
| --- | --- |
| Description | What the user said or typed in one go |
| Round | One description. Talk more starts another round. |
| What you said | The card on Check the Lines that shows the description |
| Staged line | A line shown on Check the Lines, not yet in the document |
| Reader | The part of the app that turns a description into lines |
| Basic reader | The app's own reader, present on every device: a small trained word-labelling model with the app's number reader and line builder (VOICE-90) |
| Apple model | Apple's on-device language model, on devices with Apple Intelligence |
| Missing value | A quantity, hours or price that was not said |
| Doubtful number | A number that was said but may have been heard or read wrongly |

### 12.1 Devices

Every device that runs the app gets Describe the job with the same screens. What differs is behind the scenes.

| Device situation | Typical devices | Can talk | Can type | Lines made by |
| --- | --- | --- | --- | --- |
| Older hardware | iPhone 11 family, SE 2nd generation, older iPads | Yes | Yes | Basic reader |
| Newer, without Apple Intelligence | iPhone 12 to 15 (non-Pro), SE 3rd generation, many iPads | Yes | Yes | Basic reader |
| Apple Intelligence off or not ready | iPhone 15 Pro and later | Yes | Yes | Basic reader |
| Apple Intelligence ready | iPhone 15 Pro and later, recent iPads | Yes | Yes | Basic reader, with the Apple model as a checked second opinion |
| Microphone not allowed | Any | No | Yes | As above for the device |

#### VOICE-05 · Voice on every supported device

**Priority:** Must

Talking works on every iPhone and iPad that runs iOS 26, including the iPhone 11 family and SE 2nd generation. The app uses whichever on-device speech engine the device supports and never tells the user their device is too old.

**Acceptance**

- [ ] On an iPhone 11 or SE 2nd generation, tapping Describe the Job starts listening and words appear.
- [ ] The listening screen looks and reads the same on an iPhone 11 and an iPhone 16.

#### VOICE-12 · The basic reader is on every device

**Priority:** Must

Every device turns descriptions into lines with the basic reader, with no Apple Intelligence and no connection. The basic reader must meet the quality bars in 12.12 by itself.

**Acceptance**

- [ ] On an iPhone 13 in airplane mode, a spoken description produces lines.

#### VOICE-20 · Same flow everywhere

**Priority:** Must

The steps, screens and wording are the same on every device. No screen in the flow mentions the device's capabilities.

**Acceptance**

- [ ] The same description typed on an iPhone 11 and an iPhone 13 gives the same lines.

#### VOICE-21 · Works offline

**Priority:** Must

After voice has been prepared once (VOICE-25), talking, typing and making lines all work with no connection.

**Acceptance**

- [ ] In airplane mode, a full round from Describe the job to Add n lines completes.

#### VOICE-22 · English at launch

**Priority:** Must

Voice supports English in the device's region: United States, Canada, United Kingdom, Australia and India. Typed descriptions are read as English on every device in 2.0, and the app's own text is in English whatever the device's language (L10N-04). On a device set to another language, the sheet opens in typing with one line: This language isn't supported for voice yet. You can type instead.

**Acceptance**

- [ ] A device set to English (UK) can talk.
- [ ] A device set to Spanish opens typing with the message.

### 12.2 Starting, listening and typing

#### VOICE-01 · Entry point

**Priority:** Must

A Describe the Job button with a microphone symbol sits beside Preview at the bottom of every draft editor. It is always shown and is not behind a setting. On iPad it sits in the same place, at the bottom of the document pane beside Preview, and Shift-Command-D opens it.

**Acceptance**

- [ ] A fresh install shows the button in every draft editor.

#### VOICE-23 · Hint

**Priority:** Must

The sheet shows the hint: For example, 6 hours at $85 an hour, plus $240 for lumber.

**Acceptance**

- [ ] The hint shows before the first word is spoken or typed.

#### VOICE-24 · Microphone permission

**Priority:** Must

The app asks for the microphone the first time Describe the Job is tapped, with the text: Out Loud Invoicing listens only while you describe a job, to turn what you say into line items. Audio isn't saved or sent anywhere. If access is denied or restricted, the sheet opens in typing with a link to Settings.

**Acceptance**

- [ ] With access denied, tapping the button shows the text box with the keyboard up and the Settings link.

#### VOICE-02 · Listening screen

**Priority:** Must

Listening starts when the sheet opens. Words appear large as they are heard; words still being worked out are gray. Hours, quantities and prices the app has understood are highlighted in the blue tint. A waveform and a timer show the microphone is working. The words grow to about six lines, then end with an ellipsis and Show All. Actions: Cancel, Type Instead and Done Talking.

**Acceptance**

- [ ] Speaking shows text within about one second of each phrase.
- [ ] Saying six hours at 85 highlights six hours and $85.

#### VOICE-25 · Getting voice ready

**Priority:** Must

The speech download the phone needs starts the first time a draft editor opens, not when the button is tapped. If it is still downloading when the sheet opens, the sheet shows Getting voice ready with progress, and Type Instead works. If it cannot download (offline or no storage), one line says why, typing is offered, and the app tries again the next time an editor opens.

**Acceptance**

- [ ] On a new install with a connection, voice is ready by the time the button is first tapped in normal use.
- [ ] On a new install in airplane mode, the sheet explains and offers typing.

#### VOICE-17 · Lines build while talking

**Priority:** Must

A Line items so far tray under the words shows lines as the basic reader finds them, with a running amount. The lines in the tray are the same lines Check the Lines opens with (VOICE-03).

**Acceptance**

- [ ] Saying six hours at 85 to rebuild the treads shows a $510.00 line in the tray before Done Talking.
- [ ] The lines on Check the Lines match the tray at the moment Done Talking was tapped.

#### VOICE-26 · Three-minute rounds

**Priority:** Must

A round lasts up to 3 minutes. From 2:30 a line under the waveform counts down. At 3:00 listening stops and Check the Lines opens with everything said. Talk more starts another round.

**Acceptance**

- [ ] At 2:30 the countdown shows; at 3:00 Check the Lines opens with every word kept.

#### VOICE-27 · Interruptions

**Priority:** Must

If listening is interrupted by a call, by leaving the app, or by another app taking the microphone, it stops, keeps the words and opens Check the Lines with a note saying why, and Talk more.

**Acceptance**

- [ ] A phone call while listening leads to Check the Lines with the words so far and the call note.

#### VOICE-28 · Microphones and other audio

**Priority:** Should

The app listens through whatever microphone iOS has selected, including AirPods, headsets and CarPlay. If the microphone changes mid-round, listening carries on with every word kept. Other audio pauses while listening and resumes after.

**Acceptance**

- [ ] Removing AirPods mid-sentence keeps the words and listening continues on the phone.
- [ ] Music pauses when listening starts and resumes when it stops.

#### VOICE-29 · Silence and noise

**Priority:** Should

After about 10 seconds with no words, the screen shows Didn't catch anything yet and keeps listening. If the sound is too quiet or drowned out for about 5 seconds, it shows Hard to hear you. Move the phone closer, or type instead. Done Talking with no words shows Didn't catch anything, with Try Again and Type Instead; Check the Lines never opens empty.

**Acceptance**

- [ ] Ten seconds of silence shows the first message without stopping.
- [ ] Done Talking after silence shows Try Again and Type Instead.

#### VOICE-30 · Start and stop feedback

**Priority:** Should

A light haptic marks the start and stop of listening. There are no sounds.

**Acceptance**

- [ ] The phone taps once when listening starts and once when it stops.

#### VOICE-04 · Typing instead

**Priority:** Must

Type Instead switches the sheet to a text box with the keyboard up. The typing sheet's buttons are Talk instead, which goes back to listening, and Check the Lines (screen 22). Typed descriptions use the same reader, the same checks and the same Check the Lines as spoken ones. The keyboard's own dictation key is allowed.

**Acceptance**

- [ ] The sentence six hours at 85 and 240 for lumber, typed, gives the same lines as when spoken.

### 12.3 Understanding numbers and words

These rules apply to spoken and typed descriptions alike, on every device.

#### VOICE-31 · Number forms

**Priority:** Must

The app reads numbers however they are said or written.

| Said or written | Read as |
| --- | --- |
| 85, $85, 85 dollars, 85 bucks, eighty five | 85 |
| two twenty five | 225 |
| a hundred and fifty, one fifty | 150 |
| eighty five hundred | 8,500 |
| two grand, 2k | 2,000 |
| 1.5k | 1,500 |
| a buck fifty | 1.50 |
| sixty two fifty | 62.50, marked doubtful |
| twelve fifty | 1,250, marked doubtful (it can also mean 12.50) |
| a dozen, a pair | 12, 2 |

A form with two readings is marked doubtful when the app itself turns the words into the number. When the speech engine has already written the price in digits (for example $62.50) and was not unsure of it, or the user typed digits, the number is taken as written and is not marked for its form. It is still marked when the engine was unsure or it is one of the sound-alike pairs (VOICE-49).

**Acceptance**

- [ ] Each row of the table gives the value shown.
- [ ] Sixty two fifty typed as words gives $62.50 marked Check this number; $62.50 written in digits by the speech engine, or typed, with nothing else in doubt gives $62.50 with no mark (screen 20).
- [ ] Twelve fifty for lumber gives a $1,250.00 line marked Check this number.

#### VOICE-32 · Part hours, part days and minutes

**Priority:** Must

Half an hour is 0.5; an hour and a half is 1.5; a quarter hour is 0.25; three quarters of an hour is 0.75; two and a half days is 2.5. Minutes become hours: 45 minutes is 0.75 hr, 90 minutes is 1.5 hr, 20 minutes is 0.333 hr. On Check the Lines, hours that came from minutes show them: 0.75 hr (45 min).

**Acceptance**

- [ ] 45 minutes patching drywall at 85 gives 0.75 hr and shows (45 min).
- [ ] Two and a half days setting tile at 520 a day gives 2.5 days × $520.00.

#### VOICE-33 · Ranges and vague amounts

**Priority:** Must

A range (two to three hours) or a vague amount (a couple, a few, some) leaves the quantity empty as a missing value. The app does not pick a number.

**Acceptance**

- [ ] Two to three hours at 85 gives a Labor line at $85.00 with no hours, unchecked.

#### VOICE-34 · Corrections

**Priority:** Must

When the user corrects themselves (no wait, actually, I mean, scratch that, make that), the later value replaces the earlier one.

**Acceptance**

- [ ] Paint was 180, no wait, 210 gives one line at $210.00.

#### VOICE-35 · Trade words

**Priority:** Must

Common trade terms are recognized as names, not numbers, and shown in their usual form: 2×4, Sheetrock, PEX, Romex, GFCI, soffit and others on a list kept with the app. The list grows from tester reports.

**Acceptance**

- [ ] 35 two by fours for 500 total gives one $500.00 line described as 35 2×4s, not a quantity of 2 or 4.

#### VOICE-36 · Filler and swearing

**Priority:** Must

Filler words (um, like, so, you know) and profanity never appear in a line's description and never stop a description from being read. They remain in What you said as spoken.

**Acceptance**

- [ ] A description containing profanity produces the same lines as the same description without it.

### 12.4 Turning words into lines

#### VOICE-07 · One line per charge

**Priority:** Must

Each distinct charge becomes one line, in the order spoken. Each line has a description, a category (Labor, Materials or Other), a unit (Hours, Days, Each, Ft, Sq Ft or Flat), a quantity and a price.

**Acceptance**

- [ ] Six hours at 85 to rebuild the treads, four treads at 62.50 each, and about sixty bucks in screws gives three lines totalling $820.00.

#### VOICE-37 · Any word order

**Priority:** Must

A charge is read correctly whether its numbers come before, after or apart from its item, and when it refers back to something just said (four of them, same rate).

**Acceptance**

- [ ] Treads were 62.50, I needed four of them, and labor was six hours, call it 85 an hour gives Treads 4 × $62.50 and Labor 6 hr × $85.00.
- [ ] Swapped the water heater, the unit was 1,150, and four hours to install it gives a $1,150.00 line and a Labor line of 4 hr with no price.

#### VOICE-38 · Rates and totals

**Priority:** Must

A price said per hour, per day, each, per foot or per square foot is a rate with that unit. A price with no such word is a Flat total. A count said with a flat total goes into the description. Prices are never invented, and a total is never divided into a rate.

**Acceptance**

- [ ] 35 hours at 75 an hour gives Labor, Hours, 35 × $75.00.
- [ ] $500 for lumber gives Materials, Flat, $500.00.
- [ ] 35 two by fours for 500 total gives Flat $500.00, not 35 × $14.29.

#### VOICE-39 · Charges with something missing

**Priority:** Must

A rate with no quantity, or a quantity with no price, becomes a line with the missing value empty. The app never guesses it.

**Acceptance**

- [ ] $90 an hour with no hours gives a Labor line at $90.00 with empty hours.
- [ ] Four hours to install it gives a Labor line of 4 hr with an empty price.

#### VOICE-40 · Spoken sums and totals

**Priority:** Must

A sum the user works out aloud for one charge (six hours at 85, so 510) does not become a second line. A total for the whole job (all in, comes to, total) is never a line. If it differs from what the checked lines add up to, Check the Lines says so: You said the total was $1,200. These lines add to $1,150.

**Acceptance**

- [ ] Six hours at 85, so 510 gives one line of $510.00.
- [ ] A spoken total that matches the lines shows no note; one that differs shows the note.

#### VOICE-41 · Categories

**Priority:** Must

A rate in hours or days is Labor. Otherwise: labor, helper and crew words give Labor; fee, permit, rental, dump, disposal, mileage, trip and delivery give Other; everything else is Materials.

**Acceptance**

- [ ] Tile at 520 a day is Labor. Dumpster was 225 is Other. Paint was 210 is Materials.

#### VOICE-42 · Descriptions

**Priority:** Must

A description uses the speaker's own words for the item, without filler, numbers or prices, starting with a capital, up to about 60 characters.

**Acceptance**

- [ ] Um so the dumpster fee was like 225 gives a line described Dumpster fee.

#### VOICE-43 · Other units

**Priority:** Must

Units outside the six (yards, gallons, bags, miles and so on) are read as Each, with the unit kept in the description.

**Acceptance**

- [ ] Three yards of mulch at 40 a yard gives Each, 3 × $40.00, described Mulch, yards.

#### VOICE-44 · Things that are not lines

**Priority:** Must

| Said | What happens |
| --- | --- |
| Plus tax | No line. A one-time note says tax is set in Settings. |
| Ten percent off, knock 50 off | A description-only line that starts unchecked, so nothing is silently dropped |
| They paid 500 down | A description-only line that starts unchecked |
| It's for Dana at 31 Harbor View | No line. The words stay in What you said. |
| Price includes haul-away | No line. The words stay in What you said. |

**Acceptance**

- [ ] 240 for lumber plus tax gives one $240.00 line and no tax line.
- [ ] They paid 500 down gives an unchecked line with no amount.

#### VOICE-45 · Words that made no line

**Priority:** Must

Words the reader could not turn into a line are not made into lines. They stay visible in What you said, without a highlight, so the user can see what was left out.

**Acceptance**

- [ ] The customer was a pain, anyway six hours at 85 gives one line, with the first part shown plain in What you said.

#### VOICE-46 · Same words, same lines

**Priority:** Must

The same description always gives the same lines on the same version of the app.

**Acceptance**

- [ ] Typing one description 20 times gives identical lines each time.

#### VOICE-47 · "And" inside a name

**Priority:** Should

Pairs such as nuts and bolts or screws and hardware stay one line unless each part has its own amount.

**Acceptance**

- [ ] 60 in screws and hardware gives one line.

### 12.5 Number safety

A wrong price on a customer's invoice is the failure users forgive least. These requirements apply to every line, whichever reader made it.

#### VOICE-08 · Numbers must be heard

**Priority:** Must

Every quantity and price on a staged line must be a number that appears in the user's words. A number that does not is cleared and shown as a missing value.

**Acceptance**

- [ ] No staged line ever carries a price or quantity that is absent from What you said.
- [ ] Forcing a reader to return a price that was not said shows that line with No price heard. Tap to add one.

#### VOICE-48 · The app does the arithmetic

**Priority:** Must

A line's amount is always its quantity times its price, worked out by the app. No amount is taken from a reader.

**Acceptance**

- [ ] Every staged amount equals quantity × price to the cent.

#### VOICE-49 · Doubtful numbers are marked

**Priority:** Must

A number is doubtful when the phone was unsure it heard it, when it is one of the sound-alike pairs (13 and 30, 14 and 40, 15 and 50, 16 and 60, 17 and 70, 18 and 80, 19 and 90), when the app converted it from words that have two readings (VOICE-31), when two readers disagree on it, or when a spoken sum does not match it. The line stays checked and counted, the number is underlined in ochre, and Check this number shows under the line. On the editor page the line's rounded row has the ochre outline and pale ochre fill of an unfinished line (VAL-04) until the number is confirmed (VOICE-50): ochre words on a line always come with them (owner, December 18).

**Acceptance**

- [ ] Fifteen hours at 85 shows the hours underlined with Check this number.
- [ ] Six hours at 85, so 500 shows Check this number on the line.
- [ ] On the editor page a line marked Check this number has the ochre outline and fill; confirming the number returns it to the gray hairline and white.

#### VOICE-50 · Fixing a doubtful number

**Priority:** Must

Tapping an underlined number opens the number pad on that field. Confirming or changing the value removes the mark.

**Acceptance**

- [ ] Tapping the underlined number, then Done without changing it, removes Check this number.

#### VOICE-51 · A number is used once

**Priority:** Must

A number said once supplies one value on one line. It is not reused on another line unless the user referred back to it (same rate).

**Acceptance**

- [ ] Six hours at 85 and two hours for cleanup gives a second line with 2 hr and no price, not $85.00.

#### VOICE-52 · No silent zero

**Priority:** Must

No line shows $0.00 because a value could not be read. An unreadable value is a missing value.

**Acceptance**

- [ ] A line whose price fails to read shows a dash for its amount, not $0.00.

### 12.6 Check the Lines

#### VOICE-03 · Lines at once

**Priority:** Must

Done Talking (or Check the Lines, when typing; screen 22) opens Check the Lines with the basic reader's lines within 1 second, on every device. The screen shows the What you said card with an Edit button, the staged lines, the amount they add to the document, Talk more and Add n lines. Nothing changes in the document until Add n lines.

**Acceptance**

- [ ] On an iPhone 11, lines show within 1 second of Done Talking.
- [ ] Cancel at any point leaves the document unchanged.

#### VOICE-53 · What you said

**Priority:** Must

The card shows the description with understood numbers highlighted. It grows to about five lines of text; beyond that it shows five lines and Show All, which expands it in place. Edit lets the user change the words; the lines for that round are then made again.

**Acceptance**

- [ ] Editing two twenty five to 225 changes the resulting line's price.
- [ ] A description longer than five lines shows Show All, with the first staged line still visible.

#### VOICE-54 · Line states

**Priority:** Must

| State | Looks like | Starts | Counted in the amount |
| --- | --- | --- | --- |
| Complete | Detail in gray (Labor · 6 hr × $85.00) | Checked | Yes |
| Doubtful number | Number underlined in ochre; Check this number under the line | Checked | Yes |
| Missing value | Problem in red (No price heard. Tap to add one.); a dash for the amount | Unchecked | No |
| Not a line (discount, deposit) | Description only | Unchecked | No |
| Left out by the user | Empty circle; text and amount dimmed | Unchecked | No |

**Acceptance**

- [ ] A line with no price starts unchecked, shows the red detail and is not counted.
- [ ] Adding a price to it in the line sheet checks it and adds its amount.

#### VOICE-55 · Choosing lines

**Priority:** Must

Tapping a line's circle (a 44-point target) includes or leaves it out. Tapping elsewhere on the line opens it in the line sheet. While any line is left out, Check all shows and checks every line. With no line checked, the button reads Add lines and is disabled. The app asks no questions.

**Acceptance**

- [ ] Unticking one of three lines changes the button to Add 2 lines and lowers the amount.
- [ ] With every line left out, Add lines cannot be tapped.

#### VOICE-56 · Where a line came from

**Priority:** Should

Tapping a line highlights the words it came from in What you said. Tapping highlighted words selects their line.

**Acceptance**

- [ ] Tapping the Labor line highlights labor was six hours, call it 85 an hour.

#### VOICE-57 · Quick changes

**Priority:** Should

Tapping a line's detail offers category and unit in a short menu, without opening the line sheet. Swiping a line offers Delete.

**Acceptance**

- [ ] Changing Materials to Other from the menu updates the detail in place.

#### VOICE-58 · Talk more

**Priority:** Must

Talk more starts a new round and never starts over. The new round's lines are added below the staged ones, checked and tinted. Earlier lines keep their checks and changes. What you said shows earlier rounds as one faded line each and the newest in full; tapping a faded round opens it for editing, and only its lines are made again. Each round lasts up to 3 minutes; there is no fixed number of rounds. At 100 staged lines Talk more is disabled with Add these lines first.

**Acceptance**

- [ ] With 3 lines staged and one left out, Talk more and 3 more lines shows 6 lines and Add 5 lines.
- [ ] Editing the newest round redoes only its lines.

#### VOICE-59 · Cancel asks when lines are staged

**Priority:** Must

With lines staged, Cancel and swiping the sheet down ask once: Discard 4 lines? The lines from your description haven't been added to the estimate. Buttons: Discard and Keep Editing. With nothing staged, they close at once.

**Acceptance**

- [ ] With 4 lines staged, swiping down shows the question; Keep Editing returns with every line intact.

#### VOICE-60 · Many lines

**Priority:** Should

With 20 or more lines the list scrolls, and the amount and Add n lines stay in view.

**Acceptance**

- [ ] With 25 staged lines, Add 25 lines is visible without scrolling.

#### VOICE-61 · One conversion at a time

**Priority:** Must

While lines are being made for a round, Talk more and Edit wait until it finishes.

**Acceptance**

- [ ] Tapping Talk more immediately after Done Talking never loses or duplicates lines.

### 12.7 Adding the lines and Undo

#### VOICE-14 · Adding

**Priority:** Must

Add n lines adds every checked line, from every round, in order, after the lines already on the document. If the document's only line is completely empty, it is replaced. The sheet closes, the page scrolls to the first new line, and Preview never opens by itself. A line added with a missing value is flagged by the editor as any incomplete line is.

**Acceptance**

- [ ] Two added lines appear at the end, with the page scrolled to the first.

#### VOICE-62 · Marking added lines

**Priority:** Must

Added lines are tinted and labelled FROM YOUR DESCRIPTION · CHECK IT, whether the description was spoken or typed, with the note From your description. Tap each line to check it. above them. The tint stays until the user opens the line or confirms the document at Preview. A line that was marked Check this number keeps that mark in the editor until its number is confirmed, with the ochre outline and fill (VOICE-49). The tint draws over the ochre fill until the line is opened or Preview is tapped, so until then such a line shows the blue fill with the ochre outline and note.

**Acceptance**

- [ ] Lines from a typed description carry the same label as lines from a spoken one.
- [ ] A tinted line marked Check this number shows the blue fill with the ochre outline; once opened or after Preview, the ochre fill.

#### VOICE-19 · Undo

**Priority:** Must

After adding, n lines added · Undo shows for about 5 seconds. Undo removes exactly those lines and reopens Check the Lines with the same words, lines and choices. The lines are not made again.

**Acceptance**

- [ ] Undo removes the three added lines and reopens Check the Lines with the same lines ticked.
- [ ] After the message goes, Undo is no longer offered.

#### VOICE-63 · If the draft changed elsewhere

**Priority:** Should

Lines are added to the latest version of the draft. If the draft was finalized or deleted on another device while the sheet was open, the app says so, keeps the staged lines on screen and offers to add them to a new document.

**Acceptance**

- [ ] Finalizing the draft on a second device while lines are staged leads to the note and the offer, with no lines lost.

### 12.8 Apple Intelligence

Apple's on-device model is a second opinion on devices that have it. It never runs alone and is never required.

#### VOICE-06 · Second opinion only

**Priority:** Must

On a device where Apple Intelligence is ready, the Apple model may also read the description after the basic reader's lines are showing. Its lines are subject to every requirement in 12.5 (Number safety).

**Acceptance**

- [ ] With Apple Intelligence on, Check the Lines still opens within 1 second with the basic reader's lines.

#### VOICE-64 · When its lines are shown

**Priority:** Must

If the Apple model's checked lines differ from the lines showing, they replace the list in one step with a quiet Lines updated note, but only within about 5 seconds and only if the user has not yet touched Check the Lines. Otherwise its result is dropped and nothing is said.

**Acceptance**

- [ ] After the user unticks a line, the list never changes by itself.
- [ ] If the model takes longer than about 5 seconds, the list does not change.

#### VOICE-09 · No notices and no blame

**Priority:** Must

No screen in the flow mentions Apple Intelligence: not when it is off, downloading, unsupported or failing. If the model refuses a description, runs out of room or fails, the basic reader's lines stand and the user is not asked to reword or split anything.

**Acceptance**

- [ ] With Apple Intelligence off, Check the Lines shows no message about it.
- [ ] A description the model refuses still shows the basic reader's lines with no error.

#### VOICE-65 · Used only where it is better

**Priority:** Must

The Apple model is used on an iOS version only after it has been measured on that version to make more lines exactly right than the basic reader with no more number errors (12.12). On an iOS version that has not been measured, it is not used.

**Acceptance**

- [ ] On a new iOS version the app has not been tested on, lines come from the basic reader only.

#### VOICE-66 · No dependence on it

**Priority:** Must

2.0 may ship with the Apple model not used at all if the basic reader meets the bars and the model does not beat it.

**Acceptance**

- [ ] Every other requirement in this document passes with Apple Intelligence turned off.

### 12.9 When things go wrong

#### VOICE-67 · Nothing said is lost

**Priority:** Must

No failure loses the user's words: not a call, leaving the app, the 3-minute limit, a crash, a force-quit, low memory or a failed reader.

**Acceptance**

- [ ] Every row of the table in VOICE-15 ends with the words still available to the user.

#### VOICE-68 · Pick up where you left off

**Priority:** Must

The words are saved on the device every few seconds while listening and whenever Check the Lines changes. If the app is closed or crashes, opening that draft again offers Pick up where you left off, which reopens Check the Lines with the words and lines as they were.

**Acceptance**

- [ ] Force-quitting the app mid-sentence, then reopening the draft, offers to pick up, with the words spoken before the quit.

#### VOICE-15 · What the user sees

**Priority:** Must

| Situation | What the user sees |
| --- | --- |
| Microphone not allowed | Typing, with a link to Settings |
| Language not supported for voice | Typing, with This language isn't supported for voice yet. You can type instead. |
| Voice still downloading | Getting voice ready, with progress; typing available |
| Voice cannot download | One line with the reason; typing available |
| No words for 10 seconds | Didn't catch anything yet |
| Too quiet or too noisy | Hard to hear you. Move the phone closer, or type instead. |
| Done Talking with no words | Didn't catch anything, with Try Again and Type Instead |
| Call, left the app, microphone taken | Check the Lines with a note saying why, and Talk more |
| Time limit | Countdown, then Check the Lines |
| App closed or crashed | Pick up where you left off |
| Reader found no charges | The words pinned above the lines in the editor as a card the user can dismiss |
| Number not said | Missing value on the line |
| Number in doubt | Check this number |
| Spoken total differs | The total note (VOICE-40) |
| Draft changed elsewhere | The note and offer in VOICE-63 |
| Any failure of the Apple model | Nothing |

**Acceptance**

- [ ] Each row can be produced on a device and shows what the table says.

#### VOICE-69 · Messages only when the user can act

**Priority:** Must

A message appears only when the user needs to do something. No message names a model, a framework or an error code.

**Acceptance**

- [ ] No message in the flow contains the words error, model or Apple Intelligence.

### 12.10 Privacy and Settings

#### VOICE-70 · On the device

**Priority:** Must

Speech is turned into words, and words into lines, on the device. In the App Store app, no audio and no words are sent anywhere.

**Acceptance**

- [ ] A full round completes in airplane mode.
- [ ] Network monitoring during a round shows no traffic caused by Describe the job (iCloud sync of the document may still run).

#### VOICE-71 · Audio is never kept

**Priority:** Must

The microphone is on only while the listening screen shows. Audio is never saved.

**Acceptance**

- [ ] The microphone indicator goes off as soon as listening stops.

#### VOICE-72 · The words stay on this device

**Priority:** Must

The user's words and staged lines are kept only on the device they were said on. They do not sync through iCloud and are not in device backups. They are removed once the lines are added and Undo has passed, when the user discards them, when the draft is deleted or finalized, and after 7 days at most. Only the added lines sync, as part of the document.

**Acceptance**

- [ ] With lines staged on an iPhone, the same draft on an iPad shows no words and no staged lines.
- [ ] After adding lines and waiting for Undo to pass, no copy of the words remains on the device.

#### VOICE-73 · Nothing in logs

**Priority:** Must

The user's words and line text never appear in logs, crash reports or diagnostics.

**Acceptance**

- [ ] A crash report produced during a round contains none of the words spoken.

#### VOICE-74 · Disclosures

**Priority:** Must

The microphone prompt uses the text in VOICE-24. If iOS shows a second prompt for speech recognition, its text matches. The App Store privacy label states that no data is collected.

**Acceptance**

- [ ] Each prompt that appears on a clean install has its agreed text.

#### VOICE-75 · Describe the job in Settings

**Priority:** Must

Settings has a Describe the job group that only reports state; the app cannot change it. Values are plain gray text.

| Row | Values |
| --- | --- |
| Microphone | Allowed, or Not allowed with a link to iOS Settings |
| Voice | Ready, Getting ready, or Not available in this language |
| Apple Intelligence | On, Off, Getting ready, or Not on this device |

A footer reads: Describe the job works on every iPhone. Where Apple Intelligence is on, it's used as a second check.

**Acceptance**

- [ ] On an iPhone 13 the Apple Intelligence row reads Not on this device and voice still works.

#### VOICE-76 · No switches

**Priority:** Must

There is no setting to turn Describe the job on or off, to choose a reader, or to choose a speech engine.

**Acceptance**

- [ ] Settings has no toggle in the Describe the job group.

### 12.11 Accessibility and iPad

#### VOICE-77 · Typing is a full path

**Priority:** Must

Anyone who cannot or prefers not to speak gets the same result by typing: the same reader, checks and Check the Lines.

**Acceptance**

- [ ] Every requirement in sections 12.3 to 12.7 passes with typed descriptions.

#### VOICE-78 · When speech isn't working for someone

**Priority:** Should

After two rounds in which no line was found, the listening screen shows once: Having trouble? You can type instead.

**Acceptance**

- [ ] Two rounds with no lines show the suggestion; it does not show again in that sheet.

#### VOICE-79 · VoiceOver

**Priority:** Must

While listening, VoiceOver announces each new line in the tray once and never reads the live words. When listening stops it announces how many lines were found. A doubtful number is read as Check this number, followed by the field and value. Check the Lines opens with focus on its heading.

**Acceptance**

- [ ] With VoiceOver on, saying two charges announces two lines and no running words.

#### VOICE-80 · Largest text and small screens

**Priority:** Must

At the largest text sizes and on the smallest supported screen, the live words scroll, the tray shrinks to a count with the amount, and Done Talking stays in view. On Check the Lines the amount and Add n lines stay in view.

**Acceptance**

- [ ] On an iPhone SE at the largest accessibility size, Done Talking and Add n lines are visible without scrolling.

#### VOICE-81 · Voice Control and Switch Control

**Priority:** Should

Every action has a unique spoken name and can be reached without touch.

**Acceptance**

- [ ] Voice Control can activate Done Talking, Type Instead, Cancel, Talk more and Add n lines by name.

#### VOICE-82 · iPad

**Priority:** Must

On iPad the sheet is a centered form sheet over the list and document. With a keyboard, Shift-Command-D opens it, Return means Done Talking while listening, and Escape means Cancel, with the same discard question (VOICE-59).

**Acceptance**

- [ ] On iPad, Escape with lines staged shows Discard n lines?

### 12.12 Quality bars and test builds

The figures here are proposed starting points and have not been measured.

#### VOICE-83 · Graded on real descriptions

**Priority:** Must

Quality is measured on a set of at least 200 real descriptions from real users, each with the correct lines written by hand, as text and as recordings in a quiet room, in a vehicle and on a job site with tools running. The descriptions come from working business owners, not from the team: 10 to 20 people in different trades and services are asked to record voice memos of real jobs outside the app, with written consent, before outside testers have Describe the job; tester reports (VOICE-88) add to the set from round V0 onward. The steps, the consent wording and how the files are kept are in Design/Describe the job real test set plan.md. Examples written or generated by the team are never used to grade, and the real set is never used to train a reader.

**Acceptance**

- [ ] The set exists, has at least 200 descriptions and three recording conditions, and is refreshed each test round.

#### VOICE-84 · Reader bars

**Priority:** Must

| Measure | Bar |
| --- | --- |
| Lines exactly right (category, unit, quantity, price, sensible description) | 85% or more |
| Quantities and prices right where said | 97% or more |
| Invented or divided prices | None |
| Wrong number shown without Check this number | Fewer than 1 in 100 lines |

The bars apply to whichever reader ships on each kind of device in 12.1.

**Acceptance**

- [ ] The scoring run on the real set meets every bar on each kind of device.

#### VOICE-85 · Speech bars

**Priority:** Must

| Measure | Quiet room | Vehicle | Job site |
| --- | --- | --- | --- |
| Words heard right | 95% | 90% | 85% |
| Numbers heard right | 98% | 95% | 92% |

The bars apply to both speech engines, so older devices are held to the same standard.

**Acceptance**

- [ ] The recordings, played through each engine, meet the bars.

#### VOICE-16 · Speed

**Priority:** Must

Words appear within about 1 second of being spoken. Check the Lines shows its first lines within 1 second of Done Talking on the slowest supported device. A second opinion, where used, arrives within about 5 seconds or not at all.

**Acceptance**

- [ ] Both timings hold on an iPhone 11.

#### VOICE-86 · Devices and iOS versions

**Priority:** Must

Every voice build is tested on one device of each kind in 12.1, on iOS 26 and iOS 27, before it goes to testers. Devices with Apple Intelligence are tested with it on, off and downloading.

**Acceptance**

- [ ] A test record exists for each device kind and iOS version for the release build.

#### VOICE-87 · Core test builds leave voice out

**Priority:** Must

The first TestFlight builds do not contain Describe the job: no button, no Settings group, no microphone prompt and no speech download (VOICE-25). The feature is left out of those builds, not hidden. In a core test build the editor's Preview button stays where it will ship, with the space for Describe the job left empty, so nothing moves when the feature arrives. The App Store version includes it.

**Acceptance**

- [ ] A core test build shows no Describe the Job button and never asks for the microphone.

#### VOICE-88 · Send This Description

**Priority:** Must

In TestFlight builds only, Check the Lines ends with Send This Description and the line Test builds only. Sends the words and lines above to the Out Loud Invoicing team. Tapping it opens a message the tester sends themselves, containing the words, the lines the reader made, the lines after the tester's changes, and the device and build. Nothing is sent without that tap. It is not in the App Store app. If Mail is not set up on the device, the same content opens in the share sheet instead. Reports are used only to improve the reader: names and addresses are replaced before a report becomes a test case, and the original messages are deleted after 90 days. The tester notes and the privacy policy say so.

**Acceptance**

- [ ] The App Store build has no Send This Description.
- [ ] In a test build, nothing leaves the device unless the tester sends the message.

#### VOICE-89 · Build label

**Priority:** Should

In TestFlight builds, Settings › About › Version shows Core test or Full test after the build number, and full test builds show the reader's version in the Describe the job group. The App Store build shows the version and build number only.

**Acceptance**

- [ ] A full test build reads 2.0 (n) · Full test.

#### VOICE-92 · Reset Test Data

**Priority:** Should

A tester tool, not a user feature. In test builds that carry the tester tools, Settings › About has a Reset Test Data row, offered only while storage is Only on This Device. It asks first, in the standard confirmation, naming the count and the device: Erase all 12 documents on this iPhone? (Erase 1 document on this iPhone? for one), with the message Numbering starts again at 0001. Your business details and settings stay. and the buttons Erase Documents and Cancel. Confirming removes every document in every state, including Recently Deleted, forgets the remembered numbers (NUM-06) and sets both Next Numbers to 1. The company details, logo, template, prefixes and other settings stay. It also clears the device-only file of Describe the job words (VOICE-72). It is never in the App Store build. (owner, December 18; Numbering; https://claude.ai/artifact/KvUH6P1naUag2AzhsAPL8T.)

**Acceptance**

- [ ] The App Store build has no Reset Test Data.
- [ ] After Erase Documents the list is empty, the business details are unchanged, and the first invoice finalized is INV-0001.
- [ ] Cancel changes nothing.

#### VOICE-90 · Building the basic reader

**Priority:** Must

The basic reader is a small word-labelling model trained for this job, together with the app's own number reader and line builder. It is the reader from the first voice round; no rules-only reader is planned for release. It is trained on examples generated for the purpose, written the way the device's speech engines write (from real transcripts collected in round V0), and it is graded only on the real set (VOICE-83). A simple rule-based labeller is kept in the code as a yardstick for scoring and as an emergency fallback; it becomes the shipping reader only by an explicit decision. Whatever is trained ships inside the app, runs on every device and changes only with an app update.

**Acceptance**

- [ ] The notes for each test round state the reader's version and its scores on the real set, beside the yardstick's.
- [ ] The trained reader scores higher than the yardstick on the real set before outside testers receive it.
- [ ] No reader or word list is downloaded or changed outside an app update.

#### VOICE-91 · Test rounds and launch

**Priority:** Must

The App Store release of 2.0 includes Describe the job in full; it is never added in a later update. Testing runs in two waves in TestFlight: core builds without voice first (VOICE-87), then full builds. Voice is tested in rounds, and a round ends when its condition is met, not on a date.

| Round | In the build | Testers | Ends when |
| --- | --- | --- | --- |
| V0 · Collect | Listening on both speech engines, Check the Lines, Send This Description; the yardstick labeller only | Internal, on at least three kinds of iPhone | About 50 real transcripts are collected, the real set is started, and no path loses words |
| V1 · Trained reader | The trained basic reader (VOICE-90) | Internal | It meets the reader bars (VOICE-84) on the real set; otherwise it is retrained and the round repeats |
| V2 · Apple model | The Apple model as a second opinion on eligible devices | Internal, with Apple Intelligence | It qualifies under VOICE-65 and is kept, or it does not and stays off |
| V3 · Outside testers | The winning setup, on testers' real jobs | 5 to 15 outside testers | The bars hold on real descriptions for two weeks |
| RC · Release candidate | The App Store build itself, with the tester tools left out | Every tester | One week with no new blocking problem; that exact build is submitted |

If the Apple model does not qualify, the app launches with the basic reader alone. If the basic reader does not meet the bars, the launch waits; Describe the job is not removed to keep a date.

**Acceptance**

- [ ] The build submitted to the App Store contains Describe the job and met VOICE-84, VOICE-85 and VOICE-16 in round V3.
- [ ] Outside testers receive a full build only after round V1 has ended.
- [ ] The build submitted to the App Store is the release-candidate build testers used, not a new one.

### 12.13 Not in 2.0

| Item | Priority | Note |
| --- | --- | --- |
| Filling the customer, address or notes from voice | Later | The words stay in What you said |
| Discount and deposit lines | Later | Kept as unchecked description lines (VOICE-44) |
| Languages other than English | Later | Spanish is the first candidate |
| Split and merge lines on Check the Lines | Later | Talk more and the line sheet cover it |
| Saying "done" to finish | Later | Risks cutting people off mid-sentence |
| Starting a description from the Action button or a Shortcut | Later |  |
| A cloud model | Later | 2.0 is fully on-device |
| Collecting descriptions from the App Store app | Later | Would change the privacy label |

---

## 13. Company profile

#### PROF-01 · One profile

**Priority:** Must

There is exactly one company profile, stored with a fixed identity so iCloud sync never creates duplicates. If duplicates appear, they are merged on launch, keeping the most recently edited value of each field.

**Acceptance**

- [ ] Setting up two new devices before the first sync results in one profile after sync.

#### PROF-02 · Fields

**Priority:** Must

The profile has: business name, address (multi-line), phone, email, website, two ID Numbers, logo and payment instructions. All are optional. The name field is labeled Business Name, with the hint Or your own name in the empty field, because some people bill under their own name; the other fields' hint is Optional (owner, December 18). The screen stays Company and the Settings row Company Profile.

ID Numbers are a group of two rows (screen 36), each a short label and a number, for a license, tax or registration number. The labels default to Lic. and Tax ID and can be changed (for example RFC, VAT, GST or Reg. no.). The group's footer reads Printed under your contact details. Tap a label to change it. The website prints after the email without https:// or a trailing slash (brindlefalls.example). The company's phone, email and address behave like the customer's (owner, December 18): the phone is formatted as it is typed, extension included (EDIT-04); an email that does not look like an address shows Check this email in the ochre status color, semibold, above the contact group's footer, and blocks nothing; and the Address field offers Apple's address suggestions while it has the cursor, choosing one filling the whole address. Only Apple's: the addresses on the user's documents are their customers', so they are not offered here (EDIT-05). A phone already saved stays as typed until it is edited. Only ID rows with a number print, after the phone, email and website, separated by vertical bars, wrapping to the next line when they don't fit (for example (515) 555-0163 · Lic. 104-2231 · Tax ID 12-3456789).

**Contact fields** (owner, December 18, option C; https://claude.ai/artifact/CmepMYLvN2LUazwW3EER8j). Business Name, Address, Phone, Email and Website are the one Settings group with their labels above the values, like Job Details: each label in secondary text above a full-width, left-aligned field, rows at least 52 points tall, inside the grouped list with its thin dividers. Address runs one to four lines. While it is empty, Company's Address opens on the numbers keyboard, because an address starts with a street number; ABC is one tap away, and an address already filled in opens on letters (owner, December 18). Job Details' address keeps the letter keyboard (EDIT-05). Names, addresses and emails are long, and a label at the left leaves them little room. Other Settings rows, ID Numbers, Payment Instructions and the letterhead keep their own layout. Apple's address suggestions show in the suggestion card the page uses (EDIT-05), headed Suggested addresses, on its own under the field so it never reads as more fields. Email offers the same domain buttons as Customer Email (EDIT-16).

**Social Security note** (owner, December 17). A sole proprietor may type a Social Security number as their tax ID without thinking that every customer will see it. When either row's number has the shape of one, a line shows under the group, above its footer: This looks like a Social Security number. It prints on every document. The shape is exactly nine digits written 3-2-4 with hyphens or spaces (000-00-0000), or nine digits with no separators; an EIN's shape (00-0000000) is not one. The label and the region make no difference. The note is in the ochre status color, semibold, with no icon. It never blocks or asks, changes nothing about what prints, and goes when the number no longer matches. The group's header (ID Numbers) and footer are unchanged; rewording them was considered and declined. Tests, previews and pictures use 000-00-0000, never a number that could be real.

**Acceptance**

- [ ] Each filled field appears on the PDF as described in PDF-03.
- [ ] With Lic. 104-2231 and no Tax ID number, the PDF prints Lic. 104-2231 and no Tax ID label.
- [ ] Renaming Tax ID to RFC and entering a number prints RFC and the number after Lic. 104-2231.
- [ ] A website entered as https://brindlefalls.example/ prints as brindlefalls.example after the email.
- [ ] Entering 000-00-0000 or 000000000 in either ID row shows the Social Security note; 12-3456789 and 104-2231 do not.
- [ ] Renaming the label to EIN or RFC does not change whether the note shows.
- [ ] On Company, a phone typed as 515555016312 shows (515) 555-0163 ext. 12 and prints that way; an email without @ shows Check this email; typing 65 Mill in Address lists Apple's suggestions, and choosing one fills the address.
- [ ] With the note showing, the number still prints, and Preview and Finalize are not blocked.
- [ ] On Company, an empty Address opens on the numbers keyboard; one with text opens on the letter keyboard.
- [ ] On Company, each contact field shows its label above a full-width value, and a four-line address wraps left-aligned and is fully visible.
- [ ] Typing 65 Mill in Company's Address shows a separate card headed Suggested addresses, each street in semibold with its town below; choosing one fills the address and closes the card.

#### PROF-03 · Payment Instructions

**Priority:** Must

Payment Instructions (for example Zelle to 555-0100, or checks payable to Brindle Falls Woodworks) are entered once and printed on every invoice, not on estimates.

**Acceptance**

- [ ] An invoice shows the instructions; an estimate does not.

#### PROF-04 · Logo cropper

**Priority:** Must

Adding a logo from Photos or Files opens a cropper. Accepted files are JPEG, PNG and HEIC images, and PDF (the first page is drawn as an image, turned the way a PDF viewer shows it when the page is saved rotated); SVG and other formats are not supported (ERR-04). The cropper opens with the whole image fitted inside the frame, so most logos need only Use. The user can drag and pinch to adjust, choose Square or Wide, and tap Fit to return to the fitted view. Pinching is never required: Fit and Square or Wide work by tapping, and with VoiceOver the image is an adjustable element (swipe up or down to zoom) with custom actions to move it. Any part of the frame the image does not cover is transparent, so it prints as white paper, and the logo is then saved as PNG. Only the cropped image is kept; to change the crop, the user chooses the image again. The app saves one standard-size image (PNG when the source has transparency, otherwise JPEG), so every template places the logo consistently. Square is for a symbol or stacked logo, Wide (3:1) for a horizontal logo or wordmark. On the PDF both print at the same height, about half an inch (36 pt): Square about 36 × 36 pt, Wide about 108 × 36 pt. The logo is optional; the company name and details print beside it whenever they are filled in, even if the logo already contains the name.

**Acceptance**

- [ ] A 4000 × 3000 photo is saved as a square or wide image no larger than 1000 pixels on its long side and under 300 KB.
- [ ] A transparent PNG logo keeps its transparency.
- [ ] A Square logo and a Wide logo print at the same height in the header, and the company name prints beside either.
- [ ] A wide logo opened in the Square frame appears fitted, with transparent space above and below; Use saves a PNG.
- [ ] With VoiceOver on, the user can fit, zoom and choose a shape without pinching.
- [ ] A one-page PDF logo opens in the cropper as an image.

#### PROF-05 · Change and remove logo

**Priority:** Must

Change Logo sits under the letterhead at the top of Company, beside its caption (PROF-07); with no logo it reads Add Logo and stands in the same place (owner, December 17). Change Logo opens a menu with Photos and Files under the heading Choose New Logo (either leads to the cropper) and Remove Logo. Remove Logo asks nothing and shows Logo removed · Undo; Undo puts back the same logo with its Square or Wide shape (owner, December 16). The message shows over the company profile sheet too, when it was opened from a document (SET-05), and its Undo can be tapped there. Changes affect drafts and new documents only. With no logo, the letterhead shows none and no placeholder image or initials, and documents show no logo area at all: the company name carries the header.

**Acceptance**

- [ ] Removing the logo removes it from draft previews and leaves finalized PDFs unchanged.
- [ ] With no logo, the profile shows Add Logo and no placeholder, and a new document's header starts with the company name.
- [ ] Remove Logo shows "Logo removed" with Undo; Undo brings back the same logo in the same shape.
- [ ] In the company profile sheet opened from José Ortega's draft, Remove Logo shows "Logo removed" over the sheet, and Undo there brings the logo back.

#### PROF-06 · First-run setup

**Priority:** Should

On first launch, setup has three steps: Estimates or quotes? (TERM-01, required), Your business, which asks for the business name (labeled Business Name, with the hint Or your own name, as on Company) and logo, with Skip and Back, and whose note reads You can add your address, ID Numbers and payment details later in Settings., then the iCloud choice from SYNC-05. Everything else is reached later from Settings. After Skip, documents show Add Your Business Name until a name, logo, address, phone or email is added (EDIT-06, SEND-10).

**Acceptance**

- [ ] Skipping the company step goes straight to the iCloud choice, then the document list.
- [ ] Setup shows Step 1 of 3, Step 2 of 3 and Step 3 of 3; with no iCloud account it shows Step 1 of 2 and Step 2 of 2 (SYNC-05).

#### PROF-07 · Preview from Company

**Priority:** Should

People filling in their details want to see where they go. The top of Company shows the document header as it prints (owner, December 17; option 1B).

- **The letterhead.** A strip of paper, white in light and dark mode, with the logo, company name, address, the phone, email and website line, and the ID numbers, down to the rule under the header. It is the same drawing as the PDF's header in the chosen template (PDF-03, PDF-07), so lines, order and wrapping always match; the title, number and dates beside it are left out. It is never shown larger than actual size.
- **It follows what is typed**, a moment after typing stops, when the fields are saved (SET-01); never on each keystroke.
- **Caption:** As it prints. Tap for the full page., with Change Logo or Add Logo beside it (PROF-05).
- **Empty.** With no name, logo or details it is empty paper, with no placeholder words (EDIT-06).
- **The full page.** Tapping the letterhead opens a full page titled Preview, with back to Company. It zooms (SEND-12) and has no actions: no More menu, Finalize, Share or Print.
- **Which document it shows** follows PDF-01's order: the most recently finalized invoice, otherwise the most recently finalized estimate, otherwise the sample job as an invoice. Drafts are never used. It is drawn fresh with the details on Company now, in the current template and paper size; the sample job carries the user's own header too. Finished documents and their stored PDFs never change.
- **One quiet line under the page** says what it is: Your latest invoice, drawn with the details on Company. Finished documents keep their original look.; the same with estimate or quote, by the word that document was finalized with; or A sample invoice, drawn with the details on Company.
- Opened as a sheet from a document (SET-05), Company has the same letterhead and the same full page.

**Acceptance**

- [ ] Typing a phone number on Company updates the letterhead after the save pause, with no tap.
- [ ] With Lic. 104-2231 and no Tax ID number, the letterhead shows Lic. 104-2231 and no Tax ID label.
- [ ] With INV-0042 as the latest finalized invoice, the full page shows it with the current company details; its stored PDF is unchanged.
- [ ] With only drafts, or on a fresh install, the full page shows the sample job with the user's own header.
- [ ] With no name, no logo and no details, the letterhead is empty paper with no placeholder words.
- [ ] The full page has no More menu, Finalize, Share or Print.
- [ ] From José Ortega's draft, the Company sheet shows the letterhead and opens the full page, and Remove Logo's Undo works over the sheet.

---

### 13.1 Estimate or Quote

The user chooses whether the documents they send before a job are called estimates or quotes. The word names those documents everywhere in the app and on their PDFs, and sets their number prefix. Invoices are not affected. Internally the document type stays estimate; only the word changes.

#### TERM-01 · Choosing in setup

**Priority:** Must

The first setup step, before Your business, is Estimates or quotes? (screen 01b): Step 1 of 3, with the line Use the word your customers expect. It names your documents and their numbers., two choice cards, Estimate (EST-0001 · Estimate total) and Quote (QUO-0001 · Quote total), and the footer Invoices stay invoices. You can change this later in Settings. Nothing is chosen at first and Continue is disabled until the user picks one (screen 01c). The step has no Skip. It shows on every new device, even one that will sync an earlier choice; the most recent choice wins across devices (TERM-02).

**Acceptance**

- [ ] A fresh install opens on Estimates or quotes? with neither card chosen, Continue disabled and no Skip.
- [ ] Choosing Quote and Continue goes to Your business, whose line reads This goes at the top of every quote and invoice.

#### TERM-02 · The setting

**Priority:** Must

Settings › Documents starts with Estimate or Quote, written with both capitals, showing Estimates or Quotes (screen 35). It opens a choice screen of the same name (screen 35h) with Estimates (EST-0020 · Estimate total) and Quotes (QUO-0020 · Quote total), using the real next number, and the footer Names new documents and drafts. Finished documents keep the word and number they were finalized with. The choice is synced with the company settings (SET-01); if two devices change it before syncing, the later change wins.

**Acceptance**

- [ ] The row reads Estimate or Quote, with both capitals, and shows the current choice.
- [ ] Changing it on iPhone changes it on iPad after sync.

#### TERM-03 · Switching

**Priority:** Must

Choosing the other word asks once (screen 35i): Call them quotes? New quotes and your 2 drafts will say Quote, numbered from QUO-0020. Your 18 finished estimates keep EST numbers and their PDFs., using the real counts and next number, with Call Them Quotes and Cancel. Switching back reads Call them estimates? with Call Them Estimates. When there are no estimates or drafts yet, the switch happens without asking. With one draft the first sentence reads New quotes and your draft will say Quote, numbered from QUO-0020.; with none, New quotes will say Quote, numbered from QUO-0020. With one finished estimate the second reads Your finished estimate keeps its EST number and its PDF.; with none it is left out. The second sentence describes finished estimates by the word and prefix they were issued with, whichever way the switch goes; when they don't all share one word and prefix it reads Your 6 finished documents keep their numbers and their PDFs. Version drafts are not counted as drafts, because they keep their original's word (TERM-05). Switching can be done any number of times.

**Acceptance**

- [ ] With 2 estimate drafts and 18 finished estimates, choosing Quotes shows the sheet with those counts; Cancel leaves Estimates chosen.
- [ ] With no estimates at all, choosing Quotes switches without a sheet.
- [ ] After switching to Quotes, choosing Estimates again says the 4 finished estimates keep EST numbers, not quotes.

#### TERM-04 · Prefix and numbers

**Priority:** Must

The default prefix follows the word: EST for estimates, QUO for quotes. A prefix the user changed in Settings › Numbering (NUM-04) is kept when switching. The default never moves onto the invoice prefix or one invoices have used before, because estimates and invoices cannot share one (NUM-04): if invoices use QUO, or used it before, switching to Quote keeps EST, and the switch confirmation shows that number; once the invoice prefix changes, the next switch follows the word again. Numbers form one sequence for the document type across switches (NUM-02, NUM-06): after EST-0019 the next is QUO-0020, and switching back continues from there (EST-0023 after QUO-0022). Duplicate detection (NUM-05) compares the type, prefix and number together.

**Acceptance**

- [ ] After EST-0019, switching to Quote and finalizing gives QUO-0020.
- [ ] With the prefix changed to COT, switching to Quote keeps COT.
- [ ] With the invoice prefix set to QUO, switching to Quote keeps estimates at EST and the confirmation says numbered from EST-0019.
- [ ] With QUO-0007 a finalized invoice and the invoice prefix since changed to INV, switching to Quote keeps estimates at EST.

#### TERM-05 · What a switch changes

**Priority:** Must

Finished documents keep, forever, the word, number and PDF they were finalized with: EST-0018 still shows Estimate total on its screen and its PDF after a switch to quotes, and the list can mix EST and QUO numbers (screen 05f). Drafts follow the current word: title, total label and, at finalize, the current prefix. A new version keeps its original's number and word (EST-0018 v2 is an Estimate), because versions always keep their number (LIFE-04). An invoice's Re: line shows the source's number as issued (Re: EST-0018).

**Acceptance**

- [ ] After switching to Quote, EST-0018 still reads Estimate total on screen and on its PDF.
- [ ] An estimate draft started before the switch shows Quote draft and finalizes as QUO-0020.
- [ ] Replace with New Version on EST-0018 after the switch gives EST-0018 v2, titled Estimate.

#### TERM-06 · Lists, search and export

**Priority:** Must

The list filter (LIST-07), the New sheet (screen 10b), Choose an estimate or quote (NEW-04) and the Export switch (EXP-01) use the current word, and each shows every document of the type, whichever word it was finalized with. Search matches either prefix as typed. In the CSV (EXP-02), the type column holds each document's own word (estimate or quote).

**Acceptance**

- [ ] After switching, the Quotes filter shows QUO-0020 and EST-0018 together.
- [ ] The CSV row for EST-0018 has type estimate and the row for QUO-0020 has type quote.

#### TERM-07 · Copy

**Priority:** Must

Every user-facing use of the word, including articles (an estimate, a quote), plurals, totals, button titles, sheet messages, empty states, VoiceOver labels and errors, comes from the current word, or from the document's own word for a finished document. The full list is in the Styling Guidelines voice table. Status words (Open, Accepted, Declined, Expired), Prepared for and Valid until do not change. The word has two forms: a title-style form for buttons, menu items, titles and row labels (New Quote, Delete Quote, Share Quote, Start Invoice from Quote, Choose a Quote, Next Quote) and a lowercase form for running text (There's no customer on this quote.), as Styling Guidelines section 3.3 sets out.

**Acceptance**

- [ ] With Quote chosen, the New sheet reads New Quote, the estimate menu reads Delete Quote and the finalized card reads Share Quote.
- [ ] With Quote chosen, no screen in a full walk-through shows the word estimate except on documents finalized as estimates.

#### TERM-08 · Words offered

**Priority:** Must

2.0 offers Estimate and Quote only. Other words (such as Bid or Proposal) could be added later on the same structure; free text is not offered.

**Acceptance**

- [ ] The choice screen lists exactly Estimates and Quotes.

#### TERM-09 · Spanish

**Priority:** Could

For the Spanish release (L10N-04), the choice maps to Presupuesto (estimate) or Cotización (quote); prefixes are decided then (27.2). Nothing is built for this in 2.0.

**Acceptance**

- [ ] Not tested in 2.0.

#### TERM-10 · The Labor or Time setting

**Priority:** Must

The first line category is called Labor. A business that does not think of its work as labor can call it Time instead. Settings › Documents has a Labor or Time row directly under Estimate or Quote, showing Labor or Time (screen 35). It opens a choice screen of the same name (screen 35j) with Labor (Labor · 6 hr × $85.00) and Time (Time · 6 hr × $85.00), a checkmark on the current one, and the footer The name for hours and days of work on your lines. Changes drafts and new documents. Finished documents keep the word they were finalized with. The choice is synced with the company settings (SET-01); if two devices change it before syncing, the later change wins.

**Acceptance**

- [ ] The row reads Labor or Time and shows the current choice.
- [ ] Changing it on iPhone changes it on iPad after sync.

#### TERM-11 · Labor by default, never prompted

**Priority:** Must

The word is Labor on every new install, in every region; nothing sets it from the kind of business, the device or what the user types. The setting appears only as the Settings row in TERM-10. It is not a setup step, and no tip, banner, hint, empty state, message or Describe the job screen mentions it or suggests changing it.

**Acceptance**

- [ ] A fresh install shows Labor, Materials, Other, and first-run setup has no step about it.
- [ ] No screen other than Settings › Documents and the choice screen shows the words Labor or Time together.

#### TERM-12 · Switching

**Priority:** Must

Choosing the other word takes effect at once, with no confirmation, and can be done any number of times. Nothing is renumbered, recalculated or lost.

**Acceptance**

- [ ] Tapping Time moves the checkmark and returns no sheet; an open draft then shows Time · 6 hr × $85.00.

#### TERM-13 · What the word changes

**Priority:** Must

The word names the first category everywhere in the app: the category control on both line sheets (LINE-02), the detail line in the editor and Preview (EDIT-07), Check the Lines (VOICE-07), the Taxable by Default list (TAX), validation messages and VoiceOver labels, including lowercase forms (a labor line, a time line). The word is a single capitalized word in labels (Labor, Time) and lowercase in running text. Nothing else changes: the charge-by choices (Hours, Days, Flat), tax defaults, amounts and totals are the same. Documents store one category for this kind of line, not the word, so a line made under one word is the same category under the other on every device. Examples in this document use Labor.

**Acceptance**

- [ ] With Time chosen, the line sheet control reads Time, Materials, Other and a 3.5-hour line at $80 shows Time · 3.5 hr × $80.00.
- [ ] Switching the word changes no amount, tax or total on any document.

#### TERM-14 · Finished documents

**Priority:** Must

Drafts show the current word. A finished document's PDF is never redrawn (LIFE), so where a template prints the category (the detail line in Compact, PDF-04) it keeps the word in force when it was finalized. A new version or a duplicate of that document is a draft and uses the current word.

**Acceptance**

- [ ] A Compact invoice finalized under Labor still reads Labor, 6 hr × $85.00 under the line on its PDF after a switch to Time.
- [ ] Replace with New Version on that invoice, after the switch, shows Time · 6 hr × $85.00 in the editor.

#### TERM-15 · Labor or Time in Describe the job and in Spanish

**Priority:** Must

The reader understands labor, time, helper and crew words the same way whichever word is chosen (VOICE-41); only the category name shown follows the setting. Descriptions are never rewritten: Labor said aloud stays Labor in a line's description when the setting is Time. For the Spanish release (L10N-04) the pair is translated as a pair, with Labor's equivalent as the default; nothing is built for that in 2.0.

**Acceptance**

- [ ] With Time chosen, six hours of labor at 85 gives a line described Labor with the detail Time · 6 hr × $85.00.

---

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
- Remind If No Customer: a switch at the end of the group, on by default. Footer: Asks when you finalize a document without a customer. Turned off, finalizing never asks about a missing customer (SEND-10); the business details question still shows.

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

## 15. Data, sync and export

#### DATA-01 · Storage

**Priority:** Must

Documents, lines, the profile and synced settings are stored with SwiftData. PDF bytes, thumbnails and the logo use external storage attributes. Files written for sharing are temporary and removed after use.

**Acceptance**

- [ ] The app keeps no document content outside the SwiftData store, apart from three device-only items: the Describe the job words file (VOICE-72), the draft thumbnail cache, and device preferences such as the last filter and the last export date.

#### DATA-02 · Typed model

**Priority:** Must

Types, states, categories and units are stored as enumerations, quantities and prices as decimals. Raw text is kept only while a field is being edited.

**Acceptance**

- [ ] No stored property holds a number as text.

#### DATA-03 · Schema discipline

**Priority:** Must

The schema is declared as a frozen versioned schema with a migration plan from 2.0 onward, and is compatible with CloudKit: every attribute optional or defaulted, no unique constraints, all relationships optional. The production CloudKit schema is deployed before the first TestFlight build, because TestFlight builds use the production environment. The model, including the attributes Describe the job needs, is therefore final by then, and later versions only add to it.

**Acceptance**

- [ ] Changing a model property requires a new schema version and a migration stage.

#### SYNC-01 · Automatic iCloud sync

**Priority:** Must

Following Apple's iCloud guidance, sync is on by default: when the user is signed into iCloud and has chosen Use iCloud (SYNC-05), data syncs automatically through their private CloudKit database with no manual steps. When iCloud is unavailable (signed out, turned off for the app in iOS Settings, or no network), the app works locally without alerts and syncs when it becomes available.

**Acceptance**

- [ ] A draft created on iPhone appears on iPad signed into the same Apple Account.
- [ ] With iCloud signed out, the app works normally, shows no alert, and Settings shows On this iPhone only.

#### SYNC-05 · Choosing iCloud

**Priority:** Must

The first time the app opens, it asks once whether to keep documents in iCloud so they are on all the user's devices, with two choices: Use iCloud (default, highlighted) and Only on this iPhone (or iPad). The choice covers all data; there is no per-document choice. If the user is not signed into iCloud, the question is skipped, setup has two steps (Step 1 of 2 and Step 2 of 2), and the app works locally with nothing synced. The first time an iCloud account becomes available after that, the app asks the same question once, as a sheet over Documents with the same two choices and wording as screen 02; nothing syncs until it is answered, and it is never asked again. Settings shows the current choice and lets the user change it at any time without restarting the app.

Only on this iPhone says what is at stake. In setup, the line under the buttons reads With Only on this iPhone, deleting the app deletes your documents. You can change this any time in Settings. (screen 02). In Settings › iCloud the choice's subtitle reads Deleting the app deletes your documents (screen 40). When it is the current choice, Settings › iCloud adds a Your copy group (screen 40b): Last export, showing the date of the last completed export on this device (EXP-01) or Never, and Export documents, which opens Export. Its footer reads Your iPhone backup includes your documents. Export to keep a copy anywhere. There is no reminder alert or badge. A backup that Out Loud Invoicing can restore is deferred (27.1).

**Acceptance**

- [ ] A fresh install signed into iCloud shows the choice once; it does not appear on later launches.
- [ ] A fresh install with no iCloud account shows Step 1 of 2 and Step 2 of 2 and no iCloud question. Signing in to iCloud later and opening the app shows the question once; until it is answered nothing reaches CloudKit.
- [ ] Choosing Only on this iPhone keeps all data on the device and nothing reaches CloudKit.
- [ ] Switching to Use iCloud in Settings starts syncing existing documents without a restart and without duplicates.
- [ ] Switching to Only on this iPhone keeps every document on the device, stops syncing, and explains that copies already in iCloud stay there until removed from iOS Settings.
- [ ] With Only on this iPhone chosen on a fresh install, Settings › iCloud shows Last export · Never; after a Save to Files export completes, it shows that day's date.
- [ ] With Use iCloud chosen, the Your copy group is not shown.

#### SYNC-02 · Sync status

**Priority:** Should

Settings shows the iCloud state: syncing, up to date, not signed in, or a problem with a short explanation.

**Acceptance**

- [ ] Signing out of iCloud changes the status within a minute.

#### SYNC-03 · Conflicts

**Priority:** Must

Finalized documents never change, so conflicts are limited to drafts, statuses and settings (a draft that is finalized on one device while it changes on another is covered by SYNC-06). The most recent change wins per record, with no prompt; this includes Mark Paid and Mark Unpaid made on different devices (void is the exception and always wins, LIFE-06). A draft edited on two devices at once keeps the later save.

**Acceptance**

- [ ] Marking the same invoice paid on two devices results in one Paid state.
- [ ] Marking an invoice unpaid on one device after it was marked paid on another leaves it unpaid on both after sync.

#### SYNC-06 · Finalizing wins

**Priority:** Must

Once a document is finalized on any device it stays finalized on all of them, in the same way that void is final (LIFE-06). An edit made to the same draft on another device, before that device learned of the finalize, is dropped when the devices sync: the finalized content, number, totals and PDF stand. If the same draft was finalized on two devices while both were offline, the earlier finalize stands; the later one is discarded and its number is skipped (NUM-06). The device whose version was discarded says so once, on that document's screen, and that if the user already sent their copy they should send this one again. Nothing is renumbered and no stored PDF is redrawn.

**An editor left open** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). When the editor holds a document that is no longer a draft, because it was finalized or deleted somewhere else, it stops taking input and closes: to the document's screen with the message EST-0019 was finalized., or to Documents with This draft was deleted. Nothing typed after that is written anywhere. It cannot happen on one device today; sync will need it.

**Acceptance**

- [ ] Finalize a draft on an iPhone that is offline, change a line of the same draft on an iPad, then reconnect both: both show the finalized document with the iPhone's lines, total and PDF.
- [ ] Finalize the same draft on two offline devices, then reconnect: both show one finalized document, with the number and PDF of the earlier finalize, and the next document takes the number after the skipped one.
- [ ] A finalized document never returns to Draft on any device.
- [ ] With a draft open in the editor and deleted behind it, the next change closes the editor to Documents with "This draft was deleted.", and the draft is not in the list.
- [ ] With a draft open in the editor and finalized on another device, the editor closes to the finished document with "EST-0019 was finalized."

#### SYNC-04 · Account changes

**Priority:** Must

If the iCloud account changes, the app shows the new account's data and never merges two accounts' documents.

**Acceptance**

- [ ] Signing into a different Apple Account does not show the previous account's documents.

#### EXP-01 · Export

**Priority:** Must

Export (Settings › Export) lets the user choose a date range and document types, shows what will be produced, and then saves or shares it.

- **Range:** This year, Last year or Custom. Custom shows From and To rows in action blue; each opens the compact calendar (DATE-04), and a To date earlier than the From date cannot be chosen. A document is in the range when its issue date (the finalize date printed on the PDF, DATE-01) falls within it, both ends included.
- **Types:** Estimates and Invoices switches, both on by default.
- **What is included:** finalized documents only. Drafts and documents in Recently Deleted are never included. For a document with newer versions only the current version is included; earlier versions stay in Previous Versions (LIFE-09). Void invoices are included, with the VOID mark on every page (PDF-06), and paid invoices with the PAID mark (PDF-11).
- **Summary:** a card names the folder (Out Loud Invoicing 2026 for a full year, Out Loud Invoicing Jul 1 – Dec 8, 2026 for a custom range) and says how many PDFs it holds, with a spreadsheet (CSV), and that void invoices are marked VOID. It updates as the range or types change.
- **Nothing to export:** when the choices match no documents (for example both switches off, or an empty range), the card reads No finished documents in this range, with Turn on Estimates or Invoices, or choose another range under it, and its folder icon turns gray (screen 41d). The buttons stay enabled; tapping either one explains that there is nothing to export instead of writing an empty folder.
- **Save to Files** (the main button) opens the system Save to Files picker and writes the folder, unzipped, wherever the user chooses (On My iPhone, iCloud Drive or another provider).
- **Share as zip** (a secondary text button) puts the same contents in one zip, named like the folder, and opens the share sheet for emailing or AirDropping.
- **Contents and names:** each PDF uses the same file name as when shared (SEND-05, for example INV-0042 Rosa Kettering.pdf; INV-0042 v2 Rosa Kettering.pdf for a new version). The CSV is named after the folder (Out Loud Invoicing 2026.csv) and follows EXP-02. If two files would get the same name (for example duplicate numbers from offline devices, NUM-05), the later one gets (2), then (3), before the extension.
- **Progress and failure:** while files are prepared, the two buttons are replaced by a card reading Preparing (n) documents with a progress bar and (done) of (n), and an outlined Cancel button (screen 41e). Cancel, or a failure such as running out of storage, leaves nothing half-written: no partial folder or zip is saved or shared, and a failure shows a plain message saying what happened and to try again. Temporary files are always removed.
- **Last export:** a completed export (Save to Files written, or the zip shared from the share sheet) records its date on this device. It is not synced, and a cancelled or failed export does not count. Settings › iCloud shows it when documents are kept only on this device (SYNC-05).

**Acceptance**

- [ ] Save to Files for last year writes a folder with one PDF per finalized document and a CSV with one row each, with no zip.
- [ ] Share as zip opens the share sheet with one zip containing the same files.
- [ ] Choosing Custom shows From and To rows in action blue; each opens the compact calendar, and the summary updates its count and folder name.
- [ ] A To date earlier than the From date cannot be chosen.
- [ ] An invoice finalized on Dec 31 is in This year; one drafted on Dec 31 and finalized on Jan 2 is in the next year.
- [ ] Drafts and documents in Recently Deleted are never exported.
- [ ] After INV-0042 gets a new version, the export holds INV-0042 v2 Rosa Kettering.pdf and not the original.
- [ ] A void invoice is exported with VOID on every page.
- [ ] With both switches off, the card reads No finished documents in this range, and tapping Save to Files explains why without opening the picker.
- [ ] Two documents that would share a file name are saved as name.pdf and name (2).pdf.
- [ ] Cancelling during Preparing leaves no folder or zip behind.
- [ ] A completed Save to Files updates Last export; a cancelled export does not.
- [ ] The CSV in last year's folder is named Out Loud Invoicing 2025.csv and its row count equals the number of PDFs.

#### EXP-02 · CSV columns

**Priority:** Must

The CSV has: type, number, version, status, customer, job name, address, issue date, due or valid-until date, subtotal, tax, total, currency, paid date, voided date and source estimate number. Dates are ISO 8601 and amounts use a dot decimal. It has a header row, then one row per exported document (the same set as the PDFs, EXP-01), sorted by issue date, oldest first, then by number. Subtotal and tax are filled whether or not tax applies (tax 0.00 when none), so every row has the same columns. Should line-level columns ever be added, an unfinished line's missing quantity, rate and amount are left empty, never 0 (PDF-04).

**Acceptance**

- [ ] The CSV opens correctly in Numbers and Excel.
- [ ] The CSV rows are in issue-date order and match the PDFs in the folder one to one.

---

## 16. Layout on iPad and iPhone Duo

#### ADAPT-01 · Compact width

**Priority:** Must

On iPhone and folded iPhone Duo, screens stack: list, then document; the line sheet slides up from the bottom. Side-by-side button pairs (SEND-04) stack, filled button first, at accessibility text sizes or when a label would not fit.

A folded iPhone Duo is compact width, but its outer display is wider and shorter than other iPhones. There, iOS moves the status bar and the toolbar (Back, Share, More, Settings) to a bar down the side of the display. The app lets the system do this and does not draw its own version. Buttons with text labels (New, Describe the Job, Preview, Cancel, Done) stay in horizontal bars, because iOS only moves icon buttons to the side; the search field goes wherever iOS places it. Less of the page is visible at once, so every screen scrolls.

**Acceptance**

- [ ] All flows in this document work at compact width.
- [ ] On a folded iPhone Duo, every toolbar action is reachable from the side bar or its overflow menu, and no content sits under the side bar or the camera.


#### ADAPT-02 · Regular width

**Priority:** Must

On iPad and unfolded iPhone Duo, the list and the selected document appear side by side. The line sheet appears as a side panel next to the page; Add Line Item opens it on the new row, as on iPhone (EDIT-09).

Describe the job and the New sheet appear as centered form sheets (screen 46b). Finalizing shows no sheet: the Finalized card sits at the top of the document's pane (SEND-09). Preview replaces the document in the document pane, with Edit to go back, because it is a page rather than a task. The Top bubble (LIST-13) sits at the bottom of the list column, above that column's bottom bar, never in the document pane. Settings is pushed in the list's column, as on iPhone (SET-05, decided December 14, replacing the form sheet). The top of the list follows the same rules in the list column: the large Documents title, the owed total under it, and the title menu once scrolled (LIST-06, LIST-07).

On an open iPhone Duo the inner display is regular width whichever way it is held. Held wide, the list keeps its bar across the top and iOS places the document's toolbar down the side of the display; the line panel and centered sheets keep horizontal bars. Held tall, bars stay across the top as on iPad. When the device is half folded, the list and the document take equal halves so that nothing sits in the fold; the standard split view does this by itself. When Out Loud Invoicing shares the inner display with another app (Split View), it uses whichever layout fits the width it is given.

In the document pane, a PDF is shown as a page at actual size or smaller, centered (SEND-12), and the editor page is capped at the real page's width and centered (EDIT-01). Neither stretches to fill a wide pane.

**Acceptance**

- [ ] Selecting a row on iPad shows the document beside the list.
- [ ] Editing a line on iPad shows the sheet as a side panel, with the whole page visible.
- [ ] On iPad, Describe the job opens as a centered form sheet over the list and document.
- [ ] On an open iPhone Duo, the list and document appear side by side held wide and held tall, and no control or line of the document sits in the fold when the device is half folded.

#### ADAPT-03 · Folding and resizing

**Priority:** Must

Folding or unfolding iPhone Duo, half folding it, rotating, entering or leaving Split View, or resizing a window keeps the open document, scroll position, open line and any typed text. iOS reports each of these as a change of size, not as the app closing, and the app treats them the same way.

**Acceptance**

- [ ] Unfolding iPhone Duo while typing a line description keeps the text and the open line.
- [ ] Folding iPhone Duo with Describe the job listening keeps the sheet open and the words heard so far.

#### ADAPT-04 · Keyboard and pointer

**Priority:** Should

On iPad with a hardware keyboard, Command-N starts a new document, Command-F focuses search, Return in the line sheet's last field means Add Another Line (LINE-07), and Escape closes the sheet. Command-P prints a finished document and does nothing on a draft, in the editor or in Preview (SEND-07). Command-S opens Save to Files for a finished document and does nothing on a draft (SEND-15). Shift-Command-P opens Preview from the editor. There is no shortcut for the list's Top bubble: the status bar tap and the bubble cover it (LIST-13). Shift-Command-S shares a finished document, Shift-Command-D opens Describe the job in the editor, and Command-D duplicates the selected document for the same customer, the first of Duplicate's two choices (NEW-07). All appear in the menu shown when Command is held.

**Acceptance**

- [ ] Each shortcut works with a hardware keyboard attached.
- [ ] Command-P on INV-0042 opens the print panel; in the editor and in Preview it does nothing.
- [ ] Command-S on INV-0042 opens the system save screen; in the editor and in Preview it does nothing.

#### ADAPT-05 · Follow the system layout

**Priority:** Must

Layout depends only on the space the app is given (size classes, safe areas and the size of its window), never on which device it is, which way it is turned, or a fixed screen size. Screens are built from standard containers (split view, navigation stack, toolbar, inspector, sheet) so that iOS can place bars, avoid cameras and folds, and support devices and poses that do not exist yet. Every toolbar button has both a symbol and a title, so iOS can show it in a top bar, a side bar or an overflow menu. Where a golden screen for iPad or iPhone Duo and the standard behavior of the current iOS disagree, the system behavior wins and the golden screen is redrawn. The same holds on iPhone for confirmations, alerts, menus and sheets: they are built with the standard iOS presentations and appear however the current iOS shows them. The list's title and its menu are the system's own, placed by iOS in the list column on every device (LIST-07). A floating control such as the list's Top bubble (LIST-13) is placed by the safe area and the bar it sits above, never by fixed measurements. A golden screen fixes their wording and buttons, not a layout to rebuild by hand.

**Acceptance**

- [ ] No layout code checks the device model, the interface idiom, the interface orientation or the screen's dimensions.
- [ ] Every toolbar button has a symbol and a title.
- [ ] Before each release, and after each new iOS version or Apple device, scenario I is run on every pose of iPhone Duo in Xcode's Device Hub.

---

## 17. Language and regions

#### L10N-01 · Ready for translation

**Priority:** Must

Every user-facing string, including PDF labels, error messages and plurals, is in a String Catalog. No user-facing text is assembled by joining fragments in code.

**Acceptance**

- [ ] Exporting the catalog lists every visible string in the app.

#### L10N-02 · Locale-aware formatting

**Priority:** Must

Numbers, currency and dates are formatted and parsed using the device locale. Dates are always written in the Gregorian calendar, whatever calendar the device is set to (DATE-06).

**Acceptance**

- [ ] With region Mexico, totals show MXN formatting and dates use day-month order.

#### L10N-03 · Layout tolerance

**Priority:** Must

Layouts accommodate text 40% longer than English without truncating labels or buttons.

Right-to-left languages, such as Arabic and Hebrew, are not supported in 2.0. Views use leading and trailing alignment rather than left and right, so mirrored layouts can be added later. PDF templates are left to right.

**Acceptance**

- [ ] A pseudo-localized build with 40% longer strings shows no clipped controls.

#### L10N-04 · Spanish release

**Priority:** Could

Spanish (Mexico and Latin America) is released after 2.0 is stable. It includes translated UI and PDF labels, the basic reader's Spanish number forms, trade words and trained model, and Spanish speech recognition.

**Acceptance**

- [ ] Planned for a later release; 2.0 must not block it.

---

## 18. Accessibility

#### A11Y-01 · Dynamic Type

**Priority:** Must

All screens support every text size up to the largest accessibility size. Side-by-side controls stack at accessibility sizes. The document page scales as a whole and can be zoomed.

**Acceptance**

- [ ] At the largest size, the line sheet's fields stack and nothing is clipped.

#### A11Y-02 · VoiceOver

**Priority:** Must

Every control has a label; rows read as type, number, customer, amount and status, and a draft row, which has no share button, is one element; the page reads lines as description, detail, amount and any note; the line sheet announces its label, its status and amount, and the document total after the amount, and says On the estimate once, quietly, when the line first becomes complete; its checkmark is read as Done (LINE-02); when the sheet closes on a new line, VoiceOver says Line 4 added, $170.00 (EDIT-10), and the line reads Just added while tinted; the Job Details row reads Job Details with Collapsed or Expanded (EDIT-04); the editor's top-bar checkmark is read as Done (EDIT-02); Choose from Contacts is read by name. The keyboard bars' helpers are read as sentences: Add a quarter hour, Add half an hour, Add one hour, Add half a day, Add one day, Add a half, Add one, Next field, Add at gmail.com (and each domain the same way), and Add Another Line; each has an identifier so it stays reachable and testable whatever the keyboard bar's place in VoiceOver's order (LINE-02, LINE-03, EDIT-16). The list's title reads as its filter (Invoices, or Unpaid Invoices) and as a button that opens the filter choices (LIST-07). The owed total reads Owed to you, then the amount, and the count line after it (2 unpaid invoices, 1 overdue). The list's Top bubble reads Scroll to top and, while VoiceOver runs, is there whenever the Owed to you header is folded away, after the rows and before the bottom bar (LIST-13). While listening (VOICE-02), VoiceOver does not read live words, which would talk over the user and reach the microphone. Each line added to the tray is announced once at low priority (Line added: oak treads, 6 each, 270 dollars), and when listening stops it announces Listening stopped. 4 lines to check. The outlined Share button reads Share Invoice INV-0042 (or Share Estimate EST-0018). Right after finalizing, VoiceOver starts on the Finalized card and reads it as one element: Finalized as INV-0042. Ready to send to Rosa Kettering. (SEND-09). The letterhead on Company is one button, read as the header's text, with the hint Opens the full page (PROF-07). A page on screen offers the actions Zoom In and Zoom Out and says the new size (SEND-12). Menu items, Print among them, are read by their titles, because iOS reads a menu item by its title; the menu belongs to the document on screen or the row that was pressed. Undo messages are announced (INV-0041 marked unpaid. Undo available; likewise EST-0018 marked open, EST-0018 deleted and Logo removed), and Undo stays reachable as an action while the message shows. While VoiceOver or Switch Control is running the message stays 15 seconds in place of five, and it does not leave while it has accessibility focus (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). An app cannot tell that Voice Control is on, so with Voice Control alone the message keeps its five seconds: a known limit. Questions before an action read their title, then their message, then their buttons. Duplicate reads as its title, then For Rosa Kettering or For a New Customer (NEW-07). In Recently Deleted each row has the actions Restore and Delete Now, double-tap opens its sheet, and a restore is read as EST-0017 restored, with Show (LIFE-08).

**Acceptance**

- [ ] A VoiceOver user can create, finalize and share an invoice without sighted help.
- [ ] With VoiceOver on, describing a job announces each new line once and no live words, then the number of lines to check.
- [ ] Right after finalizing, VoiceOver reads the card first, as one element: Finalized as EST-0019. Ready to send to José Ortega. (SEND-09).

#### A11Y-03 · Targets and contrast

**Priority:** Must

Touch targets are at least 44 by 44 points. Body text and amounts meet 7:1 contrast against their background; all other text meets 4.5:1 (3:1 for large text). Both hold in light and dark mode (Styling Guidelines 2.5). Status is never shown by color alone.

**Acceptance**

- [ ] An accessibility audit in Xcode reports no contrast or target-size issues.
- [ ] With Reduce Transparency on, with Increase Contrast on, and with Liquid Glass set to Tinted in the Settings app, every bar button is readable (VIS-04).

#### A11Y-04 · Reduce Motion

**Priority:** Must

With Reduce Motion on, scroll-to-line, sheet transitions and the listening animation use simple fades or no animation.

**Acceptance**

- [ ] With Reduce Motion on, the listening indicator does not pulse.

---

## 19. Visual design

#### VIS-01 · Palette

**Priority:** Must

The app uses the Coastal Deep palette defined in the Styling Guidelines: navy ink #0B2033, blue accent #1B5D8C, accent tint #E0EAF3 and background #EEF2F6, with dark-mode values. Status colors are custom and apply to the status word only: Paid and Accepted green (#1E6B47), Unpaid and Expired ochre (#7A5410), Overdue rust (#93391C); Draft, Open, Declined, Void and Replaced use secondary text. No gradients. Documents (the PDF, the preview and the editor page) do not use the palette: they are black on white with the Stone total band (PDF-09).

**Acceptance**

- [ ] Colors are defined once in the asset catalog with light and dark variants; no color literals appear in views.

#### VIS-02 · Type and icons

**Priority:** Must

The interface uses SF Pro (the system font) and SF Symbols.

**Acceptance**

- [ ] No custom fonts or icon images are bundled for the interface. The only bundled font is the document face (PDF-01), which the interface never uses outside the document page.

#### VIS-03 · App icon

**Priority:** Must

The app has an Out Loud Invoicing app icon and logo mark, to be designed separately, with light, dark, clear and tinted variants.

**Acceptance**

- [ ] Design is pending; the requirement is a release blocker.

#### VIS-04 · System bars

**Priority:** Must

Navigation bars, bottom toolbars, keyboard bars and a sheet's pinned actions are iOS's own, with its glass; where the app pins a bar itself (the editor's and Preview's main buttons), it uses the system's glass buttons. The app adds no background, divider or shadow to a bar. One action per bar is tinted. Content (rows, cards, the page) has no glass, blur or material effect. There is no exception for the Documents search field: it is iOS's own, and so that it does not sit white on the pale page, the list's bottom scroll edge is hard, which puts Search and New on a plain band. An app-drawn search capsule with a hairline edge was tried first and turned down (December 18; https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL): opening system search from it moved the field to the top of the screen instead of above the keyboard, and the toolbar would only show it at a fixed width.

**Acceptance**

- [ ] No bar in the app has a custom background or a divider above it.
- [ ] With Reduce Transparency on, every bar button is readable.

---

## 20. Performance

| ID | Measure | Target on an iPhone 13-class device |
| --- | --- | --- |
| PERF-01 | Cold launch to an interactive document list, 1,000 documents | Under 1.5 seconds |
| PERF-02 | List scrolling, 1,000 documents | Steady 60 frames per second, no file work on the main thread |
| PERF-03 | Search update per keystroke, 5,000 documents, including line descriptions and notes | Under 100 ms |
| PERF-04 | Typing in any field | No visible lag; no store save per keystroke |
| PERF-05 | Preview of a three-page document | Under 1 second |
| PERF-06 | Describe the job: first lines on Check the Lines after Done Talking, on the slowest supported device (VOICE-16) | Under 1 second; an Apple model second opinion within about 5 seconds or not at all |
| PERF-07 | Storage for 1,000 finalized one-page documents | Under 300 MB including PDFs and thumbnails |
| PERF-08 | Editor scrolling, one document with 200 lines | Steady 60 frames per second |
| PERF-09 | Preview of a 10-page document | Under 2 seconds |
| PERF-10 | Finalize of a 10-page document, PDF and thumbnail | Under 3 seconds |

All performance targets are Must and are measured with Instruments on a release build. There is no limit on the number of lines in a document.

---

## 21. Privacy and security

#### PRIV-01 · No data collection

**Priority:** Must

The app has no accounts, no analytics, no advertising and no third-party SDKs. Crash information comes only from Apple's built-in reporting for users who opt in through the system. The App Store privacy label is Data Not Collected.

**Acceptance**

- [ ] Network inspection during normal use shows traffic only to Apple services (iCloud, system speech and model assets, and Apple's address search while an Address field is being typed in, EDIT-05). The recent addresses an empty Address field shows before typing come only from the user's own documents on the device; nothing is sent to Apple for them (EDIT-05).

#### PRIV-02 · Microphone use

**Priority:** Must

The microphone is used only while the listening screen is showing, and audio is never saved (VOICE-71). The permission prompt uses the text in VOICE-24.

**Acceptance**

- [ ] The recording indicator appears only while listening.

#### PRIV-03 · On-device processing

**Priority:** Must

Speech recognition and line making run on the device, and in the App Store app no audio and no words are sent anywhere (VOICE-70). The words of a description and its staged lines are kept only in a file on the device they were said on: never in the synced document, never in iCloud and never in device backups. They are removed once the lines are added and the Undo message has gone (VOICE-19), when the user discards them, when the draft is deleted or finalized, and after 7 days at most (VOICE-72). The words and line text never appear in logs or crash reports (VOICE-73).

**Acceptance**

- [ ] With lines staged on an iPhone, the same draft on an iPad shows no words and no staged lines.
- [ ] Once the Undo message has gone, no copy of the words remains on the device.

#### PRIV-04 · Privacy manifest

**Priority:** Must

The app includes an accurate privacy manifest listing required-reason APIs.

**Acceptance**

- [ ] App Store submission validation reports no privacy manifest issues.

#### PRIV-05 · App lock

**Priority:** Must

The app has no lock of its own in 2.0. iOS already lets any app require Face ID from its Home Screen icon. Settings says nothing about it: the footer under About that pointed to Require Face ID is removed (owner, December 16).

**Acceptance**

- [ ] Settings › About has no footer about Require Face ID.
- [ ] With Require Face ID set in iOS, the app opens only after Face ID.

---

## 22. Errors and recovery

#### ERR-01 · Saving fails

**Priority:** Must

If a save fails, the app keeps the user's text on screen, shows a short message with Try Again (Couldn't Save That Change, with Try Again and Cancel), and never shows a document as finalized unless finalizing fully succeeded.

Only a failed save offers Try Again (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). An action that can no longer be done, because the document is gone or is now in another state, shows no alert, since trying again would fail the same way: it ends quietly, and the screen shows the document as it now is, or Documents if it is gone. Where the user tapped Undo, a plain message with no button says That Undo is no longer available. Undo applies only while the document is still in the state the undone action left it in, so it is refused after another change: Mark Paid, then Mark Unpaid from the menu, then Undo on the first message.

When a save fails for lack of space, the alert keeps its title and adds the message There's no space left on this iPhone. (this iPad on an iPad; ERR-02). A finalize that fails after Use 30 days and finalize (SEND-10) leaves the draft with the date the user picked. A failure is logged by its type and code only, never with document or customer data.

**Acceptance**

- [ ] A simulated store failure during finalize leaves the document as a draft with no number consumed.
- [ ] Mark Paid, then Mark Unpaid by another path, then Undo on the first message: nothing changes, and "That Undo is no longer available." shows with no button.
- [ ] Undo for a document that is gone shows no Couldn't Save That Change alert.
- [ ] A save that fails for lack of space shows Couldn't Save That Change with "There's no space left on this iPhone."
- [ ] A finalize that fails after Use 30 days and finalize leaves the date the user picked.

#### ERR-02 · Storage full

**Priority:** Must

If the device is out of space, the app says so and keeps unsaved text on screen. A save that fails for lack of space names the cause in the alert: There's no space left on this iPhone. (ERR-01; owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). A Not saved yet mark on the editor page was also suggested and is not built: it is a visible change to the page and waits for the owner (Items waiting for the owner).

**Acceptance**

- [ ] Filling the device and finalizing shows the storage message.

#### ERR-03 · PDF unavailable

**Priority:** Must

If a finalized document's PDF has not yet downloaded from iCloud, its row shows Downloading and the PDF opens when it arrives. If it cannot be retrieved, the row says so and offers Try Again.

**Acceptance**

- [ ] On a newly set-up device, older PDFs show Downloading and then open.

#### ERR-04 · Logo import fails

**Priority:** Must

If a chosen image cannot be read, or is in a format the app does not support (such as SVG), the app says so, suggests saving the logo as a PNG or JPEG, and keeps the previous logo; with no logo yet, the message doesn't mention one.

**Acceptance**

- [ ] Choosing a corrupt file keeps the old logo.

#### ERR-05 · Share cannot be prepared

**Priority:** Must

If the PDF cannot be prepared for sharing, printing or saving (Share, Print or Save to Files; for example, the temporary file cannot be written because storage is full), the app shows a confirmation (the standard iOS presentation, ADAPT-05) titled Couldn't Prepare the PDF, with the message Nothing was changed. Check that your iPhone has free space, then try again., and Cancel and Try Again (screen 28b). The message names the device it is shown on: your iPad on an iPad. The document and its stored PDF are unchanged, and no share sheet, print panel or save screen opens. A save that iOS reports as failed shows the same question (SEND-15). Try Again repeats the action that failed. A finished document whose stored PDF is not on the device never reaches this question: its Share, Print and Save to Files are disabled and its screen says why (LIFE-02; owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj).

**Acceptance**

- [ ] A simulated write failure when sharing INV-0042 shows the alert; Try Again opens the share sheet once the write succeeds; the document is unchanged.
- [ ] On an iPad the message reads Check that your iPad has free space.
- [ ] The same failure on Print or Save to Files shows the same question; Try Again opens the print panel or the save screen.

#### ERR-06 · Documents cannot be opened

**Priority:** Must

If the store cannot be opened at launch (for example it is damaged, or an update could not migrate it), the app shows one screen in place of Documents: Couldn't Open Your Documents, the line Your documents are still on this iPhone. Nothing has been deleted., and one button, Try Again. A More menu (•••) in the navigation bar holds Share Diagnostics (SET-04): the screen does not offer it, so the user is not asked to do anything with it, but support can point to it, since Settings cannot be reached from this screen. (Owner, December 14.) The app never starts a new, empty set of documents in their place.

**Built now, in a small form** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). The full recovery screen waits for sync (M9); until then the screen has the title, Try Again and the ••• menu with Share Diagnostics. Try Again makes the store again and, when it opens, puts Documents in place with no restart. The diagnostics file is written with no store: it leaves the document counts out and says why the store did not open, as the error's type, domain and code only, never a document or customer value. Nothing on this screen deletes or resets anything. The line under the title (Your documents are still on this iPhone. Nothing has been deleted.) is not on the small screen yet (Steps still to do, Round 32).

**Acceptance**

- [ ] A simulated store failure at launch shows the screen; Try Again opens Documents once the store opens.
- [ ] Try Again opens Documents without restarting the app.
- [ ] With no store, the shared diagnostics file names the error's type, domain and code and holds no document counts.
- [ ] The screen shows Try Again and no other button; its ••• menu holds Share Diagnostics, which opens the share sheet with the diagnostics file.
- [ ] No new store file is created while the screen shows.

---

## 23. Engineering standards

#### ENG-01 · Language and concurrency

**Priority:** Must

Swift 6 language mode with strict concurrency checking and no warnings.

**Acceptance**

- [ ] A clean build reports zero warnings.

#### ENG-02 · Structure

**Priority:** Must

The code is organized in layers: a domain layer of plain types (money, tax, numbering, dates, states, and the Describe the job text tidier, number reader, line builder and verifier) with no UI or storage dependencies; a persistence layer (SwiftData models and store operations); services (PDF rendering, thumbnails, voice, export); and features (SwiftUI views with @Observable view models). Views contain no business rules.

**Acceptance**

- [ ] Domain types compile and test without importing SwiftUI or SwiftData.

#### ENG-03 · One document view

**Priority:** Should

The preview and the PDF are drawn from one layout description per template, so they cannot drift apart. The editor page is a separate native page; it takes its content order, labels, totals and document style from the same sources (Technical Design TD-08).

**Acceptance**

- [ ] A snapshot test compares the preview with the finalized PDF, and a test checks that the editor page and the PDF show the same lines, labels and totals for the same document.

#### ENG-04 · Navigation

**Priority:** Must

Navigation uses one value-based approach (navigation paths and split views) owned in one place per window.

**Acceptance**

- [ ] No view dismisses itself to undo an unwanted navigation.

#### ENG-05 · Tests

**Priority:** Must

Swift Testing unit tests cover money and rounding, tax, numbering (including the duplicate case), dates and overdue rules, state transitions, the Describe the job number reader, line builder and verifier, including hostile reader output. UI tests cover the acceptance scenarios in section 24. PDF templates have snapshot tests including multi-page cases.

**Acceptance**

- [ ] The test suite runs in continuous integration on every change.

#### ENG-06 · Comments

**Priority:** Must

Comments explain why, not what. Tutorial-style comments explaining Swift syntax are not used.

**Acceptance**

- [ ] Code review rejects comments that restate the code.

#### ENG-07 · Model changes between tester builds

**Priority:** Must

From the first tester (TestFlight) build, every change to the model is a new schema version with a migration stage, or that build's release notes state that test data is reset (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). Before that build there is one schema version and it is changed in place, because no store exists outside development. This moves the line that DATA-03 draws for released builds to the first tester build. A test opens a store file written by the schema as it stood before the latest change.

**Acceptance**

- [ ] A store written before the December 18 model changes opens after them, with its documents and their dates.
- [ ] From the first tester build, no model change ships without a migration stage or release notes that state the reset.

---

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

## 25. Data model

The model below summarizes the SwiftData schema. The schema in Technical Design section 5.3 is the current one and wins where the two differ. Every attribute is optional or has a default, as CloudKit requires.

#### Document

| Attribute | Type | Notes |
| --- | --- | --- |
| id | UUID | Stable identity |
| type | enum: estimate, invoice |  |
| state | enum (see 9.1) | Overdue and Expired are calculated, not stored |
| number | Int, optional | Assigned at finalize |
| prefix | String, optional | Captured at finalize |
| version | Int, default 1 | v2 and later; version 1 shows no label |
| previousVersion | Document, optional | The replaced original |
| sourceEstimate | Document, optional | For invoices created from an estimate |
| customerName, jobName, address, customerPhone, customerEmail | String | All optional |
| notes | String | Printed when not blank |
| issueDay, dueDay, validUntilDay | Calendar day, optional | One year-month-day number each; never moves with the time zone (DATE-05). Date values until 1.84 |
| endDatePickedByUser | Bool, default false | True once the user picks a due or valid-until date or the special choice; Reset sets it back to false. When false, finalize works the date out again from the issue date (DATE-02, DATE-04) |
| createdAt, modifiedAt, finalizedAt, voidedAt, deletedAt | Date, optional | Moments |
| paidDay, acceptedDay, declinedDay | Calendar day, optional | The day each status was set; the paid day can be changed with Paid On… (LIFE-11, DATE-05). paidAt, acceptedAt and declinedAt until 1.84 |
| currencyCode | String | Set when the document is created and never changed (MONEY-03) |
| paperSize, templateID | String | Captured at finalize |
| taxRate, taxLabel | Decimal and String, optional | Captured per document |
| companySnapshot | Encoded data, optional | Profile values at finalize |
| pdfData, thumbnailData | Data, external storage | Finalized only; drafts cache thumbnails locally |
| subtotalAmount, taxAmount, totalAmount | Decimal, default 0 | Written at finalize and kept current on drafts, so lists, Owed to you and export never load lines |
| lastActivityAt | Date | List order (LIST-09) |
| searchText, primarySearchText | String | Folded text for search (LIST-08) |
| issuedTerm | enum: estimate, quote, optional | The word the document was finalized with (TERM-05) |
| taxFromOriginal | Bool, default false | A new version keeps its original's tax (LIFE-04), and an invoice draft holds the tax it took from its estimate (NEW-05) |
| sourceTaxSettled | Bool, default false | The line about the estimate's tax was answered on this invoice draft (NEW-05) |
| reissuedAs | UUID, optional | The copy made by Reissue with a new number (NUM-05) |
| lines | to-many LineItem, cascade delete | Ordered by position |

#### LineItem

| Attribute | Type | Notes |
| --- | --- | --- |
| id | UUID | Stable while editing; new on copy |
| position | Int | Zero-based order |
| itemDescription | String |  |
| category | enum: labor, materials, other | Shown as Labor or Time by the setting (TERM-10, TERM-13) |
| unit | enum: hours, days, each, feet, squareFeet, flat | Allowed values depend on category (LINE-11) |
| quantity | Decimal, optional | Ignored when unit is flat |
| price | Decimal, optional |  |
| isTaxable | Bool, default false |  |
| addedByVoice | Bool, default false | Cleared when checked |
| needsNumberCheck | Bool, default false | Check this number, until confirmed (VOICE-62) |
| document | Document, optional | Inverse of lines |

#### CompanyProfile (single record, fixed id)

| Attribute | Type | Notes |
| --- | --- | --- |
| name, address, phone, email, website, paymentInstructions | String | All optional |
| idLabel1, idNumber1, idLabel2, idNumber2 | String | Labels default to Lic. and Tax ID; a row prints only when its number is filled (PROF-02) |
| logoData, logoShape | Data (external), enum: square, wide | From the cropper |
| templateID, paperSize, currencyCode | String | Defaults for new documents |
| invoiceTermsDays, estimateValidDays | Int, optional | Nil means Due on receipt or no expiry |
| taxEnabled, taxRate, taxLabel, taxableCategories | Bool, Decimal, String, set of categories |  |
| estimatePrefix, invoicePrefix, nextEstimateNumber, nextInvoiceNumber | String, Int |  |
| nextEstimateNumberEditedAt, nextInvoiceNumberEditedAt | Date, optional | When each Next Number last changed, by the user or by a finalize; in a merge the later change wins (NUM-06) |
| retiredNumbers | Set of type, prefix and number; empty by default | Numbers whose last document was removed for good by Delete Now or the 30-day removal; merged by union (NUM-06). The highest-number fields were removed in 1.83 |
| documentTerm, estimatePrefixIsDefault | enum: estimate, quote; Bool | Estimate or Quote and whether the prefix follows it (TERM-02, TERM-04) |
| laborWord | enum: labor, time | Labor or Time (TERM-10) |
| remindMissingCustomer | Bool, default true | Remind If No Customer (SET-03) |
| editedAt | Date | Used to merge duplicates |

---

## 26. Changes from Blue Collar Billing v1

| Area | v1 | Out Loud Invoicing 2.0 |
| --- | --- | --- |
| Home | Hero banner, two action cards, Documents card, recent ten | The document list is home, with Owed to you and a New button |
| Starting an invoice | New Invoice dialog: blank or from an estimate | Kept, inside one New sheet with three choices |
| Editor | Bordered cards with inline fields and an Edit mode | Page that looks like the PDF; lines edited in a sheet |
| Pricing | Flat Rate or Unit Price mode plus Labor or Materials | Labor (or Time by the user's choice, TERM-10), Materials or Other, with charge-by choices for each: Labor Hours, Days, Flat; Materials Each, Ft, Sq Ft, Flat; Other Each, Flat |
| Job fields | One combined Job Name or Site Address field | Collapsed Job Details with job name, address, phone and email |
| Missing details | Heads up! sheet with do-not-show-again | Removed; only one line is required |
| Numbers | EST- plus 12 random hex characters | EST-0001 and INV-0001, assigned at finalize |
| After finalizing | Frozen; delete allowed | Frozen; Replace with New Version, Void, Recently Deleted |
| Payment status | None | Unpaid, Overdue, Paid; Owed to you |
| Estimate status | None | Open, Accepted, Declined, Expired |
| Tax and due dates | None | Optional tax; due dates with default terms |
| Voice | Beta switch; keyboard dictation; string prices; one error message | Always on; built-in listening on every device; the app's own trained reader; every number checked against the words; review step |
| Sync | Off by default; toggle needs restart | On by default; one-time choice at first launch; changeable in Settings without restart |
| Look | Custom pale blue, forced light mode, gradients | Native iOS 26, Coastal Deep palette, dark mode |
| Devices and languages | iPhone, English, USD | iPhone, iPad, iPhone Duo; built for Spanish |
| Legacy code | Quote handling, archive import, PDF text matching | None |

---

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
