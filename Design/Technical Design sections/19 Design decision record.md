## 19. Design decision record

| ID | Decision |
| --- | --- |
| TD-01 | Local Swift packages enforce the four layers |
| TD-02 | Decimal money with explicit half-up rounding; currency carried with every amount |
| TD-03 | Numbers allocated at finalize from the local store, as the first unused number at or above Next Number; cross-device duplicates detected, never auto-fixed (reworded December 18) |
| TD-04 | SwiftData with CloudKit private database mirroring |
| TD-05 | Company profile as a fixed-key singleton merged on launch and remote change |
| TD-06 | Denormalized, case- and accent-folded search field |
| TD-07 | Sync on by default; one-time iCloud choice; mode switchable in place without restart |
| TD-08 | One measured layout (PageModel) for the preview and the PDF; the editor page is native SwiftUI sharing DocumentStyle, labels and totals |
| TD-09 | Stored thumbnails decoded off the main thread with a memory cache |
| TD-10 | NavigationSplitView with a single Router for all navigation |
| TD-11 | New and existing lines use the one LineSheet over the page; Add Line Item adds an empty row (held outside the content until it has something in it) and opens the sheet on it; no Done, Cancel or Add Line (revised December 16; earlier a full-height NewLineSheet) |
| TD-12 | The app's own basic reader runs on every device and every conversion, and drives the live tray; the Apple model is only a checked second opinion (4.9, 7.5) |
| TD-13 | The basic reader is a trained word tagger (Create ML, NLModel) with our own number reader and line builder; a rule labeller is kept as yardstick and emergency fallback only (4.9, 14.3) |
| TD-14 | Every number on a line must be found in the words; our code does the arithmetic; doubtful numbers are flagged (4.10) |
| TD-15 | The words of a description live in a device-only TranscriptStore, never in the synced document (7.5) |
| TD-16 | Two speech engines behind one service: SpeechTranscriber where available, DictationTranscriber on older hardware (7.5) |
| TD-17 | Labor or Time is a synced display word over one stored category (LineCategory.labor); PDFs take the word at finalize (9.9) |
