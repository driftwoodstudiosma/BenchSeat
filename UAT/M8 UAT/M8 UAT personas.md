# M8 UAT personas

Simulated users who have tried Out Loud Invoicing in the iOS Simulator. Each one is a Claude agent given a persona and a goal, not a script, and not shown the requirements. Findings are in `M8 UAT feedback.md`.

Personas run one at a time, each on its own simulator, which is shut down before the next one starts. Findings are written to `M8 UAT feedback.md` after each persona.

What a simulated user cannot test: iCloud sync between devices, real printing, real sending from the share sheet, and how the app feels in the hand.

## What is built (as of December 19, 2026)

The app is at M8 in the delivery plan (Technical Design section 16). Personas aim only at what is built; anything they run into from a later milestone is recorded as "Not built yet", not as a bug.

| Built | Not built yet |
| --- | --- |
| Document list, search, filters, Owed to you, Mark Paid and Mark Unpaid (M3) | Describe the Job, all of it (M7a to M7c) |
| PDF layout, templates, thumbnails, Preview (M4) | iCloud sync, the first-launch iCloud choice, export (M9) |
| Editor: page, line sheet, validation, reorder, delete with undo, Job Details (M5) | Adaptive layout: iPad split view, iPhone Duo poses, keyboard shortcuts (M10) |
| Lifecycle: finalize, numbering, issued view, new version, void, Recently Deleted, estimate to invoice (M6) | Accessibility, largest text sizes, performance work (M11) |
| Settings: Company, logo, sales tax, terms, numbering, paper, currency, Estimate or Quote (M8) | |

## Round 1 (December 19, 2026)

Build: Debug, from the working tree as of this date. All simulators on iOS 27.2.

| ID | Persona | Simulator | Starting state | Aims at | Status |
| --- | --- | --- | --- | --- | --- |
| P1 | First-time user in a hurry | iPhone 15 | No fixture (real store, first launch) | First launch, the sample estimate, a first estimate from nothing, preview, finalize, share, quit and reopen | Not run yet |
| P2 | Returning user chasing money | iPhone 16 | `-fixture documents` | Owed to you, Mark Paid and Undo, invoice from estimate, new version, void, previous versions, Recently Deleted, search and filters | Not run yet |
| P3 | Owner setting up the business, who chose Quote, in Dark mode | iPhone 17e | `-fixture emptyQuotes` | Company, logo, sales tax, terms, numbering, paper and currency, templates; then whether a new quote and its preview pick all of it up; leftover "estimate" wording | Not run yet |
| P4 | Careful user building a long, detailed estimate by hand | iPhone Air | `-fixture empty` | The line sheet, categories and Charge By, tax, reorder, delete with undo, unfinished lines, a multi-page document, page and Preview showing the same totals | Not run yet |
| P5 | The breaker | iPhone Duo | `-fixture currencies` | Very long names, huge and tiny amounts, two currencies, backing out mid-flow, backgrounding mid-edit, repeated finalize and void, numbering set lower | Not run yet |

Changes from the first draft of this round: the Describe the Job persona was replaced by P4, because Describe the Job is not built. P3 dropped largest text and Reduce Motion (M11) and gained Settings, which is the newest work. P5 stays on the iPhone Duo for its screen size, but fold poses and rotation are M10 and are noted, not reported as bugs.

## Personas to add when their milestone is built

- Describe the Job user, typed and then spoken (M7)
- Two devices on one iCloud account; iCloud off or full (M9)
- iPad user: split view, keyboard, pointer; iPhone Duo fold poses (M10)
- Largest text, Reduce Motion, VoiceOver (M11)
- User on the minimum iOS (26); needs that simulator runtime downloaded
