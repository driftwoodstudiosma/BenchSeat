## 17. Requirements traceability

| Requirement area | Primary components |
| --- | --- |
| PLAT | Project setup (section 3), design system (10) |
| LIST | DocumentListView, DocumentRowView, DocumentThumbnailView, ThumbnailCache, DocumentQueries, StatusCalculator |
| NEW | NewDocumentSheet, EstimatePickerView, DocumentStore.convertToInvoice and duplicate, EditorModel (uninserted document) |
| EDIT, LINE | EditorView, EditorModel, DocumentPageView, LineSheet, LineKeyboardBar, LineFields, LineStatusWords, LineDraft.isComplete and nextEmptyField(after:), LineValues.missingFields, LineUnit.choices(for:), SaveScheduler, DecimalInput, AddressCompleter |
| VAL | LineValidator, EditorModel.previewTapped, TextLimit, TextRules |
| MONEY, TAX, DATE | Money, RateFormatter, Totals, TaxSettings, SourceTaxOffer, PaymentTerms, ValidityPeriod, CalendarDay, DayWords, EndDateResolver, StatusCalculator |
| NUM | DocumentNumber, NumberAllocator, PrefixValidator, NumberingSheet, NumberingQueries, DocumentStore.finalize and saveNumbering, DuplicateNumberDetector, NumberingView, NumberingSheetView |
| LIFE | StateMachine, DocumentStore operations (setPaidDay and undoPaidDay among them), IssuedDocumentView, PaidOnSheet, RecentlyDeletedView, PurgeJob |
| SEND | PreviewView, PDFRendererService, FileNamer, share presentation |
| PDF | DocumentLayoutEngine, TemplateSpec, PDFRendererService, StatusStamper |
| VOICE | VoiceSheet, CheckLinesView, VoiceModel, SpeechCaptureService, TranscriptStore, TextTidier, NumberReader, LineBuilder, TaggedReader, MoneyAnchoredReader, ModelReader, ModelPolicy, LineVerifier; build variants (15.6) |
| PROF | ProfileStore, CompanyProfileView, CompanyLetterhead and CompanyPreviewView (DocumentRenderer.letterhead), SocialSecurityNumber, LogoCropperView, LogoProcessor, CompanySnapshot |
| SET | SettingsView, CompanyProfile settings fields, @AppStorage device settings |
| DATA, SYNC | SchemaV1, OutLoudMigrationPlan, StoreFactory, AppModel.setSyncMode, first-launch setup, SyncStatusMonitor, RemoteChangeCoordinator |
| EXP | ExportService, CSVWriter |
| ADAPT | RootView split view, Router, inspector line sheet, @SceneStorage, OutLoudCommands |
| L10N | String Catalog, FormatStyle usage, DecimalInput, Search.fold, per-language TextTidier rules and tagger models |
| A11Y, VIS | Design system components, Palette, contrast tests, accessibility audits |
| PERF | Thumbnails (TD-09), search field (TD-06), SaveScheduler, signposts, performance tests |
| PRIV | Privacy manifest, audio session handling, device-only TranscriptStore, no description text in logs |
| ERR | AppError, ErrorCenter, FailureKind and AppModel.attempt, StoreFailureView, DiagnosticsReport, DocumentStore transactions |
| ENG | Package structure (TD-01), Router (TD-10), test strategy (section 14) |

---

