# Out Loud Invoicing

Out Loud Invoicing is a mobile-first, document-focused invoicing app for iPhone, iPad and iPhone Duo, where the document is the product. Small business owners and sole proprietors use it to write estimates and invoices, send them through the iPhone share sheet, and see who still owes them money. It has a light focus on tradespeople but is meant for a wider market: nothing in the app assumes the user is in a trade. Describe the job, turning spoken or typed words into line items to check, is the lead feature. It is bare bones on purpose: no customer database, no accounts, no servers. Data lives on the device and in the user's private iCloud.

The full name is used everywhere, including the Home Screen, iOS Settings and the app's own text; the short form "Out Loud" is never used alone, for trademark reasons. Code names such as OutLoudDomain are fine. Earlier names (Blue Collar Billing, BenchSeat) must never appear in code, UI, PDFs or file names.

This is version 2.0, a ground-up rebuild of an unreleased v1 called Blue Collar Billing. Do not reuse v1 code or carry over its legacy behavior.

## Where things live

The repository is `OutLoudInvoicing`. All code (the Xcode project, the app target, the local packages and the UI tests) goes in `OutLoudInvoicingCodebase/` and nowhere else (technical design section 3.1). Start work at the repository root, not inside that folder, so this file and the documents below are in reach. `Images & logos/` holds the app icon options, one folder each. The one in use is `Option 10 - spoken on paper` (a placeholder until the designer's final icon); copy its `AppIcon.appiconset` into the asset catalog. `Go Live Plan/` and `Monetizations Plan/` hold the launch and pricing plans; they are background, not requirements.

## Documents to read first

The Markdown files are the source of truth. The `.docx` files next to them are review copies and may lag behind; never edit them directly.

| Document | Path | Use it for |
| --- | --- | --- |
| Requirements | `Requirements/Out Loud Invoicing Requirements v2.md` | What the app must do. Every behavior has an ID such as `LIST-05` or `VOICE-12`. |
| Technical design | `Design/Out Loud Invoicing Technical Design v2.md` | How it is built: layers, schema, algorithms, design decisions `TD-01` to `TD-17`, milestones. |
| Styling guidelines | `Design/Out Loud Invoicing Styling Guidelines.md` | How it looks, feels and reads. Section 11 (Never do) is mandatory; rules marked Hard are never broken. |
| Handoff note | `HANDOFF.md` | Where everything lives, how the design canvas is organized, decisions and why, how the owner works, open items. Read it before design work. |
| Requirements still undefined | `Requirements/Requirements still undefined.md` | Gaps waiting for the owner's answers. Do not build these behaviors until they are decided. |
| Steps still to do | `Steps still to do/Steps still to do.md` | Work a milestone called for but could not finish, such as the M1 spikes that need iCloud. Add a section per round; tick steps as they are done. |
| Items waiting for the owner | `Claude outputs/Out Loud Invoicing items waiting for the owner.md` | Decisions and outside tasks from the December 13 review. Do not build a behavior listed there until it is decided. |

If these documents conflict, stop and ask. Do not resolve a conflict by guessing.

## Working rules

- Reference requirement IDs in commit messages and pull requests (for example `LIST-05: Mark Paid and Mark Unpaid`).
- When a change alters behavior, update the requirements Markdown in the same change, keeping existing IDs. New behavior gets a new ID; retired IDs stay listed as Retired.
- When a change alters architecture, the schema or a `TD-` decision, update the technical design Markdown in the same change.
- Do not add features listed as deferred or out of scope (requirements sections 2.4 and 27) without being asked.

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

## UI rules (summary of Styling Guidelines; section 11 lists each rule with its reason and strictness)

- The feel is "calm at a glance, quick in the hand" (Styling Guidelines section 2): sturdy not heavy, calm not empty, fast not rushed, warm not cute, plain not bland, confident not loud. Borrow from Adobe Scan (documents as objects) and Apple Wallet and Weather (one big glanceable number). Speed comes from fewer taps, never from cramming.
- Copy the golden screens in `Golden Screens/` (iPhone, iPad and iPhone Duo, each with Light mode and Dark mode; see its README) (iPhone screens numbered 01 to 42 in flow order, 43 to 45 drawn for dark mode, 46 and 46b for iPad, plus `00 Color and type key.png` and the do/don't mood board; find the screen you are building by its name) for spacing, type and color. Golden screens fix the content and wording of bars, sheets and the keyboard, not their look: those are drawn as iOS draws them. Before calling a screen done, run the review checklist in Styling Guidelines section 2.8 and meet the measurable targets in section 2.5 (5 rows visible, usually one filled primary button, 7:1 contrast for text and amounts, 52 pt primary targets in the content, actions in thumb reach).
- Until the editor screens listed in `Steps still to do` (the December 16 round and Round 20, December 17) and the Numbering screens 39 and 39b are redrawn, the requirements and Styling Guidelines win over those golden screens.
- Native iOS 26 components first: navigation bars, lists, toolbars, search, sheets, forms. Where the styling guide and current iOS disagree about a bar, sheet, menu, alert or the keyboard, iOS wins on every device. Never hide the navigation bar to draw a custom header. Confirmations, alerts and menus use the standard presentations and appear however the current iOS shows them; a golden screen fixes their wording and buttons, not their layout (ADAPT-05).
- Layout follows size classes, safe areas and container size only; never check the device model, idiom, orientation or screen size (ADAPT-05). Build with the current SDK (iOS 27 or later). On iPhone Duo, iOS places the side bar, avoids the fold and sizes the panes; give every toolbar button a symbol and a title and let it. If an iPad or iPhone Duo golden screen disagrees with standard iOS behavior, iOS wins.
- Golden screens marked "iOS system screen" (26 Share sheet, 41b Save to Files) show Apple's own UI for context only. Present them with the native API (`ShareLink` or `UIActivityViewController`; `UIDocumentPickerViewController(forExporting:)` or `fileExporter`) and never recreate, restyle or approximate them.
- The document is the product: customer, job, work and amounts get the best space. No hero banners, slogans, stock photos, illustrations or motivational lines on the document list or editor.
- No gradients, glowing borders, blur, glass or material effects on content (rows, cards, the page, fields and the buttons among them). Bars are the system's and use its glass: system toolbars and toolbar items first, or `safeAreaBar` with `.glassProminent` for the one main action and `.glass` for the others; never a custom bar background, divider or hand-built glass. No cream or beige backgrounds with serif headlines and clay accents (serif is allowed in PDF templates).
- Native list rows with thin dividers, except document rows, which are separate cards with a 6 pt gap and no dividers (LIST-02). No card inside a card; cards only for physical objects such as documents and their thumbnails. The one exception: lines on the editor page are rounded rows with a hairline (EDIT-07; owner, December 17). No eyebrow labels above screen titles.
- Shadows the app draws are only for things that represent paper: document thumbnails, the editor page, the preview page. The shadow under system glass is iOS's.
- On glass, tint only the one main action; other labelled glass buttons have action-blue labels; keyboard helpers stay Ink.
- An unfinished line on the editor page has an ochre outline and the pale ochre fill; only a line too large to preview is red (VAL-02, VAL-04).
- Status is quiet text on a line under the amount ("Unpaid · Due Dec 18", "Overdue · 17 days", "Paid" with no date). Only the status word is colored. No pills, dots or outlined badges in lists, and no accent color per document type.
- Amounts are right-aligned with tabular figures.
- On documents (PDF, preview, thumbnails and the editor page) the total sits in a Stone (#ECEAE6) band. There is no blue rule above the totals.
- Voice entry is labeled "Describe the Job" with a mic symbol. No sparkles, orbs or AI hype.
- Document thumbnails are real miniature pages (Adobe Scan style) drawn from the document, in a list, not a grid. The amount sits alone at the right of the row; the status line goes under the job line.
- New and existing lines use the one line sheet over the page: Add Line Item adds an empty row and opens the sheet on it; nothing has to be tapped to keep a line and there is no Cancel; one tap of the sheet's checkmark closes the line, keyboard and all; Add Another Line is filled once the line is complete, with a neutral Done beside it on the keyboard bar that does what the checkmark does, and Next goes to the next empty field (EDIT-09, LINE-02, LINE-07, LINE-08, LINE-14). A complete new line's blue fades as the sheet closes; a line that closes unfinished goes straight to ochre, never blue first (EDIT-10, VAL-04). The page's fields have no Done bar over the keyboard: a checkmark in the top bar ends editing (EDIT-02). The first category is Labor by default, or Time if the user chose it in Settings (TERM-10 to TERM-15): take its name from the setting, never hard-code either word, and never prompt for the setting. Charge By choices follow the category: Labor Hours, Days, Flat; Materials Each, Ft, Sq Ft, Flat; Other Each, Flat. Never offer Hours for materials.
- Numbering is edited in a sheet with Cancel and Save (NUM-07); other settings save when a field is left.
- Describe the job shows recognized values highlighted and lines building while the user talks, then Check the lines (no questions; each line shows how it was read), then the added lines tinted with Undo.
- Describe the job rules that are easy to get wrong (Requirements section 12): the app's own reader runs on every device and Apple's model is only a checked second opinion; a line never shows a number that is not in the user's words; a doubtful number is marked Check this number in ochre; no working screen mentions Apple Intelligence, a model or the device's age; the words of a description are kept in a device-only file, never in the synced document and never in logs.
- SF Symbols only, SF Pro with Dynamic Type text styles only in the interface; documents (the PDF, the preview and the editor page) use Arimo. No emoji as icons, no decorative icon beside every field, text labels for unfamiliar actions.
- Motion only to explain a change: lines appear in place, totals update directly (never count up), filter changes swap rows without sliding the list, a live waveform while listening. No confetti, bouncing or idle pulsing. Respect Reduce Motion.
- No color literals in views; use the asset catalog palette (Coastal Deep, defined in the Styling Guidelines). PDF template colors live in the template definitions.
- Copy follows the Styling Guidelines voice table: "New Estimate", "Start Invoice from Estimate", "Delete Line Item", "Mark Paid". No marketing words, no exclamation points, no "Oops".
- Messages state what happens; they never tell the user what to do with their own business (no "need to", "make sure", "remember to"). `Scripts/lint.sh` checks it.
- Only a failed save offers Try Again; an action that can no longer be done says so or ends quietly.
- Capitalization follows Apple's convention (Styling Guidelines section 3.3): title-style for what you tap or what names a screen, sentence-style for what you read. Documents (the PDF, Preview, thumbnails and the printed labels on the editor page) keep their own sentence-case labels. Mark a new label's String Catalog entry with a "Title-style" comment; `TitleStyleTests` checks it.
- The user chooses Estimate or Quote (Requirements TERM). Never hard-code "estimate" in copy: take the word, article, plural and prefix from DocumentTerm (Styling Guidelines section 3.2), in its title-style form for labels (New Quote) and lowercase in running text. Golden screens use Estimate; 01b, 01c, 05f, 10b, 27d, 35h and 35i show the Quote side. The Settings label is "Estimate or Quote".
- Screenshots, previews, demos and UI tests use the sample job: Brindle Falls Woodworks, Rosa Kettering, Back stair repair, total $820.00 (Styling Guidelines section 9.1). Never John Doe, Acme or arbitrary amounts, and never a real business, street address, town, ZIP code or phone number: new sample details must be invented and checked, with 555-01xx phones and .example websites.
- No settings switches to hide unfinished features; use build flags. Real user preferences are fine.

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
