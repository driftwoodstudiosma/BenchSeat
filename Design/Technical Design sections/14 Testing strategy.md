## 14. Testing strategy

### 14.1 Test pyramid

| Level | Tool | Scope | Runs |
| --- | --- | --- | --- |
| Unit | Swift Testing | Domain (all), Persistence store operations on in-memory containers, layout engine measurements, cleaners, file naming, CSV | Every change |
| Snapshot | XCTest with custom image comparison | PDF templates (one-page, multi-page, long words, emoji, every optional field on and off, grayscale), list rows, status lines | Every change |
| UI | XCTest UI tests | Acceptance scenarios A to D, F, G, I and J with -seedFixtures and an in-memory store (E, voice, and H, sync, are run by hand on devices) | Every change on main |
| Performance | XCTest metrics | Launch, list scroll, search with 5,000 documents (lines and notes included), preview render, 200-line editor scroll, 10-page preview and finalize (PERF-08 to PERF-10) | Nightly |
| Device | Manual matrix | Sync (scenario H), voice on eligible and ineligible devices, iPhone Duo poses (folded, open held wide, open held tall, half folded, Split View), accessibility | Before each TestFlight |

### 14.2 Key unit test suites

- MoneyTests: rounding at half cents, 1 × 1.005 twice equals 2.02, zero prices, large values at the 9-digit limit, currencies with zero minor units.
- TaxTests: base 500.00 at 6.625% equals 33.13; mixed taxable lines; tax disabled; rate change on draft but not finalized.
- DecimalInputTests: en_US and es_MX inputs, pasted currency strings, negatives rejected, trailing separators.
- StateMachineTests: every row of the transition table, every disallowed transition, confirmation flags.
- NumberingTests (rewritten December 18): the first unused number (an empty set, a run of used numbers, a start inside a run, a start above everything, another prefix's numbers not counted), parsing (leading zeros, 7 and 8 digits, a longer saved value, digits in other scripts, pasted text), the prefix rules and the typed filter, the default estimate prefix, padding past 9999. NumberingSheetTests: unchanged values, the lower-than note, skips with its count and singular, a used number with its next free number, a changed prefix with an unchanged number, an unchanged invalid field that does not block the other.
- Persistence, numbering: DocumentStoreTests (finalize skips used numbers, a new prefix from 1, void, replaced and deleted numbers still used, draft-conversion undo both ways, the purge and Delete Now retiring a number, a version draft retiring nothing, resetTestData, the same number under two prefixes not a duplicate); ProfileEditingTests (the one save, a used number refused with nothing written, a number taken meanwhile, prefixes, the other type's past prefix, an old value that does not block, term and prefix, the Estimate or Quote choice numbers); ProfileAndSearchTests (merge by the later edit, the same winner from both sides); SchemaTests' field list.
- UI, numbering: SettingsTests `testNumbering`, `testNumberingCancelAndBack`, `testNumberingPrefix` and `testNumberingSaysQuotes`; LifecycleTests `testInvoiceFromADraftEstimate` expects EST-0019 again after Undo. Services: the page snapshot `classic-longest-number` (two pages, `ABCDEF-9999999 v12`) and a file-name check with the same number.
- App-wide edge cases (December 18). Domain: DateTests (the suite Calendar days (D1, D4): ordering and the stored number, adding and counting days, conversion in a named calendar, a Buddhist or Japanese calendar still giving a Gregorian day, written dates; the due day staying January 2 from New York to Los Angeles and London; today as the device's day), DecimalInputTests (misplaced grouping, grouping that groups, comma-decimal regions, digits in other scripts), TaxTests (on with no rate), FinalizePromptTests (the device-date note), SourceTaxTests, TextRulesTests (the limits, characters not bytes, one-line and block clean-up, the three-decimal rate). Persistence: EdgeCaseTests (search by words, phone digits, number forms and totals; Undo refused after another change and for a document that is gone; a failed finalize leaving the picked date; clean-up and limits on a draft and on the profile; the tax label; tax on with no rate; the store written before December 18; the owed sort by day; a status dated by the device's day; Paid On with Undo; the newest issued document; an invoice's tax against its estimate's; a newer estimate version; changed business details) and ScaleTests (search and customer suggestions at 5,000 documents). Services: RoundCTests (other scripts, unbroken runs, the stamps on both pages on Letter and A4, the largest peso total), the diagnostics report with no store (LogoAndDiagnosticsTests), and the page snapshots `classic-three-decimal-rate`, `compact-three-decimal-rate`, `classic-buddhist-calendar`, `classic-other-scripts`, `classic-largest-pesos` and `compact-largest-pesos` (the Round C results are in Steps still to do, Round 32). UI: LifecycleTests `testPaidOnChangesThePaidDayWithUndo`, `testFinishedDocumentWithoutItsPDF`, `testEditorClosesWhenItsDraftIsDeleted` and `testStoreThatDidNotOpenThenTryAgain`; SettingsTests `testTaxOnWithNoRateAddsNoTax`, `testInvoiceTaxAgainstItsEstimate` and `testBackFromSalesTaxKeepsTheTypedRate`. Not automated: the editor closing after a finalize elsewhere, That Undo is no longer available. on screen, the background task, the shared-folder clean-up, the log line, the out-of-space message, and the Undo message's time with assistive technology (Steps still to do, Round 32).
- StatusCalculatorTests: due today, due yesterday, due on receipt, expired estimates, accepted and declined estimates past valid-until stay accepted or declined, time zone boundaries.
- TextTidierTests, NumberReaderTests, LineBuilderTests and LineVerifierTests: parameterized tables covering every number form, marker, correction and check in sections 4.9 and 4.10. Reader scoring on the real set is in section 14.3.
- LineVerifierTests also cover hostile reader output: NaN, negatives, out-of-range numbers, empty descriptions, flat items with quantities, and numbers not present in the words.
- ProfileMergeTests and DuplicateNumberDetectorTests on in-memory containers.

### 14.3 Describe the job: test sets, quality bars and training

A path ships only where it meets these bars on real descriptions. Generated examples are never used to grade.

**Test sets**

| Set | Contents | Used for |
| --- | --- | --- |
| Real text set | At least 200 real descriptions as the recognizer wrote them, each with the correct lines written by hand. Never used for training. Refreshed each round. | Grading every reader |
| Real audio set | The same descriptions recorded in three conditions: quiet room, vehicle, job site with tools running | Grading speech and the whole chain |
| Rule fixtures | Every row of the NumberReader, TradeWords, marker and LineBuilder tables, plus the VOICE-07 and VOICE-12 acceptance phrases | Unit tests |
| Generated set | section 14.3 | Training the tagger only |
| Synthetic audio | Generated voices mixed with recorded job-site noise | A wider, cheaper regression check; not a bar |

**Bars (proposed starting points)**

| Measure | Bar |
| --- | --- |
| Lines exactly right (description sensible, category, unit, quantity, price) | 85% or more of lines, for whichever reader ships on a tier |
| Quantities and prices right where present | 97% or more |
| Invented or divided prices | 0 |
| Wrong number shown without a mark | Fewer than 1 in 100 lines |
| Words right, quiet room / job site | 95% / 85% |
| Numbers right, quiet room / job site | 98% / 92% |
| Done Talking to lines on screen | Under 1 second on the slowest tier (iPhone 11) |
| Words lost in any failure path | 0 |

**Automated tests**

- **Unit:** TextTidier, NumberReader, MoneyAnchoredReader, LineBuilder and LineVerifier run on a Mac with no device, on every build.
- **Reader scoring:** a test target runs the yardstick labeller, the trained reader and (on a T4 device) the Apple model over the real text set and prints the bars. A build whose score drops does not go out.
- **Audio chain:** the real audio set is fed as files through each speech engine, then the tidy step and reader, and scored end to end. Run on one device per tier before each TestFlight round.
- **Determinism:** the same words converted 20 times must give identical lines.
- **Privacy:** the logging test in section 7.5.

**Device and iOS matrix**

| Tier | Test device | iOS |
| --- | --- | --- |
| T1 | iPhone 11 or SE 2nd generation | 26 and 27 |
| T2 | iPhone 13 or 14 | 26 and 27 |
| T3 | iPhone 15 Pro or later with Apple Intelligence off, and again while downloading | 26 and 27 |
| T4 | iPhone 15 Pro or later with Apple Intelligence on | 26 and 27 |
| iPad | One without and one with Apple Intelligence | 26 and 27 |

The T4 rows are re-run on each iOS release and beta, because Apple's model changes with the system; the result sets `ModelPolicy.allowed` for that version.

#### Training pipeline for the tagger

The tagger is trained on generated examples and graded only on real ones. Generation and training happen on a Mac; nothing in the shipped app calls a server.

**Loop**

1. **Collect the recognizer's style.** About 50 real transcripts from the first voice build show how each engine writes numbers, money and punctuation. Generated text must look like this, not like typed prose.
2. **Generate, answer first.** Start from correct lines (item, category, unit, quantity, price). Render each set of lines into many spoken versions. Because the lines exist first, every token's label is known and correct.
3. **Tidy with the app's own code.** The generator runs TextTidier, so training tokens match what the app will see.
4. **Train** with Create ML (section 4.9), holding out 10% of generated data for validation.
5. **Grade** on the real text and audio sets against the yardstick labeller and the Apple model (section 14.3).
6. **Ship to TestFlight and harvest misses.** Testers' Send This Description reports show what failed. Each kind of miss becomes a new cell in the grid. Repeat.

**Generation grid**

| Dimension | Values |
| --- | --- |
| Kind of business | Carpentry, electrical, plumbing, painting, landscaping, roofing, HVAC, handyman, cleaning, dog grooming, tutoring, photography, catering, auto detailing, bookkeeping |
| Charges per description | 1, 2 to 3, 4 to 7, 8 to 15 |
| Word order | Quantity-price-item, item-price-quantity, price first, item then "that was", quantity and price in separate sentences, refer-back |
| Number forms | Every row of the NumberReader table |
| Rate or total | Per hour, per day, each, per foot, per square foot, flat, count with a flat total, rate without quantity, quantity without price |
| Speech habits | Filler, restarts, corrections, computed totals, grand totals, ranges, vague amounts, asides |
| Not lines | Tax, discounts, deposits, customer and address, scope remarks, other units |
| Recognizer quirks | No punctuation, wrong sentence breaks, split trade words, sound-alike numbers, dropped small words |

First training run: about 5,000 examples spread evenly over the grid, growing toward 20,000 as misses show gaps. These sizes are starting points, not measured needs.

**File format**

```json
{ "tokens": ["treads","were","62.50","i","needed","4","of them","and","labor","was","6","hours","call it","85","an hour"],
  "labels": ["B-ITEM","O","PRICE","O","O","QTY","BACK","O","B-ITEM","O","QTY","UNIT","O","PRICE","PER"],
  "lines":  [{"description":"Treads","category":"materials","unit":"each","quantity":4,"price":62.5},
             {"description":"Labor","category":"labor","unit":"hours","quantity":6,"price":85}],
  "cell": "carpentry/2-3/item-price-qty/digits/rate/referback" }
```

`lines` is not used by Create ML; it lets the scoring test check that LineBuilder turns the labels back into the intended lines, which catches generator mistakes.

**Collecting the real sets**

The real text and audio sets come from working business owners, not the team (VOICE-83). Before outside testers have Describe the job, 10 to 20 people in different trades and services record voice memos of real jobs outside the app, with written consent; the same descriptions are then re-recorded in the vehicle and job-site conditions. From round V0 on, Send This Description reports add to the text set. The steps, consent wording, labelling and retention are in Design/Describe the job real test set plan.md.

**Known limits**

- Generated text cannot teach how microphones and recognizers fail. The real audio set and tester reports cover that.
- A model can learn the generator's habits. The defences are many phrasings per cell, real misses fed back into the grid, and grading only on real data.
- Tester reports contain real customer details. They are used to write new grid cells and test cases with the names and addresses replaced, and the originals are deleted after 90 days.

### 14.4 Sync testing

Sync is tested manually on two signed devices per Requirements scenario H, plus these cases: creating profiles on two devices before first sync (merge), offline finalize on two devices (duplicate flag), account sign-out, sign-in to the same account and sign-in to a different one, a draft edited on one device while it is finalized offline on another and the same draft finalized offline on both (SYNC-06), a third device joining with 500 documents (download and thumbnails), and deletion propagating to Recently Deleted on the other device. Numbering adds (December 18; the merge rules are built and tested in the store, the two-device runs are M9): Next Number lowered on one device while the other holds an older, higher value (the later edit wins); two devices setting different prefixes offline (the later edit wins and documents keep the prefix they were given); a device without the other's documents going lower into their numbers (duplicates flagged after sync); the same kind and number under two prefixes (not a duplicate); a number retired on one device retired on both; a new install finalizing before its first fetch (see M9 in section 16); and signing out or changing account, where each account has its own profile and retired numbers. Calendar days add one case (December 18): the same invoice on two devices in different time zones shows the same due day on both and turns Overdue by each device's own day.

---

