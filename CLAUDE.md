# BenchSeat

BenchSeat is an iPhone, iPad and iPhone Duo app for tradespeople and one-person businesses to write estimates and invoices, send them as PDFs, and see who still owes them money. It is bare bones on purpose and document-centric: no customer database, no accounts, no servers. Data lives on the device and in the user's private iCloud.

This is version 2.0, a ground-up rebuild of an unreleased v1 called Blue Collar Billing. Do not reuse v1 code or carry over its legacy behavior.

## Documents to read first

The Markdown files are the source of truth. The `.docx` files next to them are review copies and may lag behind; never edit them directly.

| Document | Path | Use it for |
| --- | --- | --- |
| Requirements | `Requirements/BenchSeat Requirements v2.md` | What the app must do. Every behavior has an ID such as `LIST-05` or `VOICE-12`. |
| Technical design | `Design/BenchSeat Technical Design v2.md` | How it is built: layers, schema, algorithms, design decisions `TD-01` to `TD-10`, milestones. |
| Styling guidelines | `Design/BenchSeat Styling Guidelines.md` | How it looks, feels and reads. Section 9 (Never do) is mandatory. |

If these documents conflict, stop and ask. Do not resolve a conflict by guessing.

## Working rules

- Reference requirement IDs in commit messages and pull requests (for example `LIST-05: Mark Paid from the list`).
- When a change alters behavior, update the requirements Markdown in the same change, keeping existing IDs. New behavior gets a new ID; retired IDs stay listed as Retired.
- When a change alters architecture, the schema or a `TD-` decision, update the technical design Markdown in the same change.
- Do not add features listed as deferred or out of scope (requirements sections 2.4 and 27) without being asked.

## Engineering rules

- Swift 6 language mode, strict concurrency, zero warnings. Minimum iOS and iPadOS 26.
- Respect the layers (technical design section 2): `BenchSeatDomain` imports Foundation only; `BenchSeatPersistence` and `BenchSeatServices` never import SwiftUI views; business rules never live in views.
- No third-party dependencies of any kind.
- Money is `Decimal`, rounded half up per line, never `Double` (technical design section 4.1).
- Kinds, states, categories and units are enums. Never store numbers or enums as free text outside the raw backing properties.
- Never save the store on every keystroke. Use `LineDraft` and `SaveScheduler` (technical design sections 2.3 and 9.5).
- Never do file I/O or PDF parsing while drawing list rows.
- SwiftData models must stay CloudKit-compatible (technical design section 5.2): defaults or optionals on every property, no unique constraints, optional relationships with inverses. Any model change needs a new schema version and a migration stage. After the production CloudKit schema is deployed, only additive changes are allowed.
- iCloud sync follows Apple's guidance (SYNC-01, SYNC-05, TD-07): on by default, one choice at first launch (Use iCloud or Only on this device), changeable in Settings without restarting the app. Both modes use the same store file; never create a second store, never require a restart, never show an alert just because iCloud is unavailable.
- One navigation owner: the `Router` (TD-10). Do not mix navigation styles.
- Write tests with Swift Testing for every Domain change. Comments explain why, never what; no tutorial-style comments.
- No analytics, tracking or third-party SDKs. Never log customer data in clear text.

## UI rules (summary of Styling Guidelines section 9)

- Native iOS 26 components first: navigation bars, lists, toolbars, search, sheets, forms. Never hide the navigation bar to draw a custom header.
- No gradients in the app interface (designer-made identity work is exempt). No cream or beige backgrounds combined with serif headlines and clay accents; serif type is allowed in PDF templates.
- No hero banners or slogans on everyday screens (onboarding and App Store screenshots are exempt).
- Prefer native list rows. Cards only for physical objects such as document thumbnails, never as the default container.
- Shadows only on things that represent paper: document thumbnails, the editor page, the preview page. No shadows on rows, cards, buttons or containers.
- Colored stripes or bars only when the color encodes data; never decorative left-border accents.
- No emoji as icons and no sparkle icons. SF Symbols only. SF Pro with Dynamic Type text styles only. No custom glass or blur.
- Motion only to show a change of state or live feedback (such as the microphone level). No animation on appear, no idle pulsing. Respect Reduce Motion.
- No color literals in views; use the asset catalog palette (Coastal Deep, defined in the Styling Guidelines). PDF template colors live in the template definitions.
- Copy is short and plain: "New estimate", "Mark paid", "Owed". No marketing words, no exclamation points, no "Let's get started".
- Status color always comes with text.
- Sample and preview data uses realistic trade examples (for example "Ruiz kitchen, 14 Cedar St"), never John Doe or Acme.
- No settings switches to hide unfinished features; use build flags. Real user preferences are fine.

## Build and test

The Xcode project has not been created yet. When it exists, record the build, test and lint commands here (milestone M0 in the technical design).
