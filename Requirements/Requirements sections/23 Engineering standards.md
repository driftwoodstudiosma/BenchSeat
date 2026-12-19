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

