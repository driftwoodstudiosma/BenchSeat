# Out Loud Invoicing design canvas guide

_How the design canvas is organized and how to change a screen. Moved here unchanged from the handoff note on December 19, 2026. Read it before design or golden screen work; it is not needed for code._

## The design canvas

The canvas (https://claude.ai/artifact/7T9MW4xcC8HCBLGuRUZT7k, titled "Out Loud Invoicing design canvas") is a Claude Design artifact. It holds every screen as an editable board, and the golden PNGs are renders of these boards.

### How it is laid out

- **Top half: exploration history.** Everything above the "Every screen" title at about y = 8,900 is history: early editor options, color directions, color guides, the first golden screens, the Feel board, the thumbnail grid and add-line options. Blue "Moved to Every screen below" stickies mark boards that moved down. Don't treat this area as current.
  - The Feel board (`MoodBoard.dc.html`) and the color tokens board (`S00Tokens.dc.html`) are still used as references.
- **Bottom half: "Every screen".** The current golden screens, one row per section, each with a title sticky at the left and a note sticky after the main screens:

| Row (y) | Section | Screens |
| --- | --- | --- |
| 10,226 | Getting started | 01–04, then 01b, 01c, 01d, 01e, 01f, 02b, 03b |
| 11,320 | Documents list | 05, 05b, 06–09, 05c, 05d, 05e, 08b, 05f, 06b, 05h |
| 12,414 | Creating and editing | 10–18, then 16b, 16c, 12b, 11b, 12c, 14c, 14d, 11c, 14e, 10b, 15b, 14f, 17b |
| 13,508 | Describe the job | 19–23, then 19b, 20b, 20c, 20d, 19c, 20e, 20f, 19d, 19e, 19f, 20g, 20h, 20i, 21b, 21c, 22b |
| 14,602 | Preview and send | 24–26, then 24b, 25b–25g, 24c |
| 15,696 | Finished documents | 27–34, then 33b, 34b, 27b, 28b, 27c, 27d, 31b, 31c, 31d |
| 16,790 | Settings | 35–42, then 37b, 35b–35g, 41b–41e, 39b, 40b, 39c, 35h, 35i, 35j |
| 18,600 | Dark mode and iPad | 43–46, then 46b |

- **Screens with letters sit after the row's note sticky,** in the order they were added. Boards are spaced 470 points apart horizontally, are 844 tall (35 is 1,560; 46 is 1,180 × 820), with a 40-point corner radius.
- **iOS system screens** (26 Share sheet, 41b Save to Files) draw Apple's UI for context only. A blue sticky under each says not to rebuild them.

### Files inside the artifact

- `project/canvas.json` holds the layout: each board's position, size and title, plus the sticky notes. Always read it fresh before adding or moving boards.
- `project/<Name>.dc.html` is one board per screen. Board file names are historical and don't match screen numbers (for example `S15fConfirmRevisionPaid.dc.html` is screen 25f). Use this mapping:

| Screen | Board file | Screen | Board file |
| --- | --- | --- | --- |
| 01 | S01SetupCompany | 24 | S14Preview |
| 02 | S02SetupICloud | 24b | S14bPreviewMenu |
| 03 | S03ListEmpty | 25 | S15FinalizeConfirm |
| 04 | S04SampleEstimate | 25b (retired December 16) | S15bFinalizedSheet |
| 05 | GoldenThumbList | 25c (to redraw, no button on the card) | S15cShareCard |
| 05b (to redraw: Top bubble, no bar Top) | S05bListScrolled | 25d | S15dConfirmNoCustomer |
| 05c | GoldenThumbList2Currencies | 25e | S15eConfirmDatePassed |
| 05d | GoldenThumbList2CurrenciesOpen | 25f | S15fConfirmRevisionPaid |
| 06 | S05ListRowMenu | 26 | S16ShareSheet |
| 07 | S06ListDrafts | 27 | S17EstimateOpen |
| 08 | S07ListSearchEmpty | 27b | S17bEstimateAccepted |
| 09 | S08ListMarkedPaid | 28 | Golden4Invoice |
| 10 | S09NewSheet | 29 | S18InvoiceUnpaidMenu |
| 11 | S10ChooseEstimate | 30 | S19InvoiceOverdue |
| 12 | S11EditorEmpty | 31 | S20InvoicePaid |
| 12b | S11bCustomerSuggestions | 32 | S21InvoiceVoid |
| 13 | S12EditorJobDetails | 33 | S22VoidConfirm |
| 14 | Golden2Editor | 33b | S22bVoidConfirmPaid |
| 14b | S12bEditorDatePicker | 34 | S23PreviousVersions |
| 15 | AddLineB | 34b | S23bPreviousVersionOpen |
| 16 | AddLineB2 | 35 | S26Settings |
| 16b | AddLineOtherFlat | 35b–35g | S26b–S26g (template picker, preview, invoices due, estimates valid, currency, paper size) |
| 16c | AddLineOtherEach | 36 | S27CompanyProfile |
| 17 | Golden3LineSheet | 37, 37b | S28LogoCropper, S28bLogoCropperWide |
| 18 | S13Validation | 38 | S29TaxSettings |
| 19 | Voice1Listening | 39, 39b | S30Numbering, S30bNumberingTooLow |
| 19b | Voice1bListeningLong | 40 | S31ICloud |
| 20 | Voice2Review | 41, 41b–41e | S32Export, S32b–S32e |
| 20b | Voice2bReviewLong | 42 | S33RecentlyDeleted |
| 20c | Voice1cTalkMore | 43 | S34ListDark |
| 20d | Voice2cReviewMore | 44 | S35EditorDark |
| 21 | Voice3Added | 45 | S36InvoiceDark |
| 22 | S24VoiceTyping | 46 | S37IPad |
| 23 | S25VoiceBasicReader | 11b | S10bChooseEstimateInvoiced |
| 12c | S11cEditorNoBusiness | 25g | S15gConfirmNoBusiness |
| 40b | S31bICloudDeviceOnly | 05e | S05eListOwed |
| 08b | S07bListSearchLine | 14c | Golden2bEditorMenu |
| 14d | Golden2cEditorVersionTax | 19c | Voice1dListeningLimit |
| 20e | Voice2dReviewInterrupted | 28b | Golden4bInvoiceShareFailed |
| 46b | S37bIPadVoice | 39c | S30cDuplicateReissue |
| 11c | S10cChooseEstimateDraft | 14e | Golden2dInvoiceFromDraft |
| 27c | S17cEstimateMenu | 01b | S00bSetupTerm |
| 01c | S00cSetupTermQuote | 35h | S26hEstimateOrQuote |
| 35i | S26iTermSwitch | 05f | S05fListQuotes |
| 10b | S09bNewSheetQuotes | 27d | S17dQuoteOpen |
| 15b | AddLineBKeypad | 20f | Voice2eReviewParts |
| 06b | S05gListRowMenuPaid | 31b | S20bInvoicePaidMenu |
| 31c | S20cInvoiceMarkedUnpaid | 31d | S20dReplaceConfirmPaid |
| 01d | S00dSetupTermTwoStep | 01e | S00eSetupTermQuoteTwoStep |
| 01f | S01bSetupCompanyTwoStep | 02b | S02bICloudAskedLater |
| 03b | S03bStoreError | 05h | S05hListDownloading |
| 17b | Golden3bLineSheetTaxable | 24c | S14cPreviewTax |
| 21b | Voice3bNoCharges | 21c | Voice3cPickUp |
| 22b | S24bVoiceMicOff | | |

### How a board is built

- Each board is `<x-dc>` with a `<helmet>` style block, the screen's HTML, and a `data-dc-script` class whose `renderVals()` supplies data for `{{...}}` values and `<sc-for>` loops. Most boards are plain static HTML; list boards and some voice boards use `renderVals`.
- Fonts are the system font. Colors are the Coastal Deep tokens (navy #0B2033, action blue #1B5D8C, tint #E0EAF3, background #EEF2F6).

### How to change a screen

1. Read the board and `canvas.json` with `read_file`, passing `paths`. The owner sometimes edits the canvas by hand, so always start from the current version.
2. Render the board as it is with `tools/canvas/render_board.py` and compare it with the golden PNG. Every check so far has been pixel-identical.
3. Edit, render and look.
4. Publish with `publish_files`, `mode: "patch"`, `base_version` = the version you read. Add new boards to `canvas.json` (position, size, title, and the `order` list).
5. Write the PNG over the golden file in `Golden Screens/` (iPhone, iPad and iPhone Duo, each with Light mode and Dark mode; see its README), and update the docs.

### Shared parts and the screens they touch

Check these before changing any shared part:
- **List header (Owed to you):** 03, 05, 05b, 05c, 05d, 05e, 06–09, 08b, 43, 46.
- **Document row and card:** 05, 05b, 05c, 05d, 05e, 06, 07, 08b, 09, 11, 11b, 34, 42, 43, 46.
- **Editor page and the Add line item button:** 12, 12b, 12c, 13, 14c, 14d, 14, 14b, 18, 21, 22, 44, 46.
- **Line sheet fields, categories and actions:** 15, 16, 16b, 16c, 17, 18, 46.
- **Finalize confirmation:** 25, 25d, 25e, 25f, 25g, 25h (25h to be drawn).
- **Golden Screens folder (reorganized December 13):** moved out of Design to the top level, split into iPhone, iPad and iPhone Duo, each with Light mode and Dark mode. iPhone light is the complete reference set (112 files). iPhone dark (113) is a first pass made by swapping colors. iPad (18 per mode) and iPhone Duo (24 per mode: 16 open and held wide, 6 folded, 2 open and held tall) hold only the screens whose layout differs, composed from the iPhone designs; the folder README lists the rules and the rough spots. All of them are also on the canvas as boards, below the light set: an iPhone dark section in the same layout (boards named `Dark<board>`), then iPad light, iPad dark, iPhone Duo light and iPhone Duo dark (boards named `IPad<board>`, `IPadDark<board>`, `Duo<board>`, `DuoDark<board>`, `DuoFolded<board>`, `DuoFoldedDark<board>`, `DuoTall<board>`, `DuoTallDark<board>`). These boards are generated from the light iPhone boards, so after changing a light board, regenerate its dark and wide-screen boards and pictures.
- **iPhone Duo (December 13):** the docs now follow Apple's two iPhone Duo guides. Build with the iOS 27 SDK or later (PLAT-02). Folded is compact width with the system's side bar; open is regular width both ways; half folded and Split View are covered (ADAPT-01 to ADAPT-03). New ADAPT-05: layout depends only on size classes and safe areas, standard containers only, every toolbar button has a symbol and a title, and the system wins over a picture. The iPhone Duo screens were drawn from Apple's text without its diagrams or a device, with estimated sizes; redraw them from a real build in M10.
- **New Describe the job screens (December 13):** 19d getting voice ready, 19e hard to hear, 19f nothing heard, 20g Check this number, 20h discard question, 20i Send this description (test builds only). Screen 23 is renamed `23 Describe the job - missing value`. Screen 35 (Settings) gained the Voice row and footer, in every device folder. A dark-mode fix made the What you said text readable on screens 20 to 20i.
- **Labor or Time screens (December 13):** every screen that names the first category now reads Labor (line sheets, editors, Check the lines, sales tax, Settings, the Compact template thumbnail, and their dark, iPad and iPhone Duo versions). New: 35j Labor or Time (board S26jLaborOrTime) and 14f Estimate editor with Time chosen (board Golden2eEditorTime). Screen 15 is renamed `15 New line item - labor`. Golden screens stay in Labor; draw Time only on a screen about the setting.
- **Page on screen (December 13):** every screen that shows a PDF now draws a true page: paper proportions, scaled as one piece, fitted to the width up to actual size, centered (SEND-12; it was numbered SEND-11 until Requirements 1.27). Redrawn: 04, 24 to 34b and 45 on iPhone, light and dark, and all iPad and iPhone Duo screens. The editor page is capped at the page's width on wide screens (EDIT-01). In the boards, the page is a 350 by 453 card inside a `data-page-fit` wrapper with a CSS scale; the iPad and iPhone Duo generators rescale it for the pane.
- **Document row cards (fixed December 13):** screens 05, 05c, 05d, 05e, 05f, 08b, 10, 10b and 39c still drew rows as a flat list with dividers; they now use separate white cards with a 6 pt gap, as LIST-02 and Styling Guidelines 4.1 already said. Every screen with document rows now matches.
- **Document look (changed December 13):** PDFs, previews, thumbnails and the editor page are plain black on white in Arimo (first Helvetica Neue, replaced later the same day) with a Stone (#ECEAE6) total band, bold normal-case labels and vertical bars. The blue chambray rule and pale blue band are retired, because the owner felt the old pages looked AI-generated. That open item is closed: Arimo is bundled. The three comparison pages (looks, Plain business with blue, colours) are separate artifacts.
- **PDF page header with the Brindle Falls logo:** 04, 24–33, 45; also the profile on 36 and the cropper on 37 and 37b.
- **Dark mode keeps the document page white,** because it's what the customer receives.


## Golden screens and sample data

- 309 PNGs in `Golden Screens/` (iPhone, iPad and iPhone Duo, each with Light mode and Dark mode; see its README), named `<number> <title>.png`. The names use only letters, digits, spaces, dots and hyphens.
- **Sample business:** Brindle Falls Woodworks, 65 Millrace Ln, Brindle Falls, IA 51734, Lic. 104-2231, (515) 555-0163, hello@brindlefalls.example. All sample names, addresses, phone numbers and websites are invented: Brindle Falls, IA 51734 is not a real town or ZIP code, 555-01xx numbers are reserved for fiction, and .example domains are reserved for examples. Replaced Cedar Line Carpentry and Morgan Ruiz on December 13 because the old address and town could be real. Other customers listed here are first names plus surnames with no addresses; Hollis Property is generic.
- **Sample customers:** Rosa Kettering (INV-0042, $820, Unpaid; v2 at $880 on 34), Pat Lindqvist (INV-0039, $640, Overdue), Dana Whitfield (EST-0018, $4,310, Open; Accepted on 27b), José Ortega (EST-0019 draft, $2,950), Hollis Property (INV-0041, $1,265.50, Paid), Ray Okafor (INV-0040, $1,480, Paid).
