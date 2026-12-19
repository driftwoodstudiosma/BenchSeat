## 8. Concurrency model

| Context | Isolation | Used for |
| --- | --- | --- |
| Views, view models, Router | @MainActor | All UI state; the main ModelContext for @Query and simple edits |
| DocumentStore | @ModelActor (background) | Finalize, convert, duplicate, newVersion, purge, duplicate detection |
| Layout, rendering, thumbnails | Nonisolated async functions on value types | CPU work off the main thread; inputs and outputs are Sendable |
| SpeechCaptureService | Own actor | Audio engine and analyzer lifetime |
| ModelReader | @MainActor class with async calls and a timeout | Session ownership; model work runs inside the framework |
| TaggedReader | Nonisolated; called off the main actor | NLTagger over a short string; milliseconds |

- Persistent models never cross actors. Code passes PersistentIdentifier between actors and re-fetches on the other side.
- Domain types are Sendable structs and enums, so they move freely between actors.
- Long work checks Task.isCancelled; leaving a screen cancels its tasks (for example, a draft thumbnail render).
- After DocumentStore saves on its background context, the main context picks up changes automatically through the shared container.

---

