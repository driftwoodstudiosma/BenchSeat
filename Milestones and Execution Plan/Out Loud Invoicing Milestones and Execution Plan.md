# Out Loud Invoicing: milestones and execution plan

_Version 0.2 · December 15, 2026 (Acknowledgements checks added to M13) · the owner's step-by-step plan from an empty code folder to the App Store, built on the milestones in Technical Design section 16_

## How to use this plan

- Work top to bottom. Tick each box when it is done. Do not start a milestone until the one before it has met its "Done when".
- Each milestone says what Claude Code builds, what you do, and how you know it is finished. Your steps are the ones only you can do: decisions, accounts, devices, testers, commits.
- The milestones, their scope and their exit criteria come from the Technical Design, section 16. If this plan and the Technical Design ever disagree, the Technical Design wins; ask Claude Code to fix this plan.
- No dates yet. After M2, write a target date beside each remaining milestone in the tracker, based on how long M0 to M2 took.

## Tracker

| # | Milestone | Status | Target date |
| --- | --- | --- | --- |
| 0 | Before any code | Not started | |
| M0 | Project | Not started | |
| M1 | Domain and spikes | Not started | |
| M2 | Persistence | Not started | |
| M3 | Document list | Not started | |
| M4 | Layout engine and PDF | Not started | |
| M5 | Editor | Not started | |
| M6 | Lifecycle | Not started | |
| M8 | Settings and profile | Not started | |
| M9 | Sync and export | Not started | |
| M10 | Adaptive layout | Not started | |
| M11 | Quality | Not started | |
| M12 | Core beta (TestFlight wave 1) | Not started | |
| M7a | Describe the job, round V0 | Not started | |
| M7b | Describe the job, round V1 | Not started | |
| M7c | Describe the job, rounds V2 and V3 | Not started | |
| M13 | Release | Not started | |

M7 comes after M12 on purpose: the core app goes to testers first, and Describe the job follows in a second wave. The numbers are kept from earlier plans.

## The loop for every milestone

Every milestone runs the same way.

1. **Start a fresh Claude Code session at the repository root** (`Desktop/OutLoudInvoicing`), not inside the code folder.
2. **Give it the milestone.** Use the prompt below, changing the milestone name.
3. **Read its plan before it codes.** It should list the requirement IDs, the golden screens and the tests it will write. Say yes, or correct it.
4. **Let it build.** It works inside `OutLoudInvoicingCodebase/` and runs the tests itself.
5. **Ask for a review pass.** At the end, have it check its own work against the requirement IDs, the golden screens and Styling Guidelines section 2.8, and fix what it finds.
6. **Try it yourself.** Run the app in the Simulator, and on a phone from M3 on. Use the sample job.
7. **Commit.** Message names the milestone and the main requirement IDs, for example `M3: Document list (LIST-01 to LIST-11)`.
8. **Tick the tracker** and do your own steps for the next milestone.

### The prompt to start a milestone

> Read CLAUDE.md and HANDOFF.md. We are starting milestone M3 (Document list) in Technical Design section 16. Before writing code, list the requirement IDs, the golden screens and the tests this milestone covers, and anything in the documents that conflicts or is undecided. Then build it in OutLoudInvoicingCodebase/, with tests, until its exit criteria pass. Update the requirements or technical design Markdown if behavior or architecture changes. Do not commit.

### Rules to hold Claude Code to

- One milestone per session. A long session that wanders across milestones loses track.
- If it says two documents conflict, decide, and have it write the decision into the document.
- It never builds anything from Requirements 27.1 (deferred) or "Requirements still undefined" without your say.
- Model: Fable for every milestone while budget allows; drop to Opus with `/model` for routine stretches if usage climbs.

---

## 0. Before any code

Nothing can be signed, uploaded or tested on a phone without these.

- [ ] A Mac with the latest Xcode (iOS 27 SDK or later) and Claude Code installed.
- [ ] Apple Developer Program membership under the seller name (Driftwood Studios, or the name you choose).
- [ ] Decide the bundle ID and the iCloud container name. The container can never be renamed. Write both into Technical Design section 3.2 (Claude Code can do it once you give the names).
- [ ] Reserve the name "Out Loud Invoicing" in App Store Connect, and record the trademark check.
- [ ] Order or borrow the test devices: an iPhone 11 or SE 2nd generation, an iPhone 13 or 14, an iPhone 15 Pro or later, an iPad with and one without Apple Intelligence, an iPhone Duo. Keep one of each on iOS 26.
- [ ] Commit everything in the repository, and empty `_to_delete/`.

**Done when:** you can sign in to App Store Connect, the bundle ID and container are chosen, and a phone is plugged into the Mac.

---

## M0 · Project

**Goal:** an empty app that builds cleanly.

**Claude Code builds:** the Xcode project and folder layout in `OutLoudInvoicingCodebase/` (Technical Design 3.1); the three local packages; build settings (Swift 6, strict concurrency, zero warnings); the palette in the asset catalog; the String Catalog; the privacy manifest; continuous integration.

**You:**
- [ ] Give it the bundle ID, container and team.
- [ ] Open the project in Xcode once and run it on your phone.
- [ ] Check that `CLAUDE.md` "Build and test" now holds the real build, test and lint commands.

**Done when:** the empty app builds with zero warnings in CI.

---

## M1 · Domain and spikes

**Goal:** every business rule in code with tests, and answers to the risky questions before anything is built on them.

**Claude Code builds:** all Domain types (money, documents, lines, numbering, states) with Swift Testing tests. Short experiments ("spikes") on: Decimal through CloudKit; switching iCloud on and off without restarting; what happens to documents on iCloud sign-out and account change; whether sync errors such as a full iCloud account can be seen; streaming speech recognition; Apple's on-device model.

**You:**
- [ ] Read the spike findings it writes into the Technical Design.
- [ ] Decide the two items waiting on the spike: what happens to documents on iCloud sign-out (A5), and what the sync status line may claim (B11). Then have it draw Settings › iCloud when not signed in, and update screen 40.

**Done when:** Domain tests pass and the spike findings are recorded.

---

## M2 · Persistence

**Goal:** documents can be saved, found and deleted safely, in a shape iCloud can sync.

**Claude Code builds:** SchemaV1 (every model and field 2.0 needs, including the ones only Describe the job uses), the store, document operations, the company profile, search, Recently deleted purge.

**You:**
- [ ] Nothing to decide unless it raises a conflict. This is the milestone where the schema is fixed: once it reaches production in M12, it can only be added to.

**Done when:** store tests pass and the schema review gate is passed (Technical Design 15.4).

**Then:** write target dates for the remaining milestones in the tracker.

---

## M3 · Document list

**Goal:** the first screen people see, working with sample data.

**Claude Code builds:** the Documents list, rows with page thumbnails, status lines, search, filters, Owed to you, Mark paid and Mark unpaid, the New sheet, empty states, the sample estimate.

**Golden screens:** 03, 04, 05 to 05h, 06, 06b, 07, 08, 08b, 09, 10, 10b, 11 to 11c.

**You:**
- [ ] Hold the app beside the golden screens on a real phone. Check five rows fit, amounts line up, status is quiet text.
- [ ] Try it with large text (Settings › Accessibility on the phone).

**Done when:** the list's requirement scenarios pass with sample data.

---

## M4 · Layout engine and PDF

**Goal:** the document itself, exactly as the customer will receive it.

**Claude Code builds:** the page layout, the PDF renderer, the Classic, Compact and Statement templates, the Stone total band, real thumbnails, snapshot tests including multi-page documents.

**Golden screens:** 24, 24c, 35b, 35c, and the template pictures.

**You:**
- [ ] Open the sample PDFs on your Mac and print one. Check the total, the fonts and the page breaks.

**Done when:** the snapshot suite is green, including multi-page.

---

## M5 · Editor

**Goal:** writing an estimate by hand, start to preview.

**Claude Code builds:** the editor page, both line sheets, validation, saving without lag, reorder, delete with undo, Job details, address suggestions.

**Golden screens:** 12 to 18, 12b, 12c, 14b to 14f, 15b, 16b, 16c, 17b.

**You:**
- [ ] Write a real estimate from one of your own jobs on the phone, standing up, one-handed.
- [ ] Note anything slow or awkward and give it to Claude Code before moving on.

**Done when:** scenario A works up to Preview on iPhone.

---

## M6 · Lifecycle

**Goal:** finalize, send, invoice, get paid.

**Claude Code builds:** finalize and the Finalized sheet, numbering, the finished document screens, estimate and invoice states, Replace with new version, void, Recently deleted, invoice from estimate.

**Golden screens:** 24 to 34b, including 25b to 25g, 27b to 27d, 28b, 31b to 31d, 33b.

**You:**
- [ ] Run scenarios A to D yourself: estimate, invoice, overdue and void, new version.
- [ ] Share a PDF to yourself by Messages and by email; open it on another device.

**Done when:** scenarios A to D and G pass.

---

## M8 · Settings and profile

**Goal:** the business details and preferences.

**Claude Code builds:** company profile and logo cropper, tax, Estimate or Quote, Labor or Time, numbering, invoices due, estimates valid for, paper size, currency, About (Help and support, Share diagnostics, Acknowledgements).

**Golden screens:** 35 to 39c, 35d to 35j, 38, 42.

**You:**
- [ ] Decide how the support page takes contact (a form or an address), so Help and support has somewhere to go.
- [ ] Turn tax on and run scenario F.

**Done when:** scenario F passes.

---

## M9 · Sync and export

**Goal:** documents on all the user's devices, and a copy they can keep.

**Claude Code builds:** iCloud sync, the first-launch iCloud choice (and the later sheet when there was no account), switching without restarting, duplicate handling, the sync status, Export, the "Couldn't open your documents" screen.

**Golden screens:** 01 to 02b, 03b, 40, 40b, 41 to 41e.

**You:**
- [ ] Sign in to the same Apple Account on two devices and run scenario H: edit on one, see it on the other; go offline and back.
- [ ] Export, then open the files in the Files app.

**Done when:** scenario H passes on two devices.

---

## M10 · Adaptive layout

**Goal:** iPad and iPhone Duo.

**Claude Code builds:** the split view, the line panel, window resizing, keyboard shortcuts, toolbar buttons with titles, iPhone Duo folded, open and tall.

**Golden screens:** everything in `Golden Screens/iPad/` and `Golden Screens/iPhone Duo/`, plus 46 and 46b. Where a picture and standard iOS behavior disagree, iOS wins.

**You:**
- [ ] Use it on an iPad with a keyboard and on the iPhone Duo in each pose.
- [ ] Have it redraw the iPad and iPhone Duo golden screens from the real build (review item D8).

**Done when:** scenario I passes.

---

## M11 · Quality

**Goal:** fast, accessible and steady.

**Claude Code builds:** accessibility work (VoiceOver, large text, contrast), longer-text checks, performance work, diagnostics.

**You:**
- [ ] Turn on VoiceOver and complete scenario A yourself.
- [ ] Compare dark mode on a real phone with the dark golden screens, including the keyboard colors (review item D9).
- [ ] Note which Accessibility Nutrition Labels pass; you will claim only those in App Store Connect.

**Done when:** scenario J and the performance targets pass.

---

## M12 · Core beta (TestFlight wave 1)

**Goal:** real people using the core app on real jobs, without Describe the job.

**Before it starts, you:**
- [ ] Name the internal testers and 5 to 15 outside testers: people who bill customers for their own work, a spread of trades and other sole proprietors, two or more on older iPhones.
- [ ] Choose the TestFlight feedback email.
- [ ] Put the privacy policy and support page live, even in a first form.
- [ ] A placeholder app icon is in place.

**Claude Code does:** deploys the production iCloud schema (after this, the schema can only be added to), makes core test builds with Describe the job compiled out, writes the tester script from scenarios A to J and the "what to test" notes, fixes what testers report.

**You:**
- [ ] Upload the build and send it to internal testers, then to outside testers (the first outside build goes through Apple's beta review).
- [ ] Tell testers real jobs are safe to enter: their documents carry into the released app.
- [ ] Upload a new build at least every two months; TestFlight builds stop working after 90 days.

**Done when:** testers complete scenarios A to D and F to J, and no open problem loses data.

---

## M7a · Describe the job, round V0 (collect)

**Goal:** the voice pipeline working end to end, and real descriptions collected.

**Before it starts, you:**
- [ ] Recruit 10 to 20 working owners to record voice memos of real jobs, with the consent wording in `Design/Describe the job real test set plan.md`.
- [ ] Name the mailbox for Send this description.

**Claude Code builds:** the tidy step, number reader, line builder and checker; speech capture; the saved words file; the Describe the job sheet and Check the lines; the tester tools and the scoring target.

**Golden screens:** 19 to 23, 19b to 19f, 20b to 20i, 21b, 21c, 22b.

**You:**
- [ ] Use it on your own jobs on the oldest and newest phones. Send descriptions from the test build.

**Done when:** no path loses words, about 50 real descriptions are collected, and the real test set is started.

---

## M7b · Describe the job, round V1 (trained reader)

**Goal:** the app's own reader meets the quality bars.

**Claude Code builds:** the training data generator, training runs, the trained reader, the automated audio checks.

**You:**
- [ ] Keep the real test set growing toward 200 descriptions, each with the correct lines written by hand.
- [ ] Look at the scores beside the simple reader's in the build notes.

**Done when:** the trained reader meets the bars on the real descriptions (85% of lines exactly right, 97% of numbers right, no invented prices).

---

## M7c · Describe the job, rounds V2 and V3 (second opinion, outside testers)

**Goal:** proven on real jobs by people other than you.

**Claude Code builds:** Apple's on-device model as a checked second opinion on phones that have it, and full test builds for outside testers.

**You:**
- [ ] Send full builds to the outside testers. Ask for real jobs, not tests.
- [ ] Decide, if asked, whether to launch without the second opinion (allowed if the trained reader alone meets the bars).

**Done when:** scenario E passes on every kind of device, and the bars hold on real descriptions for two weeks. If they do not, the launch waits (VOICE-91).

---

## M13 · Release

**Goal:** on the App Store in the United States.

**Before submitting, you:**
- [ ] Final app icon and App Store pictures from a designer.
- [ ] Approve the listing: name, subtitle "Estimates & invoices by voice", description, keywords (drafts in the go live plan, section 6).
- [ ] Answer App Privacy (no data collected), age rating and Accessibility Nutrition Labels in App Store Connect.
- [ ] App Review notes and a review contact.
- [ ] Support and privacy pages live; the website page corrected (full name everywhere) and ready.
- [ ] Acknowledgements checks (go live plan, section 4): the bundled Arimo-OFL.txt matches the release's OFL.txt, copyright line included; the screen shows the copyright line and the full licence; Arimo-Regular.ttf and Arimo-Bold.ttf are the unmodified 1.33 release files; 1.33 is under the SIL Open Font License 1.1; a lawyer has glanced at the screen and the licence file.

**Claude Code does:** the release-candidate build (the exact App Store build, tester tools compiled out), screenshots from the sample job, the review notes, the release checklist (Technical Design 15.5).

**You:**
- [ ] Send the release candidate to every tester for one week.
- [ ] Submit that exact build with manual release chosen.
- [ ] After approval: release with phased release on. Tell only testers for the first days and ask them for reviews.
- [ ] After a quiet week: put the website page live, then the first videos and posts (go live plan, sections 8 and 9).

**Done when:** the release checklist is complete and the app is live.

---

## After launch

- [ ] Weeks 1 to 4: fix what users report in 2.0.1, through the same release-candidate path. Reply to reviews.
- [ ] Each new iOS version: re-test iPhone Duo and Apple Intelligence devices (Technical Design 15.7).
- [ ] Month 3: review the measures in the go live plan, section 10; decide on other English-speaking countries.
- [ ] Month 6: look at pricing again, using the conditions in the monetization plan.

## Where to look

| Need | Document |
| --- | --- |
| What the app must do | `Requirements/Out Loud Invoicing Requirements v2.md` |
| How it is built; milestones | `Design/Out Loud Invoicing Technical Design v2.md`, sections 15 and 16 |
| How it looks | `Design/Out Loud Invoicing Styling Guidelines.md` and `Golden Screens/` |
| Your open tasks | `Claude outputs/Out Loud Invoicing items waiting for the owner.md` |
| Launch and marketing | `Go Live Plan/Out Loud Invoicing Go Live and Go To Market Plan.md` |
| Pricing | `Monetizations Plan/Out Loud Invoicing Monetization Plan.md` |
| Voice test set | `Design/Describe the job real test set plan.md` |
