## 20. Performance

| ID | Measure | Target on an iPhone 13-class device |
| --- | --- | --- |
| PERF-01 | Cold launch to an interactive document list, 1,000 documents | Under 1.5 seconds |
| PERF-02 | List scrolling, 1,000 documents | Steady 60 frames per second, no file work on the main thread |
| PERF-03 | Search update per keystroke, 5,000 documents, including line descriptions and notes | Under 100 ms |
| PERF-04 | Typing in any field | No visible lag; no store save per keystroke |
| PERF-05 | Preview of a three-page document | Under 1 second |
| PERF-06 | Describe the job: first lines on Check the Lines after Done Talking, on the slowest supported device (VOICE-16) | Under 1 second; an Apple model second opinion within about 5 seconds or not at all |
| PERF-07 | Storage for 1,000 finalized one-page documents | Under 300 MB including PDFs and thumbnails |
| PERF-08 | Editor scrolling, one document with 200 lines | Steady 60 frames per second |
| PERF-09 | Preview of a 10-page document | Under 2 seconds |
| PERF-10 | Finalize of a 10-page document, PDF and thumbnail | Under 3 seconds |

All performance targets are Must and are measured with Instruments on a release build. There is no limit on the number of lines in a document.

---

