# Out Loud Invoicing

Out Loud Invoicing is a mobile-first, document-focused invoicing app for iPhone, iPad and iPhone Duo, where the document is the product. Small business owners and sole proprietors use it to write estimates and invoices, send them through the iPhone share sheet, and see who still owes them money. It has a light focus on tradespeople but is meant for a wider market: nothing in the app assumes the user is in a trade. Describe the job, turning spoken or typed words into line items to check, is the lead feature. It is bare bones on purpose: no customer database, no accounts, no servers. Data lives on the device and in the user's private iCloud.

The full name is used everywhere, including the Home Screen, iOS Settings and the app's own text; the short form "Out Loud" is never used alone, for trademark reasons. Code names such as OutLoudDomain are fine. Earlier names (Blue Collar Billing, BenchSeat) must never appear in code, UI, PDFs or file names.

This is version 2.0, a ground-up rebuild of an unreleased v1 called Blue Collar Billing. Do not reuse v1 code or carry over its legacy behavior.

## Where things live

The repository is `OutLoudInvoicing`. All code (the Xcode project, the app target, the local packages and the UI tests) goes in `OutLoudInvoicingCodebase/` and nowhere else (technical design section 3.1). Start work at the repository root, not inside that folder, so this file and the documents below are in reach. `Images & logos/` holds the app icon options, one folder each. The one in use is `Option 10 - spoken on paper` (a placeholder until the designer's final icon); copy its `AppIcon.appiconset` into the asset catalog. `Go Live Plan/` and `Monetizations Plan/` hold the launch and pricing plans; they are background, not requirements.

## Documents: open only what the task needs

The Markdown files are the source of truth. Do not read these documents whole at the start of a session. The three large documents are each an index plus one file per section: open the index, then only the section the task touches, or search for a requirement ID (for example `grep -rn "LIST-05" Requirements/`) and read that part. Section numbers and IDs are unchanged, so "technical design section 5.2" means the section file whose name starts with 05.

| Document | Path | Use it for |
| --- | --- | --- |
| Requirements | Index: `Requirements/Out Loud Invoicing Requirements v2.md`. Sections: `Requirements/Requirements sections/` | What the app must do. Every behavior has an ID such as `LIST-05` or `VOICE-12`. The index lists which section defines each ID prefix. |
| Technical design | Index: `Design/Out Loud Invoicing Technical Design v2.md`. Sections: `Design/Technical Design sections/` | How it is built: layers, schema, algorithms, design decisions `TD-01` to `TD-17`, milestones. |
| Styling guidelines | Index: `Design/Out Loud Invoicing Styling Guidelines.md`. Sections: `Design/Styling Guidelines sections/` | How it looks, feels and reads. Section 11 (Never do) is mandatory; rules marked Hard are never broken. |
| Handoff note | `HANDOFF.md` | Where things stand now, what is next, what is open. Short; read it at the start of a session. |
| Design canvas guide | `Design/Out Loud Invoicing design canvas guide.md` | How the design canvas is organized, how to change a screen, the sample data. Read it before design or golden screen work. |
| Requirements still undefined | `Requirements/Requirements still undefined.md` | Gaps waiting for the owner's answers. Do not build these behaviors until they are decided. |
| Steps still to do | `Steps still to do/Steps still to do.md` | Work a milestone called for but could not finish, such as the M1 spikes that need iCloud. Add a section per round; tick steps as they are done. Open only the round you are working on. |
| Items waiting for the owner | `Claude outputs/Out Loud Invoicing items waiting for the owner.md` | Decisions and outside tasks from the December 13 review. Do not build a behavior listed there until it is decided. |

`History/` holds each document's change history and the handoff note as it stood on December 18 (decisions and why, links to the comparison pages). Do not read it unless the owner asks why something was decided.

If these documents conflict, stop and ask. Do not resolve a conflict by guessing.

## How the owner works

- **Show options before applying anything.** Mock options on a separate page (not the canvas), let the owner pick, then apply. Don't change documents or screens first.
- **List every affected screen before a shared change**, and wait for an OK.
- **Raise conflicts; don't guess.** When a screen and a document disagree, ask which side changes. Then update everything together: the canvas board, the golden PNG (same file name), the Markdown docs, and this file or `.claude/rules/ui-rules.md` if a rule changed.
- **Answer the owner's numbered questions point by point.** The owner replies "1 ok, 2 B, 3 ok with suggestion". Apply only what was approved. If something wasn't answered (for example a bookkeeping fix), ask before doing it.
- **Keep screen numbers stable.** New screens get a letter suffix (05b, 20c).
- **Keep replies short.** Say what changed (screens, documents) and what is still open.
- **Everything goes into the requirements.** The owner wants every decision captured comprehensively, with acceptance checks and a change-history line.
- **The owner makes the git commits.** Edit files and never commit unless asked.
- **One task per session.** Start a fresh session for a new round of work, and end each session with `/wrap-up`, which rewrites `HANDOFF.md`.

## Working rules

- Reference requirement IDs in commit messages and pull requests (for example `LIST-05: Mark Paid and Mark Unpaid`).
- When a change alters behavior, update the requirements Markdown in the same change, keeping existing IDs. New behavior gets a new ID; retired IDs stay listed as Retired.
- When a change alters architecture, the schema or a `TD-` decision, update the technical design Markdown in the same change.
- Do not add features listed as deferred or out of scope (requirements sections 2.4 and 27) without being asked.
- When a document changes, raise its version in its index file and append one line for that version to the end of its change history in `History/` (for example with `>>`). Write each rule once: if a rule changes, change it where it lives, not in a second copy.

## Engineering rules

- Swift 6 language mode, strict concurrency, zero warnings. Minimum iOS and iPadOS 26.
- Respect the layers (technical design section 2): `OutLoudDomain` imports Foundation only; `OutLoudPersistence` and `OutLoudServices` never import SwiftUI views; business rules never live in views.
- No third-party dependencies of any kind. The one bundled file that is not ours or Apple's is the open-licensed document font, Arimo (PDF-01).
- Money is `Decimal`, rounded half up per line, never `Double` (technical design section 4.1).
- Kinds, states, categories and units are enums. Never store numbers or enums as free text outside the raw backing properties.
- Document dates (issue, due, valid until, paid, accepted, declined) are calendar days, never moments.
- Never save the store on every keystroke. Use `LineDraft` and `SaveScheduler` (technical design sections 2.3 and 9.5).
- Never do file I/O or PDF parsing while drawing list rows.
- SwiftData models must stay CloudKit-compatible (technical design section 5.2): defaults or optionals on every property, no unique constraints, optional relationships with inverses. Any model change needs a new schema version and a migration stage. After the production CloudKit schema is deployed, only additive changes are allowed.
- From the first tester build, a model change needs a migration stage or a stated reset.
- iCloud sync follows Apple's guidance (SYNC-01, SYNC-05, TD-07): on by default, one choice at first launch (Use iCloud or Only on this device), changeable in Settings without restarting the app. Both modes use the same store file; never create a second store, never require a restart, never show an alert just because iCloud is unavailable.
- One navigation owner: the `Router` (TD-10). Do not mix navigation styles.
- The editor page is native SwiftUI and is not the PDF layout; only Preview, the PDF and the letterhead on Company (PROF-07) are drawn from `PageModel`. The two must show the same content, labels and totals (TD-08, ENG-03).
- In sync, finalizing wins like void: a finalized document never returns to a draft and its stored amounts and PDF stand (SYNC-06). List rows and Owed to you read the stored amounts, never the lines.
- A printed number is never issued twice, and nothing uses a highest number as a limit: Next Number can go lower and finalize skips used numbers (NUM-02, NUM-06).
- Write tests with Swift Testing for every Domain change. Comments explain why, never what; no tutorial-style comments.
- No analytics, tracking or third-party SDKs. Never log customer data in clear text.

## UI rules

The UI rules are in `.claude/rules/ui-rules.md`. They load by themselves when a file in the app target, the UI tests or the Services package is opened. For design, golden screen or wording work with no such file open, read that file first.

## Build and test

Run from `OutLoudInvoicingCodebase/`. `Scripts/ci.sh` does everything below in order and is what to run before calling a change done.

| What | Command |
| --- | --- |
| Everything (lint, Release build, all tests) | `Scripts/ci.sh` |
| Lint (retired names, the short name, color literals in views, third-party dependencies, style) | `Scripts/lint.sh` |
| Fix style | `Scripts/format.sh` |
| Domain tests, on the Mac | `swift test --package-path Packages/OutLoudDomain` |
| Persistence tests, on the Mac | `swift test --package-path Packages/OutLoudPersistence` |
| Services tests, in the simulator | `(cd Packages/OutLoudServices && xcodebuild -scheme OutLoudServices -destination 'platform=iOS Simulator,name=iPhone 17' test)` |
| Build with warnings as errors | `xcodebuild -project OutLoud.xcodeproj -scheme OutLoud -configuration Release -destination 'generic/platform=iOS Simulator' build` |
| UI tests | `xcodebuild -project OutLoud.xcodeproj -scheme OutLoud -destination 'platform=iOS Simulator,name=iPhone 17' test` |
| UI tests through MobileBuildMCP, from the repository root | `PATH=~/.local/node/bin:$PATH mobilebuildmcp simulator test` |

- MobileBuildMCP (Sentry's build and test tool, installed on the owner's Mac in `~/.local/node`, not part of the app) is the preferred way to run UI tests and report results: use its MCP tools (`test_sim`, `swift_package_test`) when the session has them, otherwise the command above. Its defaults (scheme `OutLoud`, iPhone 18 Pro, error reporting off) are in `.mobilebuildmcp/config.yaml` and its registration in `.mcp.json`, both at the repository root and both ignored by git, so a worktree has neither: there, pass `--project-path`, `--scheme OutLoud` and `--simulator-name`. One test: `--extra-args="-only-testing:OutLoudUITests/<Class>/<test>"`. When another session is building or testing, use a different simulator and add `--derived-data-path ~/Library/Developer/Xcode/DerivedData/OutLoud-MobileBuildMCP` so the builds do not collide. If the tool is missing, use the `xcodebuild` command.
- The app scheme runs only the UI tests. Package tests run through their own package, as above; a local package's test target cannot be added to the app scheme from the command line.
- The bundle ID and team are set only in `Config/Identity.xcconfig`; the build variant (core test, full test, App Store) only in `Config/Variant.xcconfig`. Other project-wide build settings are in `Config/Shared.xcconfig`, not in the project file.
- The app target and UI tests use folders Xcode keeps in step with the disk: a file added under `OutLoud/` or `OutLoudUITests/` is in the build with no project-file edit.
- Debug builds take the launch argument `-fixture empty`, `emptyQuotes`, `documents`, `currencies`, `quotes`, `invoiced` or `invoicedQuotes` to run on an in-memory sample list dated December 12, 2026 (Technical Design 18.5). UI tests always use one.
- The Services tests compare whole document pages with pictures in `Packages/OutLoudServices/Tests/OutLoudServicesTests/Snapshots/`. After a deliberate layout change, record them again with `TEST_RUNNER_RECORD_SNAPSHOTS=1` in front of the Services test command and look at the new pictures before keeping them (Technical Design 18.6).
- Xcode Cloud is not set up yet (it needs the owner's developer account). Until it is, `Scripts/ci.sh` on a Mac is the check.
