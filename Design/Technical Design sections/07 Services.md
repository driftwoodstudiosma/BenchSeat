## 7. Services

### 7.1 Document layout engine

The preview and the PDF must be identical, and the editor page must show the same content and figures (ENG-03). v1 drew the PDF by hand with Core Text and magic numbers. Out Loud Invoicing uses one layout description for the preview and the PDF, and one DocumentStyle shared with the editor page.

> **TD-08 · One measured layout for the preview and the PDF; a native page for the editor**
>
> **Decision:** DocumentLayoutEngine takes the document content and a TemplateSpec and produces a PageModel: pages, each a list of positioned blocks (text runs, rules, fills, images) with exact frames in points. PDFRendererService draws a PageModel into a PDF with UIGraphicsPDFRenderer, and Preview and every other place a PDF is shown display those rendered bytes. The editor's DocumentPageView does not draw the PageModel. It is a native SwiftUI page that shares DocumentStyle (type, ink, the Stone band), the String Catalog labels, the content order and Domain's Totals with the layout engine, so the two always show the same content and figures. The editor keeps Dynamic Type text and one layout (Description and Amount with a detail line) whichever template is chosen (EDIT-01, golden screens 12 to 14f).
>
> **Why:** Measuring once with the same fonts and widths guarantees that wrapping, pagination and totals match between the preview and the finalized PDF. The editor is an editing surface for a phone, with real text fields and 52 pt targets, and a Letter page scaled down to it would not be usable. Alternatives were weighed: HTML rendered through WebKit gives free layout but makes page numbering, exact measurement and the interactive page hard; SwiftUI ImageRenderer cannot paginate long tables. A small custom engine is the most predictable.

#### Inputs

```swift
struct LayoutInput {
    var kind: DocumentKind
    var number: DocumentNumber?          // nil = provisional "Draft" or preview number
    var provisional: Bool
    var issueDay: CalendarDay            // a calendar day, written by DayWords (DATE-05, DATE-06)
    var dueOrValid: DueLine?             // "Due Mar 16, 2027" / "Due on receipt" / "Valid until"
    var company: CompanySnapshot
    var customer: CustomerBlock          // only non-empty fields
    var sourceEstimate: String?          // "Re: EST-0012"
    var lines: [LineValues]
    var totals: Totals
    var paymentInstructions: String?     // invoices only
    var notes: String?
    var paper: PaperSize                 // letter 612x792, a4 595x842 points
    var locale: Locale                   // labels and formatting
}
```

#### Template specification

Templates are data, not code paths. Fonts are Arimo Regular and Bold, an open-licensed face (SIL Open Font License 1.1, as of the bundled version 1.33; earlier releases were Apache 2.0) close to Helvetica. The two font files are bundled in the app, registered at launch, named in TemplateSpec, and embedded by UIGraphicsPDFRenderer through the attributed strings; the licence notice is shown in Settings › About › Acknowledgements (SET-04). This replaces Helvetica Neue, whose licence for embedding in shared PDFs could not be confirmed (owner decision, December 13). Characters the face lacks fall back to the system's fonts, and the snapshot set includes such names. The values are those in the Styling Guidelines section 10.1: margins 44 pt at the sides, 40 pt top, 36 pt bottom, company name 15 pt Bold, title 22 pt Bold, line text 10.5 pt, small text 9.5 pt, labels 9 pt Bold in normal case with no tracking, band label and total 12 pt Bold, Statement total 26 pt Bold, page number 8 pt; ink #111111, secondary #444444, row hairline #CFCFCF, a 1 pt ink rule under the header and under the table headings, band and Statement block fill #ECEAE6 (Stone) with square corners, and no rule above the totals. These document colors live in a DocumentStyle separate from the app's style tokens, and DocumentPageView (the editor page) uses the same DocumentStyle. A TemplateSpec declares fonts, sizes, colors, margins, the header arrangement (logo left with metadata right, or compact single row; no centered letterhead layout, by product decision), and whether the summary band is shown. Three templates ship: Classic, Compact and Statement (PDF-01). Statement is Classic's spec plus a summary block after the header. Adding a template means adding a TemplateSpec and its snapshot tests.

#### Algorithm

- Measure every text block with NSAttributedString.boundingRect(with:options:[.usesLineFragmentOrigin]) using the template's fonts and the block's width, rounding heights up to whole points.
- The company block prints, only when filled: the name, then up to three lines in a fixed order: the address; phone, email and website (scheme and trailing slash removed) joined by vertical bars; the ID numbers whose number is filled ("Lic. 104-2231"), joined by vertical bars. Empty lines are dropped (PROF-02, PDF-03).
- The document block prints the title in sentence case, the number, the issue date and the DueLine. DueLine.onReceipt renders the String Catalog's "Due on receipt" in the due date's place; Statement's summary block shows it under the amount in place of "by (date)".
- Lay out the header (logo, company block, document block) and the customer block on page one. The total band appends the ISO currency code when the document's currency differs from the region's default currency (MONEY-03). The totals block omits the Subtotal and Tax rows when the document has no tax (EDIT-11).
- Lay out the line table. Each row is description (wrapping in the description column) plus a detail line, with the amount beside the first description line. A row that fits on the current page is never split. A single row taller than a page is split by text lines.
- When a row does not fit, start a new page: draw the continuation header (one 10 pt line: company name at the left; document type and number | job | customer at the right, with a hairline under it; no logo) and repeat the table headings while inside the table (PDF-05).
- Lay out totals, then payment instructions, then notes, keeping the totals block together.
- After all pages are known, add "Page X of Y" footers (PDF-05); the footer holds nothing else.

Text is measured and drawn with the same attributed strings, so measurement cannot disagree with drawing. Emoji, long unbroken words and right-to-left text are part of the snapshot test set.

#### As built in M4

- The engine is `DocumentLayoutEngine().layout(_:template:)` in OutLoudServices/Layout. LayoutInput is plain values (it also carries the term, the logo, the job name, the tax label and rate, the time zone and showsCurrencyCode), so layout runs on any thread. The words come from `Labels`, backed by the package's own String Catalog (PDF-08); the app's catalog does not hold them.
- PageModel holds pages of three kinds of block: text, fill and image. A rule is a thin fill. Every block has a BlockRole (title, lineAmount(3), bandTotal, pageNumber and so on); drawing ignores it, and tests and the thumbnail use it. `PageModel.draw(page:in:)` is the only drawing code.
- The three templates are `TemplateSpec.classic`, `.compact` and `.statement`: a header arrangement (blocks or singleRow), a line table (columns or detailLine) and showsSummaryBlock, over one DocumentStyle. An unknown template ID draws as Classic.
- Header, as on screen 35c: the logo in a fixed 36 pt high area (36 pt wide, or 108 pt for a wide logo), the company name and its lines; at the right the title at 22 pt and Invoice no., Date and Due (or Valid until) as label and value pairs. Items on a company line are joined with vertical bars, and a line that is too long breaks between items, never inside one. Compact's title line reads Invoice INV-0042 at 15 pt.
- Customer and job, as on screen 35c: Billed to (Prepared for on estimates) with the name, address, phone and email, and beside it Job with the job name and Re: EST-0017. A column with nothing in it prints no label. Screens 24c and 28 show an older one-line arrangement; 35c is the one built.
- Line columns widen for long figures, so $999,999,999.99 never wraps into its neighbor. An empty description still takes a row.
- The tax row reads Sales tax (6.625%), and adds on $1,400.00 when only part of the subtotal is taxed (screen 24c, PDF-03).
- The provisional mark (Provisional number, in ochre) is drawn in the space above the header rule, so the preview and the finalized page are the same except for that one block (SEND-01). A draft that cannot be numbered yet prints Draft in the number's place.
- Text taller than a page (a description or notes) is cut at line ends with Core Text and carried over; nothing shorter than a page is ever split. The totals block moves to the next page whole.
- RenderSource(document:profile:plan:provisional:now:calendar:locale:) reads a stored document into a LayoutInput and a TemplateSpec: a draft from the current profile (or from a FinalizePlan), a finished document from what it captured. DocumentRenderer wraps layout, PDF and thumbnail in one call.
- `DocumentStore.read(_:profileDefaults:_:)` runs a closure with the document and the profile on the store's own thread and returns plain values, so pages and thumbnails are never built from models on the main thread.
- Fonts: DocumentFonts registers every font file in the package's Resources once per process. Arimo-Regular.ttf and Arimo-Bold.ttf (version 1.33, from the googlefonts/Arimo repository) are there with their licence, Arimo-OFL.txt, which Settings › About › Acknowledgements must show (SET-04, M8). `Scripts/lint.sh` fails if any of the three is missing, and a test checks that the PDF embeds Arimo and no other face. If the face ever failed to load, pages would fall back to Arial, which has the same letter widths.

### 7.2 PDF rendering

```swift
struct PDFRendererService {
    func render(_ pages: PageModel) -> Data {
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [kCGPDFContextCreator as String: "Out Loud Invoicing"]
        let renderer = UIGraphicsPDFRenderer(bounds: pages.paperRect, format: format)
        return renderer.pdfData { ctx in
            for page in pages.pages {
                ctx.beginPage()
                page.draw(in: ctx.cgContext)        // the only drawing code for document pages
            }
        }
    }
}
```

- Fonts: the template's face (Arimo, bundled; section 7.1) is embedded as a subset by the PDF renderer, so the PDF looks the same on any viewer (PDF-07).
- Colors are fixed per template and never read from the current trait collection, so dark mode cannot affect output.
- The preview renders with provisional: true and the predicted number from `NumberingQueries.nextNumber` (section 4.8); finalize re-runs layout with the real number and renders the stored bytes. The two differ only in the number area (SEND-01).

### 7.3 Thumbnails

> **TD-09 · Stored thumbnails, decoded off the main thread**
>
> **Decision:** At finalize, ThumbnailService renders page one of the PageModel at 2x the row size (116 by 152 points, for a 58 by 76 point thumbnail), so the thumbnail is a true miniature: company header, customer, one row per line, and on finished documents the total band (LIST-03). The paper shadow and the draft dashed outline are drawn by DocumentThumbnailView in SwiftUI, not baked into the image, so they stay crisp and follow the style tokens. The image is stored as a HEIC or JPEG of about 15 KB in thumbnailData. Drafts get the same thumbnail regenerated in the background two seconds after the last change and cached in a local file cache keyed by document ID and modifiedAt (not synced). Rows load thumbnails through ThumbnailCache, which decodes on a background task and keeps an NSCache of decoded images.
>
> **Why:** v1 opened each PDF with PDFKit while drawing the row, which stutters with many documents (LIST-03, PERF-02). Rendering from the PageModel is faster than parsing a PDF.

As built in M4: ThumbnailService draws page one at 116 points wide in the paper's own proportions, at 3x, and stores HEIC (about 15 KB). A draft's is drawn with a paler band. Rows ask `AppModel.thumbnail(for:key:)` in a task after they are drawn; the image is made on the store's thread and kept in an NSCache keyed by the document, its modifiedAt and whether it is a draft. A draft's thumbnail is drawn on demand (a few milliseconds) and kept in memory only: the file cache and the two-second delay above are not built, and are to be added only if profiling in M11 shows a need. PDFPageView (9.6) is built as described and is used by the sample estimate and the stand-in document screen.

### 7.4 Status stamps

StatusStamper (formerly VoidStamper) takes PDF bytes and a stamp, .void, .paid or .draft, and returns new bytes with a large, rotated, semi-transparent VOID (destructive red) or PAID (paid green, same opacity and angle, no date) drawn over each page (PDF-06, PDF-11). The stamp follows the current state: paid invoices get PAID, void ones VOID, everything else none, overdue included (there is no overdue stamp); thumbnails are never stamped. It opens the PDF with PDFKit, draws each page into a new UIGraphicsPDFRenderer context, and draws the stamp on top. The stored bytes are never modified (LIFE-02, PDF-06). Stamped output is produced at share or display time and cached in memory.

As built in M4: StatusStamper reads the pages with Core Graphics (CGPDFDocument) rather than PDFKit, draws each into a new PDF context, so text stays text, and draws the word across the middle at 30 degrees in 22% opacity. Bytes that are not a PDF come back unchanged. `AppModel.pagePDF(for:)` returns the stored bytes, stamped when the invoice is paid or void now, or a draft drawn with its predicted number; nothing is cached yet.

As built for Print (1.55): `ShownPDF.finished(_:)` in OutLoudServices is what Share, Print and the finished document's page all use: the stored bytes, with PAID or VOID by the current state, and an earlier version's bytes untouched (LIFE-09); nil for a draft. A draft never prints (SEND-07); Print Draft and its DRAFT mark were removed in 1.58.

### 7.5 Describe the job: pipeline, capture and storage

Describe the job turns what a user says or types into line items they check before anything is added. The design makes it work on every iPhone and iPad that runs iOS 26, offline, using Apple frameworks only.

The design rests on three choices:

- **Our own reader is the main reader on every device.** Most iPhones in use cannot run Apple Intelligence, so the reader we build is the product. Apple's on-device model is an optional second opinion.
- **No number nobody said.** Every quantity and price on a line must be found in the user's words, whichever reader produced it. Doubtful numbers are marked for the user.
- **Each device gets the best path it supports, with the same screens.** Two speech engines and two readers sit behind one flow, chosen at run time.

**Not verified in code.** Nothing here has been built or measured. API details marked "confirm" must be checked on a device, and every figure marked "estimate" must be measured.

#### Goals and design rules

**Goals**

- Voice works on every device that runs iOS 26, including iPhone 11 and SE 2nd generation.
- Typing always works, with the same reader and the same checks.
- Lines appear within 1 second of Done Talking on every device.
- Nothing the user said is ever lost: not by a crash, a call, a cancel by mistake or a model failure.
- Fully on-device. No audio or text leaves the phone in the App Store build.
- The same words always give the same lines.

**Non-goals for 2.0**

- Filling the customer, address or notes from voice.
- Discount and deposit lines.
- Languages other than English.
- A cloud model, custom adapters for Apple's model, or any third-party speech or language library.
- Spoken commands such as "done".

**Design rules**

| Rule | Meaning |
| --- | --- |
| R1 Our reader first | The basic reader runs on every conversion. Apple's model never runs alone. |
| R2 Numbers must be heard | A quantity or price not found in the words is cleared and the line is marked. |
| R3 Code does the arithmetic | Amounts are always quantity times price computed by our code. |
| R4 Never invent, never divide | No reader may create a price or turn a total into a rate. |
| R5 Silent fallback | When a better path is unavailable, use the next one and say nothing on the working screens. Reasons appear only in Settings. |
| R6 The user decides | Nothing reaches the document until Add n lines. |
| R7 Measured, not assumed | A path is used only where it meets the bars in section 14.3 on real descriptions. |

#### Device tiers: what every device gets

Every device gets voice, the full flow and the same screens. Only the engine behind each step differs, and the app picks it at run time from capability checks, never from a list of model names.

| Tier | Typical devices | Speech engine | Reader | Second opinion |
| --- | --- | --- | --- | --- |
| T1 Older hardware | iPhone 11, 11 Pro, 11 Pro Max, SE 2nd generation, older iPads | DictationTranscriber | Basic reader | None |
| T2 Newer speech, no Apple Intelligence | iPhone 12 to 15 (non-Pro), SE 3rd generation, many iPads | SpeechTranscriber | Basic reader | None |
| T3 Apple Intelligence capable but not usable | iPhone 15 Pro and later with it off, downloading, short of storage, or with mismatched device and Siri languages | SpeechTranscriber | Basic reader | None, silently |
| T4 Apple Intelligence ready | iPhone 15 Pro and later, recent iPads | SpeechTranscriber | Basic reader | Apple model, where it passes section 14.3 for that iOS version |
| T0 No microphone access | Any device with access denied or restricted | None | Basic reader on typed text | As its tier allows |

Device lists are indicative. Apple does not publish which devices support SpeechTranscriber and recommends a run-time check with a fallback ([Apple forum](https://developer.apple.com/forums/thread/802863)). Developers report it unavailable on the iPhone 11 family and SE 2nd generation ([Apple forum](https://developer.apple.com/forums/thread/807739)), and Apple directs older hardware to DictationTranscriber ([Apple forum](https://developer.apple.com/forums/thread/801197)).

**How each limitation is solved**

| Limitation | Affects | Solution |
| --- | --- | --- |
| SpeechTranscriber unavailable | T1 | Use DictationTranscriber, which Apple documents as compatible with older devices. Same screen, no message. |
| No Apple Intelligence | T1, T2 | The basic reader is the main reader and must meet the launch bars alone (sections 4.9 and 14.3). |
| Apple Intelligence off or not ready | T3 | Same as T2. No prompt to turn it on; the state shows in Settings › Describe the job. |
| Apple model changes with iOS | T4 | A per-iOS-version allow switch in code; the model is used only where measured better (section 7.5). |
| Speech model not yet downloaded | All | Download starts when the editor first opens; typing works meanwhile (section 7.5). |
| Offline | All | Every step runs on-device. Only the first speech model download needs a connection. |
| Low memory or thermal pressure | Mostly T1, T2 | The basic reader is small and fast; the second opinion is skipped under pressure (section 7.5). |
| Small screens and largest text | SE models | Layout rules in section 9.8. |
| Microphone denied or restricted | T0 | The sheet opens in typing mode with a link to Settings. |
| Speech the recognizer handles badly | Any | After two rounds with nothing usable, suggest Type Instead once (section 9.8). |

**Capability check**

```swift
enum SpeechEngine { case transcriber, dictation, none }
enum SecondOpinion { case appleModel, none }

struct VoiceCapabilities {
    var speech: SpeechEngine
    var secondOpinion: SecondOpinion

    static func current(locale: Locale) async -> VoiceCapabilities {
        let speech: SpeechEngine
        if AVAudioApplication.shared.recordPermission == .denied {
            speech = .none
        } else if SpeechTranscriber.isAvailable,
                  await SpeechTranscriber.supportedLocale(equivalentTo: locale) != nil {
            speech = .transcriber
        } else if await DictationTranscriber.supportedLocale(equivalentTo: locale) != nil {
            speech = .dictation
        } else {
            speech = .none
        }
        let model: SecondOpinion =
            (SystemLanguageModel.default.availability == .available
             && ModelPolicy.allowedOnThisOS) ? .appleModel : .none
        return VoiceCapabilities(speech: speech, secondOpinion: model)
    }
}
```

The check runs each time the sheet opens and again before each conversion, because availability can change while the sheet is open. Exact method names are to be confirmed against the iOS 26 and iOS 27 SDKs.

#### Architecture

A description passes through six steps. Steps 2, 4 and 5 are our code and identical on every device, which is what makes results predictable and testable.

1. **Hear.** Speech becomes words on-device (section 7.5). Typed text skips this step.
2. **Tidy.** Number forms, money words, trade words, corrections and filler are normalized, keeping a map back to the original words (section 4.9).
3. **Read.** The basic reader turns the tidied words into staged lines (section 4.9). On T4 devices the Apple model also reads them, in the background (section 7.5).
4. **Verify.** Every number is checked against the words, the readers are compared and totals are checked (section 4.10).
5. **Check the Lines.** The user sees, fixes and chooses lines (section 9.8).
6. **Add.** Checked lines are appended to the draft with Undo, as in VOICE-14 and VOICE-19.

**Modules**

| Module | Package | Responsibility |
| --- | --- | --- |
| SpeechCaptureService | OutLoudServices | Engine choice, audio session, asset download, live and final words, stop reasons |
| TranscriptStore | OutLoudServices | Device-only working file for the words; crash recovery |
| TextTidier | OutLoudDomain | NumberReader, money words, TradeWords, corrections, filler; token map |
| LineReader (protocol) | OutLoudDomain | `read(_ tidy: TidyText) -> [StagedLine]` |
| MoneyAnchoredReader | OutLoudDomain | Yardstick labeller: rules only. Used to score the trained reader, in round V0 and as an emergency fallback; not a release candidate |
| TaggedReader | OutLoudServices | The basic reader: trained word tagger plus the same LineBuilder |
| LineBuilder | OutLoudDomain | Assembles lines from labelled tokens; category and description rules |
| ModelReader | OutLoudServices | Apple model through guided generation |
| LineVerifier | OutLoudDomain | Heard check, reader comparison, total check, flags |
| VoiceModel | App | Sheet state, rounds, timers, Undo snapshot |
| VoiceSheet, CheckLinesView | App | SwiftUI screens |

Everything in OutLoudDomain is pure Swift value code with no framework imports, so it runs in unit tests on a Mac without a device.

#### Speech capture

SpeechCaptureService runs the iOS 26 SpeechAnalyzer with one of two transcriber modules, chosen by the capability check in section 7.5. Both stream words on-device from AVAudioEngine microphone buffers.

**Engines**

|  | SpeechTranscriber | DictationTranscriber |
| --- | --- | --- |
| Used on | T2, T3, T4 | T1, and any device where SpeechTranscriber reports unavailable for the locale |
| Strength | Apple's newer long-form model | Runs on older hardware; same models as system dictation |
| Vocabulary hints | Not documented; developers report no effect | Documented through AnalysisContext.contextualStrings |
| Live words | Volatile and final results | Volatile and final results (confirm options) |

Both publish the same `CaptureEvent` stream to VoiceModel (`.volatile(text)`, `.final(text, tokens)`, `.level(Float)`, `.stopped(StopReason)`), so nothing above this service knows which engine ran.

Whether newer phones should also use DictationTranscriber, to gain vocabulary hints, is decided by measurement in the first voice round: both engines transcribe the same trade-word recordings and the better one per tier is kept.

**Assets**

- The speech model is a system asset fetched through AssetInventory. The app requests it the first time an editor opens, not when the button is tapped.
- While it downloads, the sheet shows Getting voice ready with progress, and Type Instead works.
- Offline or out of storage: one line stating the reason, with Type Instead. The request is retried the next time the editor opens.
- Locale: the device's English region through `supportedLocale(equivalentTo:)`. Supported at launch: en-US, en-CA, en-GB, en-AU, en-IN. Any other language opens typing.

**Audio session**

- Category `.record`, activated when listening starts and deactivated as soon as it stops, with other audio notified to resume.
- Mode: `.measurement` and voice processing on the input node are both tested against the noise recordings; the better one per engine is kept. This is not assumed.
- Input: whatever route iOS has selected, including AirPods, wired headsets and CarPlay.
- On a route change, capture restarts on the new input and keeps every word. If it cannot restart, it stops with `.microphoneTaken`.
- A light haptic marks start and stop. No sounds.

**Stop reasons**

`done`, `timeLimit` (3 minutes per round, countdown from 2:30), `call`, `background`, `microphoneTaken`, `failed`. Every reason except `done` opens Check the Lines with the words so far and a one-line note, as VOICE-02 defines.

**Signal checks**

- **Silence:** SpeechDetector (or the level meter if unavailable) reports no speech for 10 seconds. The screen shows Didn't catch anything yet and keeps listening.
- **Too noisy or too quiet:** the input level stays outside a usable band for 5 seconds. The screen shows Hard to hear you. Move the phone closer, or type instead.
- **Nothing at Done Talking:** Didn't catch anything, with Try Again and Type Instead. Check the Lines never opens empty.

**Confidence**

The transcriber is asked for per-run confidence where the engine offers it (confirm the attribute option on each engine). Confidence is stored on each TidyToken and used only by the verifier, to mark doubtful numbers. If an engine offers none, the sound-alike rule in section 4.10 still applies.

**Saving words while listening**

Every 3 seconds, and on every final result, the words so far are written to TranscriptStore (section 7.5). Audio is never written anywhere.

#### Apple model as a checked second opinion

On T4 devices, ModelReader also reads the description with Apple's on-device model through guided generation. Its lines are shown only if they pass every check in section 4.10 and the model is allowed for the running iOS version.

**Why it is not the main reader**

- It is unavailable on most devices.
- It changes with each iOS release, and it cannot be tuned: Apple has ended custom adapters from OS 27 ([Apple forum](https://developer.apple.com/forums/thread/831314)).
- Its safety filter can refuse ordinary job descriptions.
- Whether it reads better than our reader has never been measured.

**Flow**

1. At Done Talking, the basic reader's lines open Check the Lines at once.
2. If `VoiceCapabilities.secondOpinion == .appleModel`, ModelReader starts with a 5-second limit.
3. Its lines go through LineVerifier. Lines with a number that was not heard are corrected from the basic reader or cleared.
4. If the verified model lines differ from the basic lines, and the user has not yet touched Check the Lines, the list is replaced in one step with a quiet Lines updated note.
5. On timeout, refusal, error, memory or thermal pressure, or once the user has interacted, the result is dropped silently.

**Schema and session**

The model is asked for a typed result through guided generation, never free text:

```swift
@Generable struct GenItems { var items: [GenItem] }

@Generable struct GenItem {
    var description: String
    var category: GenCategory     // labor, materials, other
    var unit: GenUnit             // hours, days, each, feet, squareFeet, flat
    var quantity: Decimal?        // a number, never text; nil when not said
    var price: Decimal?           // a number, never text; nil when not said
}
```

The M1 spike read the SDK: the macro is @Generable with @Guide, and Decimal is allowed directly (section 18.3). Around that schema:

- **Input is the tidied text**, so the model sees `225`, not `two twenty five`, and no profanity.
- **Guardrails:** use the setting intended for transforming the user's own text if the SDK offers it (confirm), and treat `guardrailViolation` as a silent drop.
- **Determinism:** the most deterministic sampling option, a fresh session per conversion, no shared history.
- **Budget:** the context limit is read from the system at run time. Reports give about 4,096 tokens on iOS 26 and more on some iOS 27 hardware ([write-up](https://deployedwork.com/writing/apple-foundation-models-primer)). Instructions and examples are held under 800 tokens (estimate). If the text will not fit, it is split at the basic reader's charge boundaries and converted in pieces.
- **Prewarm** when the sheet opens (VOICE-16).

**Per-iOS policy**

```swift
enum ModelPolicy {
    /// Set from test-set results for each iOS version. Not a user setting.
    static let allowed: [OperatingSystemVersion: Bool] = [/* 26.x: ..., 27.x: ... */]
    static var allowedOnThisOS: Bool { /* lookup; unknown versions default to false */ }
}
```

An iOS version the app has not been tested on defaults to off, so a model change in a new iOS release cannot make results worse before it is measured.

#### Data, storage and privacy

No audio is stored, and the user's words never leave the device in the App Store build. The words are kept in a device-only file, not in the synced document.

**What is stored where**

| Data | Where | Lifetime | Synced |
| --- | --- | --- | --- |
| Audio | Memory buffers only | While listening | No |
| Words (raw and tidied), staged lines and checks | TranscriptStore: one file per draft in Application Support, complete file protection, excluded from backup | Until lines are added and the Undo message ends, or the user discards | No |
| Undo snapshot | Memory | About 5 seconds after Add n lines | No |
| Added lines, with the from-description marker | The draft, as today | With the document | Yes |
| Tagger model, TradeWords, profanity list | App bundle | App version | Not applicable |

The words are never a property of Document: a synced draft could carry them to the user's other devices (PRIV-03).

**TranscriptStore**

- Written every 3 seconds while listening and on every state change in checking.
- Read when a draft opens. If a file exists, the editor offers Pick up where you left off.
- Deleted when lines are added and Undo expires, on Discard, when the draft is deleted or finalized, and for any file older than 7 days.
- If the draft is finalized or deleted on another device while the sheet is open, the staged lines stay on screen with a note, and can be added to a new document.

**Logging**

Words and line text are never logged. Logs carry counts, durations, engine, reader and error kinds only, with `OSLog` privacy set to private for anything else. A unit test fails the build if TidyText or StagedLine text reaches the logger.

**Permissions and disclosures**

- Microphone purpose text: Out Loud Invoicing listens only while you describe a job, to turn what you say into line items. Audio isn't saved or sent anywhere.
- Whether the on-device engines also trigger the speech recognition permission prompt is to be confirmed on a clean device on each tier. If they do, its text matches.
- App Store privacy label: no data collected. The microphone purpose text is in Info.plist; the privacy manifest lists required-reason APIs only (section 15.3).

**TestFlight-only sharing**

Send This Description appears at the bottom of Check the Lines in TestFlight builds only and is compiled out of the App Store build. Each tap is an explicit choice: it opens a mail composer (or the share sheet when Mail is not set up) addressed to the team's mailbox, which the owner names before round V0, with the words, the lines the reader produced, the lines after the tester's changes, the engine, the reader, its version and the device model. Nothing is sent automatically.

#### Failure handling

Every failure keeps the user's words and leaves a way forward. Messages appear only when the user must do something.

| Situation | What the app does | What the user sees |
| --- | --- | --- |
| Microphone denied or restricted | Opens in typing | Text box, with a link to Settings |
| SpeechTranscriber unavailable | Uses DictationTranscriber | Nothing |
| Both engines unavailable for the language | Opens in typing | This language isn't supported for voice yet. You can type instead. |
| Speech model downloading | Waits; typing available | Getting voice ready, with progress |
| Download failed, offline or no storage | Retries next time | One line with the reason, and Type Instead |
| Silence for 10 seconds | Keeps listening | Didn't catch anything yet |
| Level unusable for 5 seconds | Keeps listening | Hard to hear you. Move the phone closer, or type instead. |
| Done Talking with no words | Stays on the sheet | Didn't catch anything, with Try Again and Type Instead |
| Call, background, microphone taken | Stops; keeps words | Check the Lines with the VOICE-02 note and Talk more |
| Route change (AirPods removed) | Restarts capture on the new input | Nothing, unless restart fails |
| 3-minute limit | Stops at 3:00 | Countdown from 2:30, then Check the Lines |
| App killed or crashed | Words restored from TranscriptStore | Pick up where you left off |
| Tagger fails to load or returns nothing usable | Uses the yardstick labeller | Nothing |
| Basic reader finds no charges | No lines staged | The words pinned in the editor as a reference card (VOICE-15) |
| Apple model off, downloading, ineligible, not allowed for this iOS | Second opinion skipped | Nothing; the state is in Settings |
| Apple model timeout, refusal, context overflow or error | Result dropped | Nothing |
| Low memory or serious thermal state | Second opinion skipped | Nothing |
| Number not heard | Value cleared | Red missing-value detail; line unchecked |
| Doubtful number | Flagged | Check this number in ochre |
| Spoken total differs from the lines | Noted | You said the total was X. These lines add to Y. |
| Draft finalized or deleted elsewhere | Staged lines kept on screen | A note, with the option to add them to a new document |
| Cancel or swipe-down with lines staged | Asks once | Discard n lines? |

These replace the model error messages of the earlier design ("That's a lot at once", "Try rewording"), which ask the user to work around a limitation they did not cause.

### 7.6 Logo processing

LogoCropperView presents the chosen image in a fixed frame (square, or 3:1 wide), initially aspect-fitted inside it; Fit restores that state. The user pans and pinches; the view tracks a normalized crop rectangle. For VoiceOver the image is an accessibilityAdjustableAction element (increment and decrement zoom) with accessibilityActions to move it, so no gesture is required (PROF-04). Importers accept .jpeg, .png, .heic and .pdf; a PDF's first page is rendered with PDFKit to an image at 1000 px on its long side before cropping; anything else fails with ERR-04. LogoProcessor then:

- Loads the original through Core Transferable from PhotosPicker or a file importer, using CGImageSource to downsample very large images without loading full resolution into memory.
- Crops to the selected rectangle and scales so the long side is at most 1000 pixels. Areas of the frame not covered by the image are transparent; if any exist, the result is encoded as PNG.
- Encodes as PNG when the source has an alpha channel, otherwise JPEG starting at quality 0.85 and stepping down until the result is under 300 KB (PROF-04).
- Stores the bytes and shape in CompanyProfile. Templates draw the logo at a fixed height of 36 pt, so its width follows the shape (36 pt Square, 108 pt Wide); the company block is always drawn beside it (PROF-04). Finalized documents keep their own copy inside companySnapshotData, so a later logo change never affects them (PROF-05).

As built in M8: the cropper is `LogoCropView`, a full-screen cover that is dark by its own environment, not by a preferred color scheme (which would stay on Settings after it closes). It tracks a `LogoPlacement` (zoom, and the offset of the image's middle as fractions of the frame) in place of a crop rectangle; `LogoPlacement.imageRect(imageSize:in:)` is the one rule both the cropper (in points) and `LogoProcessor.cropped` (in pixels) draw with, so the saved file is what the frame showed. Zoom runs from 0.5 to 6 and a quarter of the frame always stays over the image. `LogoProcessor.load` reads JPEG, PNG and HEIC through CGImageSource at no more than 2000 pixels and draws a PDF's first page with Core Graphics (not PDFKit) at 1000 pixels; anything else throws `unreadable` (ERR-04). The file importer allows any image type and PDF, so an SVG can be chosen and gets the ERR-04 message instead of being greyed out. The result is JPEG only when the image covers the whole frame and has no alpha; if a file is still over 300 KB at the lowest quality, or as PNG, the pixel size steps down by a fifth until it fits. A picture more than twice as wide as it is tall opens in the Wide frame. Change Logo is a menu: Photos and Files under Choose New Logo, then Remove Logo. The editor page now draws the logo above the company name, 36 pt high.

### 7.7 Address completion

AddressCompleter wraps MKLocalSearchCompleter with resultTypes = .address and a region biased to the device's current region (no location permission is requested). Suggestions appear under the Address field as the user types; choosing one resolves it with MKLocalSearch and fills the formatted address (EDIT-05). Free text is always accepted. Before Apple's results, AddressCompleter lists distinct address values from non-deleted documents that contain the typed text (case- and accent-insensitive, the same matching as search), most recently modified first, at most three. If MKLocalSearchCompleter fails or there is no network, only these local matches show and the failure is not surfaced.

Company (PROF-02, December 18): `CompanyProfileView` keeps its own `AddressCompleter` and lists only Apple's suggestions, as rows in the contact section under the Address field while it has focus; choosing one fills the field and clears the list. The company phone uses the page's `PhoneField` (UIKit, reshaped on every key) with `PhoneFormatter` for the device region, and the contact section's footer shows Check this email from `EmailCheck`. `PhoneFormatter` treats up to six digits past a full North American number as the extension and writes it as ext. 12; it reads its own ext. marker back so typing can continue.

As built in M5: the user's own addresses come from `DocumentStore.addressSuggestions(matching:excluding:)`; AddressCompleter (OutLoudServices) only wraps Apple's completer and starts at three typed characters. Choosing a suggestion fills its title and subtitle as shown ("803 Sorrel Ct, Brindle Falls") and does not call MKLocalSearch, so no second request is made and nothing but what the user saw is filled in. No region is set on the completer; MapKit biases results by itself. The list shows four suggestions at most, so it stays above the keyboard. Bubbles (1.76; owner, December 19; EDIT-05, PROF-02): `AddressSuggestion` carries `isOwn` (from the user's documents, not Apple) and `titleHighlights`, the parts of the title to draw bold as UTF-16 offsets. Apple's come from `MKLocalSearchCompletion.titleHighlightRanges`, kept only where they lie inside the title; an own address is built with `AddressSuggestion.own(street:subtitle:fills:typed:)`, which marks the typed text where the street starts with it, ignoring case, and nothing before typing. `AddressSuggestionList` (app target, DesignSystem; it replaces `AddressSuggestionCard`) draws one bubble per suggestion through the `SuggestionBubble` modifier, which the customer-name suggestions on `EditorPage` share. The model still offers four; `EditorPage` shows three when the editor's height with the keyboard up is less than the Address field plus four bubbles, both scaled with Dynamic Type, so the choice follows the room there is and never the device (ADAPT-05). The editor's Address opens on `.numbersAndPunctuation` while empty, decided when the field appears and when focus leaves it, never while it has the cursor, as on Company. Whether to resolve the full postal address is open (Steps still to do, round 5). Before typing (1.69), `DocumentStore.addressUses(excluding:)` reads the addresses on the user's documents with their customers and dates, and `RecentAddresses.ranked(_:customer:)` (OutLoudDomain) orders them: this customer's last address first, then the others by recent use, three at most. The editor loads them when the empty field takes the cursor; nothing goes to AddressCompleter until something is typed (PRIV-01).

### 7.8 Export

```swift
struct ExportService {
    func export(range: DateInterval, kinds: Set<DocumentKind>) async throws -> URL {
        // 1. Fetch finalized, non-replaced, non-deleted documents whose issue day is in range
        //    (inclusive; the stored calendar day, no time zone), sorted by issue day then number (background context).
        // 2. Write each PDF (void ones stamped VOID and paid ones PAID, PDF-06 and PDF-11) into a temp folder using FileNamer; on a name
        //    collision append " (2)", " (3)" before the extension. Report progress; honor cancellation.
        // 3. Write "<folder name>.csv" with CSVWriter (RFC 4180 quoting, UTF-8 with BOM for Excel),
        //    one row per exported document in the same order.
        // 4. Save to Files: hand the folder to UIDocumentPickerViewController(forExporting:)
        //    (or SwiftUI fileExporter with a directory FileWrapper), so it is written unzipped.
        // 5. Share as zip: zip the folder with NSFileCoordinator(.forUploading), which produces
        //    a .zip of a directory with no third-party code, and pass the zip URL to the share sheet.
        // 6. Delete temp files afterwards, including after cancel or failure; nothing partial is
        //    handed to the picker or share sheet. An empty selection throws .nothingToExport (EXP-01).
        // 7. On completion only (the picker wrote the folder, or the share sheet reports the zip
        //    was shared), set UserDefaults "lastExportDate"; a device setting, never synced (EXP-01).
    }
}
```

CSV columns follow EXP-02 exactly. Dates are ISO 8601 (yyyy-MM-dd); amounts use a dot decimal and no grouping, regardless of the device locale, so spreadsheets read them as numbers.

Export by date range inherits calendar days (DATE-05; December 18): the range is compared with each document's stored issue day, so the same documents are exported whatever the device's time zone. The `DateInterval` in the sketch above becomes a pair of days when export is built (M9). Rates in the CSV use `RateFormatter`'s rule for decimals (4.1).

### 7.9 File naming

FileNamer builds names from the number display (with its version label) and the customer name, never the kind, and uses the number alone when there is no customer. It replaces "&" with "and", keeps Unicode letters (CharacterSet.letters, so accented names survive) and digits, spaces, dots, hyphens and underscores, removes every other character, collapses repeated spaces and trims to 80 characters (SEND-05). Example: INV-0042 v2 OBrien and Sons.pdf.

As built in M6: FileNamer is in OutLoudDomain (`FileNamer.pdfName(number:customer:)`), because it is a pure rule. The file is written to `tmp/Shared PDFs/<a new folder per share>/<name>`, so two shares of the same document never collide and the name the recipient sees is exactly FileNamer's.

---

