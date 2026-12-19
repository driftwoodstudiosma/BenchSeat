## 16. Delivery plan

Work is organized as vertical milestones. Each ends with something runnable and a test suite that stays green. They are listed in build order: the core app first (M0 to M6, M8 to M11), then wave 1 of TestFlight (M12), then the Describe the job rounds as wave 2 (M7a to M7c), then release (M13). Milestone numbers are kept from earlier versions of this plan, which is why M7 comes after M12. The Describe the job code in OutLoudDomain (tidy step, number reader, line builder, verifier) has no screens and can be written any time after M1.

| Milestone | Scope | Exit criteria |
| --- | --- | --- |
| M0 Project | Repository layout, packages, build settings, CI, palette, String Catalog, privacy manifest | Empty app builds with zero warnings in CI |
| M1 Domain and spikes | All Domain types and tests; spikes for Decimal through CloudKit, switching sync mode in place, what happens to the local store on iCloud sign-out and account change (section 6.2), whether sync events and errors such as a full iCloud account can be observed (SYNC-02), SpeechAnalyzer streaming, Foundation Models typed output | Domain tests pass; spike findings recorded in this document |
| M2 Persistence | SchemaV1, StoreFactory, DocumentStore operations, profile singleton, search field, purge | Store tests pass on in-memory containers; schema review gate passed (15.4) |
| M3 Document list | List, rows, status lines, thumbnails placeholder, search, filters, Owed to you, Mark Paid and Mark Unpaid, New sheet, empty states, sample estimate | Scenario rows from LIST requirements pass with fixtures |
| M4 Layout engine and PDF | TemplateSpec, layout, PDF renderer, Classic and Compact templates plus a third, total band, page-one rule, snapshots, thumbnails | Snapshot suite green including multi-page |
| M5 Editor | Page view, line sheet, validation, saving, reorder, delete with undo, Job Details, address completion | Scenario A to preview works on iPhone |
| M6 Lifecycle | Finalize, finalized card, numbering, issued view, estimate and invoice states, new version, void, Recently Deleted, conversion | Scenarios A to D and G pass |
| M8 Settings and profile | Profile, logo cropper, tax, terms, numbering settings, paper and currency | Scenario F passes |
| M9 Sync and export | CloudKit configuration, first-launch iCloud choice, mode switching, remote change coordinator, status, duplicate detection, export. On a new install with iCloud on, the first finalize waits until the first fetch has finished, so a device does not start again at 0001 before its documents arrive (recorded December 18 with the numbering change; not built yet). Recorded December 18 with the app-wide edge cases: sync inherits calendar days, so two devices in different zones agree, and export by date range uses the stored issue day (6.4, 7.8); the profile merge takes the later value field by field (5.6); a document that arrives before its PDF, and an Undo overtaken by another device, are already handled (6.4); the full recovery screen replaces the small one (ERR-06) | Scenario H passes on two devices |
| M10 Adaptive layout | Split view, inspector sheet, scene storage, keyboard shortcuts, toolbar items with titles and priorities, iPhone Duo poses in Device Hub and on a device | Scenario I passes |
| M11 Quality | Accessibility, pseudo-localization, performance work, diagnostics | Scenario J and performance targets pass |
| M12 Core beta (wave 1) | CloudKit production deploy (15.4); core test builds without Describe the job, to internal testers and then outside testers (VOICE-87); fixes | Testers complete scenarios A to D and F to J; no open problem that loses data |
| M7a Voice round V0 | TextTidier, NumberReader, LineBuilder, LineVerifier, yardstick labeller; SpeechCaptureService with both engines; TranscriptStore; voice sheet and Check the Lines; tester tools and the scoring target | No path loses words; about 50 real transcripts collected; real test set started |
| M7b Voice round V1 | Generator, training runs, TaggedReader; automated audio chain | The trained reader meets the bars on the real text set (VOICE-84) |
| M7c Voice rounds V2 and V3 | ModelReader and ModelPolicy; outside testers on full builds | Scenario E passes on every device tier; the bars hold for two weeks (VOICE-91) |
| M13 Release | Release candidate through TestFlight (15.6); App Store listing, review and release | Release checklist (15.5) complete |

---

