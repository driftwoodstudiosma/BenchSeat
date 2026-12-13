# Out Loud Invoicing: gaps and inconsistencies before TestFlight and the App Store

December 13, 2026. A review of the project folder, with a suggested action for every item.

## Summary

- **87 items**: 13 decisions that should be made before code starts, 20 behaviors that are still undefined, 22 inconsistencies between documents, 9 golden screen mismatches, 11 TestFlight gaps and 12 App Store gaps.
- **The documents are in good shape for product behavior.** Almost everything a user does is specified with acceptance checks. The gaps are mostly at the edges: sync conflicts, the test and release process, and everything App Store Connect needs.
- **Nothing is written yet for the App Store.** No listing text, privacy policy, support address, screenshots plan, pricing or territories. Section F lists it all.
- **The five that matter most** (details in section A):
  1. The CloudKit production schema must be deployed before the first TestFlight build, and can only grow after that. The delivery plan puts that step last (M12), after the voice test rounds.
  2. Fields the design relies on are missing from the schema, including the stored total of a finished document.
  3. Nothing says what happens when a draft is finalized on one device while it is edited or finalized on another.
  4. The Technical Design describes the editor page two different ways (the PDF layout scaled down, and a separate native page), and the golden screens only match the second.
  5. The voice launch gate needs 200 real descriptions and recordings from real users, but outside testers only get voice after that gate is passed.

Each item has a number, so you can answer in your usual way ("A1 ok, A2 B, A3 ok with a change").

### What was reviewed

| Read in full | Checked in part | Not opened |
| --- | --- | --- |
| Requirements v2 (1.26), Technical Design v2, CLAUDE.md, HANDOFF.md, Requirements still undefined, Describe the job merge record, Golden Screens README, the saved website page copy in the project | Styling Guidelines (sections 2.5 to 2.8, 5.1, 6, 9 to 13, plus searches). 76 of the 110 iPhone light screens, viewed as pictures | iPhone dark, iPad and iPhone Duo pictures (the README's known rough spots are taken as given), the design canvas, the Claude Docs, the .docx copies |

### Priority key

| Tag | Meaning |
| --- | --- |
| **Now** | Decide before milestone M1, because it shapes the schema or architecture |
| **TF** | Needed before the first TestFlight build goes out |
| **Store** | Needed before App Store submission |
| **Tidy** | A wording or bookkeeping fix; no decision needed |

---

## A. Decisions to make before code starts

| # | Tag | Issue | Where | Suggested action |
| --- | --- | --- | --- | --- |
| A1 | Now | **Schema freeze comes too late in the plan.** TestFlight builds use the production CloudKit environment, and the production schema can only grow once deployed. DATA-03 says deploy "only after the model is final", TD 15.4 says "before the first TestFlight build", but the delivery plan deploys at M12, after voice rounds V0 to V3 have already run in TestFlight. | DATA-03; TD 15.4, 16; VOICE-91 | Treat SchemaV1 as final before the first core test build. Add a schema review gate to M2, move "CloudKit production deploy" to just before wave 1, and put every voice field (addedByVoice, needsNumberCheck) in V1 from the start. |
| A2 | Now | **The milestone order contradicts the two-wave test plan.** Voice (M7a to M7c, including outside testers) comes before Settings (M8), sync (M9), adaptive layout (M10) and quality (M11), but VOICE-87 says core builds without voice go to testers first. | TD 16; VOICE-87, VOICE-91 | Reorder section 16: core (M0 to M6, M8, M9, M10, M11) → core TestFlight → voice V0 to V3 → release candidate → App Store. Voice domain code (tidy step, number reader) can still be built early since it has no UI. |
| A3 | Now | **Fields missing from SchemaV1.** (a) remindMissingCustomer is described as a synced setting but is not in CompanyProfile. (b) No stored subtotal, tax and total on a finished document: list rows, Owed to you and the CSV would recompute from lines for up to 5,000 documents. (c) "CompanySettings" is referenced but never defined. (d) "The document's captured locale at finalize" (TD 11) has no field. | TD 5.3, 5.4, 9.3, 9.6, 9.9, 11; PERF-02, LIST-12 | Add remindMissingCustomer to CompanyProfile. Add subtotalAmount, taxAmount and totalAmount to Document, written at finalize and kept current on drafts. Replace "CompanySettings" with CompanyProfile. Drop the locale claim or add localeIdentifier. |
| A4 | Now | **No rule for a draft that is finalized on one device and edited, or also finalized, on another.** SYNC-03 says conflicts are limited to drafts, statuses and settings, but last-save-wins could return a finalized document to a draft, change lines under its stored PDF, or give one document two numbers. | SYNC-03, LIFE-02, NUM-05; TD 6.4 | Add SYNC-06: finalized always wins, like void. Once finalizedAt is set on either side, the record stays finalized with the earliest finalize; later draft edits are dropped; the stored totals from A3 are what the list shows. Add a sync test for both cases. |
| A5 | Now | **What happens to documents when the user signs out of iCloud is contradictory.** SYNC-01 and scenario H say the app "keeps working locally". TD-07 says one store file means nothing is hidden. TD 6.2 says the system resets the mirrored store when the account changes. As far as I know, with CloudKit mirroring the local copy is removed on sign-out and returns on sign-in, and documents made while signed out would upload to whichever account signs in next, which SYNC-04 forbids. | SYNC-01, SYNC-04, scenario H; TD-07, TD 6.2 | Add sign-out, sign-in to the same account, and sign-in to a different account to the M1 sync spike. Then write the rule and the notice text, and draw Settings › iCloud in the "not signed in" state. If the system does remove local data, say so plainly on that screen. |
| A6 | Now | **First launch with no iCloud account.** Requirements say the question is skipped and the app works locally. The Technical Design says the mode stays iCloud, so sync starts by itself if the user signs in later, without ever being asked. The step count (Step 3 of 3) is undefined when the step is skipped. | SYNC-05, PROF-06; TD 6.1 | Show two steps (Step 1 of 2, Step 2 of 2) when there is no account. Ask the iCloud question once, the first time an account becomes available. Add both to SYNC-05. |
| A7 | Now | **The editor page is specified two ways.** TD-08 and TD 9.5 say the editor draws the same PageModel as the PDF, scaled to fit. EDIT-01 and TD 9.6 say it is native text that does not scale, "not the PDF". ENG-03 requires one shared layout and a snapshot test comparing them. The golden screens show a page with large type, Description and Amount only, a one-line company header and middle dots, which does not match the Classic PDF. | TD-08, TD 7.1, 9.5, 9.6; EDIT-01, ENG-03; screens 12 to 14f | Go with the golden screens: the editor is its own SwiftUI page that shares DocumentStyle and the totals logic with the PDF, and only Preview and the PDF use PageModel. Rewrite TD-08 and 9.5, and change ENG-03 and the EDIT-01 check to "same content, order and totals" rather than the same layout. |
| A8 | Now | **PDF font licence is still open, and one section names the wrong font.** The decision log says confirm that Helvetica Neue may be embedded in shared PDFs, or bundle TeX Gyre Heros or Arimo. TD 7.2 still says SF Pro is embedded. A late switch changes every measurement, snapshot and golden screen. | Requirements 28; TD 7.1, 7.2; Styling 10.1 | Decide now. Safest: bundle an open-licensed face from day one and name it in TemplateSpec. Fix TD 7.2. If a font is bundled, About needs an Acknowledgements row for its licence (see F8), and PLAT-03 should say a bundled font is allowed. |
| A9 | Now | **The real test set has a chicken-and-egg problem.** VOICE-83 needs at least 200 real descriptions from real users, plus recordings in a quiet room, a vehicle and a job site. Audio is never kept (VOICE-71), Send this description sends words only, round V0 collects about 50 from internal testers, and outside testers get voice only after V1 passes the bars on that set. Nothing says who records the audio or how. | VOICE-83, VOICE-88, VOICE-91; TD 14.3 | Write a short collection plan: recruit 10 to 20 working tradespeople and other small-business owners to record voice memos of real jobs outside the app, with a consent form; say who writes the correct lines, where the files live and when they are deleted. Or allow a small outside "collection" group into round V0. |
| A10 | TF | **Send this description has no destination or fallback.** The address is not named, the mail composer is unavailable when Mail is not set up, and the 90-day deletion and name-replacement rules are only in the Technical Design. | VOICE-88; TD 7.5, 14.3 | Name the mailbox. Fall back to the share sheet when Mail is not set up. Move the retention rule into VOICE-88 and the privacy policy. |
| A11 | TF | **The App Store build is never the build testers used.** Tester tools are compiled out, so the store binary is a third variant that no round covers. | VOICE-91; TD 15.6 | Add a release-candidate round: the App Store configuration goes to all testers through TestFlight for at least a week, and that exact build is submitted. |
| A12 | Now | **App identity is not settled.** Bundle ID and iCloud container are still `com.<company>.outloud` (a container can never be deleted or renamed). The seller name, trademark clearance for the name and App Store name availability are not recorded. A first release numbered 2.0 under a new bundle ID should be a stated choice. | PLAT-04; TD 3.2, 15.2 | Fix the bundle ID and container, reserve the name in App Store Connect now, record the trademark check, and confirm 2.0 as the first public version. |
| A13 | TF | **The device matrix needs devices.** VOICE-86 requires one device of each kind (iPhone 11 or SE 2nd generation, iPhone 13 or 14, iPhone 15 Pro or later, two iPads, iPhone Duo), each on iOS 26 and iOS 27. A device cannot go back to iOS 26. | VOICE-86; TD 14.3 | List what you own, buy or borrow the rest, and hold one device per kind on iOS 26. If that is not practical, limit iOS 26 testing to the two older kinds and record it. |

---

## B. Requirements still undefined

| # | Tag | What is undefined | Where | Suggested action |
| --- | --- | --- | --- | --- |
| B1 | TF | **Support and diagnostics.** Section 14 says no support contact in 2.0. The Technical Design adds Share Diagnostics in About, "help text", and a recovery screen when the store cannot open. None is in the Requirements or on screen 35. The App Store needs a support address in any case. | Section 14; TD 6.1, 6.4, 13.3; screen 35 | Add two rows to About: Help and support (opens the website) and Share diagnostics. Add ERR-06 for a store that cannot open, with a golden screen. Redraw 35. |
| B2 | TF | **The Privacy screen has no content.** Screen 35 has a Privacy row; only one sentence of it is specified (PRIV-05). | PRIV-01, PRIV-05; screen 35 | Write the summary: what stays on the device, what iCloud holds, the microphone, address suggestions from Apple, Require Face ID, and a link to the privacy policy. |
| B3 | TF | **Address suggestions send typed text to Apple.** PRIV-01's check allows traffic only to "iCloud, system speech and model assets", and VOICE-70 expects no traffic during a round. | EDIT-05, PRIV-01, VOICE-70 | Add Apple's address search to the PRIV-01 list and the privacy summary. Reword the VOICE-70 check to "no traffic caused by Describe the job". |
| B4 | TF | **Tax-on states are barely drawn.** No golden screen shows the Taxable switch in either line sheet or a taxed PDF in each template. Screen 38 lacks the TAX-06 statement that the user decides the rate and that rules vary by place. | TAX-02, TAX-03, TAX-06, LINE-02; screens 15 to 17, 38 | Add the TAX-06 sentence to screen 38's footer. Draw one line sheet with Taxable (17b) and one taxed PDF. |
| B5 | Tidy | **List row labels differ from the text.** Screens show INV-0042, "Estimate draft", "Draft · Today" and "No customer yet". LIST-02, LIST-04 and Styling 4.2 say INVOICE · INV-0042, the type and Draft, and "Draft · Edited today". The Drafts footer "Drafts get a number when you finalize them." is not in the Requirements. | LIST-02, LIST-04; Styling 4.2, 7; screens 05, 07 | Take the screens as right (they are newer) and update the three documents. |
| B6 | Tidy | **Where Preview lives in the editor.** EDIT-02 says the top bar has a Preview button. The screens and VOICE-01 put Preview at the bottom beside Describe the job. On iPad, VOICE-01 puts Describe the job in the top bar while the Technical Design pins both at the bottom. | EDIT-02, VOICE-01; TD 9.2; screens 12 to 14 | Fix EDIT-02 to say bottom. Pick one place for iPad; the bottom, as on iPhone, is the simpler rule. |
| B7 | Tidy | **The label above the big amount on a finished document.** Screens use Amount due (unpaid, overdue), Invoice total (paid, replaced) and Estimate total. The Requirements define only the PDF labels. The status detail on these screens (Paid · Dec 1, 2026 · Was due Dec 5) is also not in LIST-04. | PDF-03, LIST-04; screens 28 to 34b | Add a short table to section 9: the label and status detail for each state, including void. |
| B8 | Now | **Two windows on iPad.** The Technical Design turns on multiple scenes; no requirement covers the same draft open twice or two voice sheets. | TD 3.3; ENG-04 | Turn it off for 2.0. Split View with other apps still works. |
| B9 | Tidy | **Swipe actions on document rows.** The Styling Guidelines promise "row menus and swipe actions" for fast users; LIST-10 defines only tap and long press. | LIST-10; Styling 2.3, 2.6; TD 9.3 | Either add them (swipe to Share, swipe to Mark paid) or remove the mention. Not adding them matches "bare bones". |
| B10 | TF | **Typing in another language.** VOICE-22 opens typing on a Spanish device, but the reader and the app are English only. | VOICE-22, L10N | State that typed text is read as English in 2.0 and the app shows in English on every device. |
| B11 | TF | **iCloud problems the user can fix.** SYNC-02 wants "a problem with a short explanation"; TD 6.3 says details cannot be known. PDFs count against the user's iCloud storage, and nothing covers a full account. Screen 40 shows "Up to date · Last synced 2 minutes ago", which the design says it cannot claim. | SYNC-02, ERR; TD 6.3; screen 40 | Add to the M1 spike: whether sync events and errors can be observed. Then define two or three messages (iCloud storage full, not signed in, no connection) and redraw 40 to match what can be known. |
| B12 | Tidy | **Statuses at midnight.** Nothing says an open list updates Overdue, Expired and draft dates when the day changes or the time zone moves. | DATE-01, DATE-03; TD 4.6 | Refresh on the system's day-change notice and when the app returns to the front. |
| B13 | Now | **When a spoken price counts as doubtful.** VOICE-31 says "sixty two fifty" is always marked Check this number. Screens 20, 20b, 20d and 21 show $62.50 from that sentence unmarked, and 20g shows it marked. By the rule, the sample job would always carry a warning, including in App Store screenshots. | VOICE-31, VOICE-49; screens 20 to 21 | Mark by what the speech engine returns: digits with normal confidence ($62.50) are not doubtful; words that the app itself converts are. Update the VOICE-31 table. |
| B14 | Tidy | **Sample estimate actions.** Screen 04 has a banner and a Start your first estimate button; SAMPLE-01 mentions neither. | SAMPLE-01; screen 04 | Add both. Say what the button reads when the user already has documents. |
| B15 | Store | **Price and countries.** Monetization is deferred, but the listing needs a price and a list of countries. Single-rate tax and English-only voice fit some places better than others. | 2.4, 27.1, TAX-02 | Record: free, no purchases in 2.0. Launch in the United States first, or the five voice countries (VOICE-22); decide which. |
| B16 | TF | **States with no golden screen.** Voice: Pick up where you left off, the words card when no charges were found, Lines updated, the spoken-total note, the plus-tax note, language not supported, microphone not allowed, draft changed elsewhere, Having trouble, the quick-change menu. Elsewhere: delete confirmations, declined-estimate question, expired and declined estimates, the Downloading row, save and storage errors, logo errors, the sync-mode switch, custom days entry, export failure, the due-date calendar (handoff open item 5). | VOICE-15, VOICE-40, VOICE-44, VOICE-57, VOICE-63, VOICE-64, VOICE-68, VOICE-78; ERR-01 to ERR-04; LIFE-07; DATE-02 | Draw the ones with new layout (Pick up, the words card, microphone not allowed, Downloading). For the rest, add one line to the Golden Screens README: "follows the nearest screen and the native control". |
| B17 | Tidy | **DATA-01 forbids files the design needs.** "No permanent files outside the SwiftData store" conflicts with the device-only words file, the draft thumbnail cache and UserDefaults. | DATA-01; TD 7.3, 7.5 | Reword: no user documents outside the store; list the three exceptions. |
| B18 | TF | **Typing sheet buttons.** VOICE-03 calls the button Done; screen 22 shows Check the lines and Talk instead. | VOICE-03, VOICE-04; screen 22 | Use the screen's words and update the text. |
| B19 | TF | **How dialogs are presented.** The golden screens draw every confirmation as a bottom action sheet (ERR-05 calls one an alert). The "system wins" rule is written only for iPad and iPhone Duo. | ERR-05, ADAPT-05; screens 25, 28b, 33, 35i, 39c | Extend the rule to iPhone: build with the standard confirmation dialog and accept however the current iOS shows it. Never build a custom sheet to match the picture. |
| B20 | Tidy | **Known open items still open.** Subtotal shows on untaxed PDFs on screens 04 and 24 to 34b (handoff item 2). Styling Guidelines still have three TO DOs: density at the largest text sizes, contrast verification, and the designer brief. | EDIT-11; Styling 4.5, 5.1, 12 | Redraw the PDFs with the sample fixture work (D3). Close the TO DOs in M11, except the designer brief, which blocks the icon (F2). |

---

## C. Inconsistencies between documents

| # | Tag | Inconsistency | Suggested action |
| --- | --- | --- | --- |
| C1 | Tidy | PLAT-04 and TD 3.2 say the name "is never shortened to Out Loud Invoicing" and that nothing "says Out Loud Invoicing alone". A find-and-replace overwrote the short name. | Restore: never shortened to "Out Loud". |
| C2 | Tidy | SEND-11 is used twice: The page on screen, and Leaving a finished document. | Keep SEND-11 for Leaving a finished document (it is the older one, and published IDs never change) and renumber The page on screen as SEND-12. TD 9.6 and the handoff cite SEND-11 for both, so update those too. |
| C3 | Tidy | SET-02 ends with a leftover half of its old table and old footers, including "You can turn it on in the Settings app", which the new text forbids. | Delete the leftover block. |
| C4 | Tidy | Requirements section 25 (data model) is out of date: it still has `transcript` on Document, which VOICE-72 forbids, and lacks about ten fields now in TD 5.3. | Replace the tables with a pointer to TD 5.3, or regenerate them. |
| C5 | TF | The microphone permission text differs: TD 3.3 against VOICE-24 and TD 7.5. | Use VOICE-24's text in TD 3.3. |
| C6 | Tidy | Duplicate-number detection: TD 4.8 ignores the prefix (as TERM-04 requires); TD 6.4 groups by prefix. | Fix TD 6.4. |
| C7 | Tidy | Contrast target: A11Y-03 and TD 12 say 4.5:1; Styling 2.5 and CLAUDE.md say 7:1 for body text and amounts. By my calculation the palette meets both tiers (primary text about 15:1; secondary, blue and status words 5.8 to 8.7 across light and dark). | Write the two-tier rule into A11Y-03 and the contrast unit test. |
| C8 | Tidy | Primary button height: 44 pt in TD 10.2; 52 pt in the Styling Guidelines and CLAUDE.md. | Use 52 pt in TD 10.2. |
| C9 | Tidy | LIST-03's check still mentions "the blue rule", retired in 1.21. | Reword to the total band only. |
| C10 | Tidy | Scenario A says "skip setup" and "Search cedar". The first step cannot be skipped (TERM-01), and the sample is now Rosa Kettering. Styling 2.5 also says "with setup skipped". Scenario F says "$280 of time". | Rewrite: choose Estimate, skip the business step, search "ros"; "$280 of labor". |
| C11 | Tidy | VOICE-77's check refers to "sections 4 to 8" (the old standalone numbering). VOICE-91 and the decision log say "VOICE-84 to VOICE-16". | Use "12.3 to 12.7" and "VOICE-84, VOICE-85 and VOICE-16". |
| C12 | Tidy | The Technical Design has leftovers from the merge: a "typed schema in Technical Design 7.5 (GenItems)" that no longer exists, "section 4.9, 8, 15", messages "in VOICE-13" (retired), a range rule citing itself, VoidStamper in the traceability table, a Badge component, and the .docx named as the related document. | One clean-up pass. Define the Apple model's output schema properly, since it is needed for round V2. |
| C13 | Tidy | "Voice parser" survives in ENG-02, ENG-05 and L10N-04. | Replace with the reader, the number reader and the verifier. |
| C14 | Tidy | Export: TD 7.8 stamps void PDFs only; EXP-01 and PDF-11 also require PAID. | Add PAID to TD 7.8. |
| C15 | Store | The release checklist (TD 15.5) lists PERF-01 to PERF-07 and "the agreed threshold". PERF-08 to PERF-10 and the VOICE-84 bars are missing, and UI tests list scenarios "A to G and I to J" without saying E is manual. | Rewrite the checklist with section F of this review. |
| C16 | Tidy | TD 7.5 says the privacy manifest "lists microphone use". Manifests list required-reason APIs and collected data; the microphone is an Info.plist text. TD 15.3 lists UserDefaults and file timestamps only. | Fix the sentence. Add disk-space checks to the manifest list if ERR-02 reads free space. |
| C17 | Tidy | PLAT-03's framework list omits MapKit, ContactsUI, Natural Language, AVFoundation and CloudKit, all used by the design. | Complete the list. |
| C18 | Tidy | Section 14's Settings table omits the Voice row and the Privacy row shown on screen 35. | Add them. |
| C19 | Tidy | Section 27.2 still lists "PDF template specifications" as open; Styling 10.1 closed it. | Remove the row. |
| C20 | Tidy | Screen numbering is described three ways: "01 to 46" (CLAUDE.md, Styling), "00 to 42" plus 43 to 45 dark and 46 iPad (README). The handoff's opening says the 8 inconsistencies "still wait" while its section 7 says they are fixed, and its history stops at 1.19 of 1.26. | Align CLAUDE.md with the README. Refresh the handoff's opening. |
| C21 | Store | The saved website page says "Out Loud turns it into line items", "Out Loud is for small business owners" and "two words". The short form has been banned since December 13, and the name is three words. | Fix the copy before the page goes live. |
| C22 | TF | Xcode Cloud "Nightly" is to run the voice evaluation "on a physical device if available". Xcode Cloud has no physical devices. | Make the audio-chain test a manual step before each voice build (VOICE-86 already requires a record). |

---

## D. Golden screen mismatches

| # | Tag | Mismatch | Suggested action |
| --- | --- | --- | --- |
| D1 | TF | Screens 25b and 25c still show Mark accepted and Mark declined as buttons. They moved to the More menu in 1.11, and screen 27 shows Start invoice with Share. | Redraw 25b and 25c from board 27. |
| D2 | Tidy | Screen 12b shows Add line item as a plain text link, not the full-width tinted button (EDIT-09). | Redraw from board 12. |
| D3 | TF | **The sample job drifts between screens.** Line names differ (Remove and rebuild lower stair treads / Rebuild lower stair treads; Exterior screws and hardware / Screws and hardware), though search screen 08b depends on the longer name. Quantity prints as "4" on some PDFs and "4 ea" on others. "Today" is Dec 8 on most screens, Dec 9 on 27b and Dec 12 on 14e and 31c. The same fixture is meant to feed UI tests and App Store screenshots. | Write the sample as one fixture file (documents, lines, dates and a fixed "today") and treat it as the source for boards, tests and screenshots. |
| D4 | Tidy | Untaxed PDFs show Subtotal above the total on 04 and 24 to 34b (known, handoff item 2). 35c is already right. | Redraw with D3. |
| D5 | Tidy | Screen 24: adding "(provisional)" after the number pushes the date onto two lines (Dec 8, / 2026). | Give the provisional mark its own place (under the number) so the header never reflows between preview and final. SEND-01 says the two differ only in the number area. |
| D6 | Now | The editor page does not match the PDF header or columns. | See A7. |
| D7 | Tidy | Screen 38 has no TAX-06 wording. | See B4. |
| D8 | TF | iPad and iPhone Duo pictures are a first pass composed from iPhone boards (README): centered sheets show Back where Done belongs, and pane sizes are estimates. | Do not build from them. Build iPhone first, let the system lay out wide screens, and redraw from a real build in M10, as planned. |
| D9 | Tidy | iPhone dark screens were made by swapping colors. | Check each against a real dark build in M11; the Styling Guidelines win. |

---

## E. Needed for TestFlight

| # | Item | Suggested action |
| --- | --- | --- |
| E1 | **Apple Developer account and app record.** Program membership under the seller name, the app record, bundle ID, iCloud container and capabilities (iCloud with CloudKit, push for sync). | Do with A12. Add to milestone M0. |
| E2 | **Test information.** External testers need a beta description, what to test, a feedback email and App Review contact details; the first external build is reviewed. | Write these once per wave. Review notes: no account needed, everything on device, the microphone is used only in Describe the job. |
| E3 | **Privacy policy.** Needed for the listing and referred to by TestFlight's own privacy text. It must cover Send this description. | Write one page and host it on the Driftwood Studios site (see F3). |
| E4 | **Testers and a script.** "Internal testers" and "5 to 15 outside testers" are not named, and there is no plain-words test script. | List the people. Turn scenarios A to J into a one-page checklist for testers. Say how they report (TestFlight feedback with a screenshot). |
| E5 | **Tester data carries into the released app.** Same bundle ID and container, and round V3 uses real jobs. | Say so in the tester notes, and treat every schema change after wave 1 as a production change (A1). |
| E6 | **Builds expire after 90 days.** | Plan a build at least every two months during testing. |
| E7 | **Core test build contents.** Voice must be absent, not hidden: no button, no Settings group, no microphone text, and no speech download when an editor opens (VOICE-25). | Add the speech download to the list of things the `VOICE` flag removes, and one UI test that fails if a core build contains any of them. |
| E8 | **Crash and problem reports with no analytics.** TestFlight supplies crash logs and feedback. After launch only opted-in Apple reports remain. | Keep Share diagnostics (B1). Optional: Apple's MetricKit, which stays on the device until the user shares it. |
| E9 | **Export compliance.** Each upload asks about encryption. | Set ITSAppUsesNonExemptEncryption to NO in Info.plist (the app uses only the system's encryption). |
| E10 | **An icon.** Even a test build needs one, and VIS-03 is "design pending". | Use a plain placeholder for wave 1 and start the designer brief now (F2). |
| E11 | **Release notes and known issues per build.** VOICE-90 requires reader version and scores in each round's notes. | Keep one notes file in the repository, one entry per build. |

---

## F. Needed for the App Store

| # | Item | Suggested action |
| --- | --- | --- |
| F1 | **Listing text.** Name, subtitle, description, keywords, promotional text, category, copyright. None exists. | Draft with the website copy. Category Business, second category Productivity. Never use "Out Loud" alone. |
| F2 | **Icon and brand.** VIS-03 is a release blocker and Styling 12 is a TO DO. | Write the designer brief now: icon in the appearances the current Icon Composer asks for, wordmark, App Store imagery. |
| F3 | **Privacy policy, support and marketing addresses.** All three are listing fields; the first two are required. | Publish three pages on the Driftwood Studios site. The saved page is the marketing page (after C21). |
| F4 | **Screenshots.** Required sizes for iPhone and iPad, from the sample job only (Styling 9.1). | Generate from the fixture (D3) in a UI test, light mode. Suggested set: Documents, Describe the job, Check the lines, editor, a finished invoice, the PDF. |
| F5 | **App Privacy answers and privacy manifest.** PRIV-01 says Data Not Collected. | Confirm against Apple's definitions once B3 and A10 are settled (address search goes to Apple, not to you; Send this description is not in the store build). |
| F6 | **Age rating.** | Answer the questionnaire; expect the lowest rating. |
| F7 | **Accessibility Nutrition Labels.** Apple says these will become required for new apps and updates over time. The app already aims at VoiceOver, Voice Control, Larger Text, Dark Interface, Differentiate Without Color Alone, Sufficient Contrast and Reduced Motion. | Evaluate each against Apple's criteria in M11 and declare the ones that pass. Source: developer.apple.com/help/app-store-connect/manage-app-accessibility/overview-of-accessibility-nutrition-labels |
| F8 | **Legal odds and ends.** Licence agreement (Apple's standard one is the default), font licence notice if a font is bundled (A8), and a line that the app gives no tax or legal advice. | Add an Acknowledgements row to About if A8 bundles a font. Put the no-advice line in the privacy and support pages. |
| F9 | **Price and countries.** | See B15. |
| F10 | **App Review notes.** | Reuse E2: no sign-in, on-device processing, how to reach Describe the job, what Apple Intelligence does. |
| F11 | **SDK deadline.** Apple requires the iOS 27 SDK for uploads from April 2027. PLAT-02 already builds with it, so nothing changes. | None; noted so the date is on record. Source: developer.apple.com/news/?id=k1mtkt1k |
| F12 | **After launch.** No requirement covers who answers support mail, how a bad release is pulled, or the duty to re-measure the Apple model on each new iOS (VOICE-65) and ship an update to allow it. | Add a short "Operations" section to the Technical Design: support inbox, phased release, a point-release path, and the per-iOS re-test as a recurring task. |

---

## Suggested order of work

1. **Answer section A** in one sitting. A1 to A8 and A12 shape the schema and architecture, so they come before M1.
2. **One editing pass over the documents** for sections B (the Tidy items) and C. No decisions needed beyond the suggested defaults; about 35 small edits across the Requirements, Technical Design, Styling Guidelines, CLAUDE.md and the handoff.
3. **Sample fixture, then screens** (D3 first, then D1, D2, D4, D5 and the new screens in B4 and B16).
4. **Start the long-lead items now, alongside M0 to M6:** designer brief (F2), developer account and name (A12, E1), privacy and support pages (F3), tester list and real-description collection (A9, E4), devices (A13).
5. **Rewrite the release checklist** (C15) from sections E and F once the above is settled.
