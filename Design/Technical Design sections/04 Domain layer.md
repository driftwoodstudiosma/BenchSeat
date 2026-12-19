## 4. Domain layer

The Domain package is the heart of the app. Everything here is a value type, Sendable, deterministic and covered by unit tests. Nothing here knows about storage or screens.

### 4.1 Money

> **TD-02 · Decimal with explicit rounding, currency carried alongside**
>
> **Decision:** All amounts are Foundation Decimal. Rounding uses NSDecimalRound with .plain (half up) at the currency's minor-unit scale. A Money value pairs an amount with a currency code.
>
> **Why:** Binary floating point cannot represent cents exactly (MONEY-01). Keeping the currency with the amount prevents mixing currencies after a settings change (MONEY-03).

```swift
public struct CurrencyCode: Hashable, Codable, Sendable {
    public let identifier: String            // "USD", "MXN"
    public var minorUnits: Int {             // 2 for USD and MXN, 0 for JPY
        // Derived from Locale.Currency / NumberFormatter.maximumFractionDigits
    }
}

public struct Money: Hashable, Codable, Sendable {
    public var amount: Decimal
    public var currency: CurrencyCode

    public func rounded() -> Money {
        var value = amount, result = Decimal()
        NSDecimalRound(&result, &value, currency.minorUnits, .plain)
        return Money(amount: result, currency: currency)
    }
}
```

`RateFormatter.string(_:currency:locale:)` (`TextRules.swift`) writes a unit price that stands beside a quantity: the currency's decimals at least, and as many as were typed, up to three (`DecimalInput.maxFractionDigits`), so 100 ft × $0.125 reads beside the $12.50 it multiplies out to (EDIT-07, PDF-04; December 18). The editor's line detail and per forms (`EditorModel`) and the layout engine's (`DocumentLayoutEngine`) both call it, so the page and the PDF agree (TD-08). Amounts and totals keep the currency's decimals. Check the Lines and the CSV use it when they exist. A zero-decimal currency accepts no decimals, as before.

Known limit, recorded December 18 (App-wide edge cases, case M8): `minorUnits` is read from iOS on each run. If iOS changes the number of decimals a currency has, drafts in that currency round differently from then on; finished documents keep their stored amounts and PDF. The risk is low. Consider storing the decimals with each document at the next model change.

### 4.2 Lines

```swift
public enum LineCategory: String, Codable, CaseIterable, Sendable { case labor, materials, other }

public enum LineUnit: String, Codable, CaseIterable, Sendable {
    case hours, days, each, feet, squareFeet, flat
    public var usesQuantity: Bool { self != .flat }

    /// Charge-by choices offered for a category, in display order (LINE-11).
    public static func choices(for c: LineCategory) -> [LineUnit] {
        switch c {
        case .labor:    [.hours, .days, .flat]
        case .materials: [.each, .feet, .squareFeet, .flat]
        case .other:    [.each, .flat]
        }
    }
    public static func defaultUnit(for c: LineCategory) -> LineUnit {
        switch c { case .labor: .hours; case .materials: .each; case .other: .flat }
    }
    /// Keeps the unit when the new category offers it, otherwise the default (LINE-04).
    public func adjusted(for c: LineCategory) -> LineUnit {
        Self.choices(for: c).contains(self) ? self : Self.defaultUnit(for: c)
    }
}

public struct LineValues: Hashable, Codable, Sendable {
    public var description: String
    public var category: LineCategory
    public var unit: LineUnit
    public var quantity: Decimal?     // ignored when unit == .flat
    public var price: Decimal?
    public var isTaxable: Bool

    public func amount(in currency: CurrencyCode) -> Money {
        let q = unit.usesQuantity ? (quantity ?? 0) : 1
        return Money(amount: q * (price ?? 0), currency: currency).rounded()   // MONEY-02
    }
}
```

The UI only offers LineUnit.choices(for:) for the line's category, and changing the category calls adjusted(for:). The model itself does not reject an unusual pair (for example a material line in hours from an older draft or a voice result): it is displayed and kept until the user changes it, so no data is lost. Field labels come from the unit: hours gives Hours × Rate per Hour, days gives Days × Day Rate, each gives Qty × Price Each, feet gives Feet × Price per Ft, squareFeet gives Sq Ft × Price per Sq Ft, flat gives one Amount field (LINE-03). Short unit text for the page, PDF and thumbnails comes from LineUnit.shortLabel: hr, days, ea, ft, sq ft, with no singular forms; LineUnit.columnLabel gives hr, day(s), ea, ft, sq ft for places with no quantity, such as the export CSV (EDIT-07). These labels, and the message for each ValidationIssue, are user-facing text, so they are added with the String Catalog entries that the app and the layout engine share (M3 and M4), not in M1; Domain stays free of display strings until then.

LineValues is shared by the editor draft, the persistence model (which converts to and from it), the PDF layout engine and the voice pipeline. One type means one set of rules.

### 4.3 Totals and tax

```swift
public struct TaxSettings: Hashable, Codable, Sendable {
    public var isEnabled: Bool
    public var rate: Decimal            // percent, e.g. 6.625
    public var label: String            // "Sales tax", "IVA"
    public var taxableByDefault: Set<LineCategory>
}

public struct Totals: Equatable, Sendable {
    public let subtotal: Money
    public let taxableBase: Money
    public let tax: Money?              // nil when tax does not apply
    public let total: Money

    public static func compute(_ lines: [LineValues], currency: CurrencyCode,
                               taxRate: Decimal?) -> Totals {
        let amounts = lines.map { $0.amount(in: currency) }
        let subtotal = amounts.reduce(Decimal(0)) { $0 + $1.amount }
        let base = zip(lines, amounts).filter { $0.0.isTaxable }
                                      .reduce(Decimal(0)) { $0 + $1.1.amount }
        guard let rate = taxRate else {
            let s = Money(amount: subtotal, currency: currency)
            return Totals(subtotal: s, taxableBase: Money(amount: 0, currency: currency),
                          tax: nil, total: s)
        }
        let tax = Money(amount: base * rate / 100, currency: currency).rounded() // TAX-04
        return Totals(subtotal: Money(amount: subtotal, currency: currency),
                      taxableBase: Money(amount: base, currency: currency),
                      tax: tax, total: Money(amount: subtotal + tax.amount, currency: currency))
    }
}
```

Tax is rounded once on the taxable base, not per line. A draft passes taxRate from the current TaxSettings every time its totals are computed, or nil when tax is off, unless taxFromOriginal is true: a new version draft keeps the rate and label copied from its original until the user chooses Use current, Remove Tax or Add sales tax, which clears the flag (LIFE-04); a finalized document passes the taxRate it captured at finalize (TAX-05). Turning tax off therefore removes tax from every draft at once without rewriting them, and turning it back on restores it, because each line keeps isTaxable (TAX-01). Worked check: taxable base 500.00 at 6.625% is 33.125, which rounds half up to 33.13.

Tax applies only when it is switched on and the rate is above 0 (TAX-02; December 18). `TaxSettings.applies` is the one rule: `rateForDrafts` and `labelForDrafts` return nil without it, so a switch left on with no rate gives no tax row, never a row of 0%, and finalize captures no rate or label. `isTaxableByDefault` follows the switch alone. A real rate with no taxable line still gives Subtotal and a tax row of zero.

`SourceTaxOffer` (`SourceTax.swift`) compares an invoice draft with the finalized estimate it came from (NEW-05; December 18). It takes `SourceEstimateFacts` (the estimate's number, stored total, rate, label and lines), the draft's lines, and the rate and label the draft would use now. It is nil when the tax agrees, or when the draft's lines are no longer the estimate's (the same values in the same order), since the totals then no longer correspond. Otherwise it carries one action: `useRate`, `removeTax` or `addTax(label:rate:)`, the three forms a version draft has, in the other direction.

### 4.4 Decimal input

Text fields hold strings while the user types (so "2." survives a redraw). DecimalInput converts between field text and Decimal using the user's locale, and implements LINE-10.

```swift
public enum DecimalInput {
    /// Accepts the locale's decimal separator; takes a grouping separator only before exactly
    /// three digits; strips currency symbols and spaces; reads digits of any script. Rejects negatives.
    /// Max 9 integer digits, 3 fraction digits.
    public static func parse(_ text: String, locale: Locale) -> Decimal?
    public static func format(_ value: Decimal?, locale: Locale) -> String
}
```

- Pasting "$1,500.00" in en_US gives 1500.
- In es_ES, "2,5" gives 2.5 because the decimal separator comes from the locale. Mexico (es_MX) writes decimals with a point and groups with a comma, like the United States, so there "2,5" is not a number (until December 18 it read as 25). The app follows the device's Region setting, as iOS apps do (owner decision, December 13; LINE-10).
- `fractionDigits: 0` is passed for a price in a currency with no minor unit, where a separator is refused (MONEY-03).
- Text with a trailing separator ("2.") parses to 2 for the live amount, and the field keeps the text as typed.
- A minus sign anywhere makes the value invalid.
- A grouping separator counts only where it groups: never first, and followed by exactly three digits (LINE-10; December 18). "1,234", "1,234.5" and "12,345,678" parse; "1,5", "1,50", "1,2345", ",500", "12,34,567" and "1,234,5" return nil, which the fields already treat as text they do not take. Before this, every grouping separator was dropped, so "1,5" became 15. Where the comma is the decimal separator the roles are swapped.
- Digits in other scripts are converted first by `DigitInput.western`. It is the one helper for every number field: quantity, price, tax rate, custom days and Next Number.

### 4.5 Validation

```swift
public enum ValidationIssue: Hashable, Sendable {
    case missingDescription
    case missingPrice
    case invalidPrice
    case quantityNotPositive     // unit uses quantity and quantity <= 0 or nil
    case amountTooLarge          // line amount above Money.maximum (LINE-10)
}

public enum LineValidator {
    public static func issues(for line: LineValues, currency: CurrencyCode) -> [ValidationIssue]
    public static func documentIssues(_ lines: [LineValues], currency: CurrencyCode,
                                      taxRate: Decimal?) -> DocumentIssues
    // DocumentIssues: hasNoLines, lines [lineIndex: blocking issues], totalTooLarge, unfinishedLines [lineIndex].
    // ValidationIssue.blocks is true only for invalidPrice and amountTooLarge: only those, no lines and a total
    // too large stop Preview and Finalize (VAL-01). The rest make a line unfinished (VAL-04).
    // LineValues.isCompletelyEmpty (no description, quantity or price: a new row is dropped, LINE-08),
    // hasAmount (the amount column prints a figure) and detailParts (what the detail line can say, PDF-04).
    // The currency is needed for the amount limit and for whole-number prices.
}
```

Validation that blocks runs only when the user taps Preview (VAL-01, VAL-02). Before that, the editor reads the same `LineValidator.issues` on every draw to note a line missing its quantity or price in ochre (`EditorModel.unfinishedNote`, VAL-04); it never blocks.

One test of a complete line serves the page and the line sheet (LINE-02, VAL-04). `LineValues.missingFields(currency:)` returns the fields of the non-blocking issues as `ValidationIssue.Field` (description, quantity, price; `CaseIterable` in that order). `LineDraft.missingFields`, `isComplete` and `nextEmptyField(after:currency:locale:)` read the draft through it: complete means no missing field, and the next empty field is the first missing one after the focused field, wrapping round, never the focused field itself (nil when it is the only gap or there is none; Flat never reports a quantity, because the validator never does). The Needs… note, the sheet's status line, the bar's Next and Add Another Line all use these, so they cannot disagree; `LineCompletenessTests` checks the agreement. Missing customer or job details are never issues (VAL-03). Each issue maps to one localized message, for example quantityNotPositive with unit hours gives "Enter hours greater than 0." Money.maximum is 999,999,999.99 (999,999,999 for zero-decimal currencies); amountTooLarge applies to a line, and documentIssues also reports a total above the maximum ("This amount is too large").

A negative price is `invalidPrice`, which blocks, and its message is Prices can't be negative. Discounts aren't supported yet. (LINE-10, VAL-02; December 18). Known gap: `invalidPrice` also covers a price with more decimals than the field allows, so the same words show for that case (Steps still to do, Round 32).

Text limits and clean-up (VAL-05; December 18) are in `TextRules.swift`. `TextLimit` holds the limits as named constants, counted in characters as the user sees them: `name` 100, `address` 250, `lineDescription` 500, `notes` 4,000, `paymentInstructions` 1,000, `contact` 100, `idLabel` 16, `idNumber` 40, `taxLabel` 24. `TextRules.limited(_:to:)` cuts text to a limit, `oneLine(_:limit:)` turns line breaks and tabs into a single space, and `block(_:limit:)` drops blank lines and spaces around a field of several lines. The fields stop taking text at the limit, and the draft and profile saves apply the same functions (5.8), so text that arrives by a duplicate, Describe the Job or sync is held to the same limits. The clean-up runs at save, never while typing, so the cursor is not moved.

### 4.6 Dates, terms and derived status

```swift
public enum PaymentTerms: Hashable, Codable, Sendable {
    case dueOnReceipt
    case days(Int)                   // 7, 15, 30 or a custom number of days
}

public enum ValidityPeriod: Hashable, Codable, Sendable {
    case none
    case days(Int)                   // 15, 30, 60, custom
}

public enum DisplayStatus: Equatable, Sendable {
    case draft
    case open, expired, accepted(CalendarDay?), declined(CalendarDay?)
    case unpaid(daysSinceIssue: Int), overdue(daysPastDue: Int), paid(CalendarDay?)
    case void, replaced, deleted
}
// Days are optional because a synced record can arrive with the state but not yet the day.
// deleted is what Recently Deleted rows get; StatusCalculator.status(for:today:) takes a StatusInput
// (state, issue day, end day, accepted, declined and paid days) and today as a CalendarDay.
```

A document's own dates are calendar days, not moments (DATE-05; December 18; the reasoning is in 18.8). `CalendarDay` (`CalendarDay.swift`) holds a year, month and day in the Gregorian calendar. It is `Comparable`; `adding(days:)` and `days(to:)` work with no time zone; `init(_:calendar:)` reads the day a moment falls on in that calendar's zone and `date(in:)` gives that day's start; `rawValue` is one integer, year × 10,000 + month × 100 + day (20261218), which sorts in date order. `EndDateResolver.dueDay(issueDay:terms:)` and `validUntil(issueDay:period:)` add days to a day, and `StatusCalculator` compares days. The device's zone is read at two points only: today, and a day picked in a date picker. `DayWords.string(_:style:locale:)` writes a day in the Gregorian calendar with the locale's month names and order, whatever calendar the device is set to (DATE-06), and `DayWords.pickerCalendar(zone:)` gives the app's date pickers the same calendar. The app's `DateWords` and the layout engine both go through it.

Overdue and Expired are calculated, never stored (DATE-03, DATE-04). Expired applies only to an estimate whose stored state is open; accepted and declined estimates never become expired (LIFE-03). StatusCalculator takes the stored state, the issue day, the due or valid-until day and "today", the current moment read as a day in the user's calendar and time zone, and returns a DisplayStatus. "Today" is injected so tests can move the clock. The list and an open document work DisplayStatus out again on the system's day-change and time-zone-change notifications and when the scene becomes active (DATE-03). Comparisons are between calendar days, so an invoice due March 16 is Unpaid all of March 16 in the user's time zone and Overdue from March 17.

The due or valid-until date has two modes, recorded by `endDatePickedByUser` (DATE-02, DATE-04). While it is false, the date follows the document's terms: `EndDateResolver` computes it from the issue date and `termsData`, on the draft (from today's date) and at finalize (from the finalize date), so the editor matches the preview and a draft finalized a week late still gives the customer the full period. A draft's issue day stays nil; the editor and preview display today's date in its place (DATE-01), using the same injected "today" as StatusCalculator. Picking a date in the calendar, or choosing Due on receipt or No end date, stores that choice and sets the flag to true; finalize then keeps the stored date. Reset sets `termsData` from the current Settings default and the flag back to false. Changing the Settings default never touches existing documents, because each draft keeps its own `termsData`.

### 4.7 Document states and transitions

```swift
public enum DocumentKind: String, Codable, Sendable { case estimate, invoice }

/// The user's word for estimates (TERM-01). The kind stays .estimate internally; only display changes.
public enum DocumentTerm: String, Codable, Sendable { case estimate, quote }
// Every user-facing string that names the type (title, plural, article, total label, prefix default)
// is looked up from DocumentTerm through the String Catalog; no view hard-codes "estimate".
// Each has two forms: title-style for buttons, menu items, titles and row labels (New Quote,
// Delete Quote, Share Quote, Next Quote) and lowercase inside running text (an estimate, this quote).
// A finished estimate uses its own issuedTerm; drafts and new UI use the current setting.

public enum DocumentState: String, Codable, Sendable {
    case draft
    case open, accepted, declined          // estimates
    case unpaid, paid, void                 // invoices
    case replaced, deleted                // both
}

public enum Transition: Sendable {
    case finalize, markAccepted, markDeclined, reopen
    case markPaid, markUnpaid, void
    case newVersion                           // creates a new draft; original unchanged. UI label: "Replace with New Version" (never "New version")
    case replace                            // original, when its new version is finalized
    case delete, restore
}

public enum StateMachine {
    public static func canApply(_ t: Transition, kind: DocumentKind,
                                state: DocumentState) -> Bool
    public static func apply(_ t: Transition, kind: DocumentKind,
                             state: DocumentState) throws -> DocumentState
    public static func needsConfirmation(_ t: Transition, kind: DocumentKind,
                                         state: DocumentState) -> Bool
}
```

| From | Transition | To | Confirm | Requirement |
| --- | --- | --- | --- | --- |
| draft (including a version draft, whatever the status of the version it replaces) | finalize | open / unpaid | Yes | LIFE-01, LIFE-05, SEND-02 |
| open (including expired) | markAccepted / markDeclined | accepted / declined | No (Undo message) | LIFE-03 |
| open, declined (source estimate) | markAccepted, automatic when an invoice with this sourceEstimate is finalized; applied to the current version of the estimate's chain inside the same finalize transaction; skipped if already accepted or deleted | accepted | No | LIFE-10 |
| accepted, declined | reopen | open (shown Expired if past valid-until) | No | LIFE-03 |
| unpaid | markPaid | paid | No | LIST-05 |
| paid (current version only) | markUnpaid | unpaid, shown Overdue if past the due date | No (Undo message) | LIST-05 |
| unpaid | void | void | Yes | LIFE-06 |
| paid | void | void | Yes (stronger) | LIFE-06 |
| open, unpaid | newVersion | unchanged; new draft | No | LIFE-04 |
| accepted, declined, paid | newVersion | unchanged; new draft | No (owner, December 15): the version draft opens with a banner and Discard (screen 31d) | LIFE-05 |
| any finalized | replace | replaced | No (automatic) | LIFE-04 |
| draft, any estimate | delete | deleted | Draft: no, at once with Undo; finalized estimate: yes, pending the owner | LIFE-07 |
| deleted | restore | previous state | No | LIFE-08 |

markUnpaid clears the paid day (paidAt until December 18) and returns the previous value to the caller, which holds it for the five-second Undo; Undo reapplies markPaid with that date rather than today. Because the stamp follows state (section 7.4), a cleared paid day also means no PAID stamp. A version draft of the invoice is not touched.

Every action button in the UI asks StateMachine.canApply before it is shown, so the actions table in Requirements section 9.2 is implemented in one place. Invoices never accept delete, which is how "no Delete on finalized invoices" is guaranteed. Restoring needs the previous state, so Document stores stateBeforeDeletion.

### 4.8 Numbering

Numbering has a soft floor (owner, December 18; NUM-02 to NUM-07): a printed number, prefix and number together, is never issued twice for a DocumentKind, and apart from that Next Number is free. Nothing uses a highest number as a limit.

- **Format (NUM-01).** `PREFIX-0042`: prefix, hyphen, the number padded to four digits and growing past 9999. Versions add ` v2`.
- **Which number a document gets (NUM-02).** At finalize, a document that is not a version takes the first number at or above the Next Number setting that its kind has not already used with the current prefix. Used numbers are stepped over without a question. After the finalize, Next Number is the number taken plus one. A failed finalize takes no number. A version keeps its original's number and prefix.
- **What used means (NUM-06).** A number is used, for a kind and prefix, when a document of that kind carries that prefix and number in any state (finalized, void, replaced, accepted, declined, paid or in Recently Deleted; drafts have no number, except version drafts, which carry their original's), or when it is in the retired numbers: numbers whose last document was removed for good by Delete Now or the 30-day removal (section 5.8). The highest number used is something the sheet can mention in a note, worked out from the used set; it is never a limit.
- **Next Number (NUM-03).** Digits only, 1 to `maxNextNumberDigits` (7) of them, value at least 1. If the saved value already has more digits, `digitLimit(saved:)` is that value's length, so it can still be edited. Leading zeros are ignored, and digits in any script are converted through `DigitInput.western`, the one helper that reads digits of any script (the app-wide round will use it in the other number fields; today only Next Number does). It can be raised or lowered freely; the one value not accepted is a number used with the prefix in the Prefix field.
- **Prefix (NUM-04).** 1 to 6 characters, A to Z and 0 to 9, saved in capitals, filtered and limited as typed by `PrefixValidator.typed(_:)`. Not accepted: empty; digits only and longer than `maxDigitsOnlyLength` (4); a `reserved` word (DRAFT, VOID, PAID); the other kind's current prefix; any prefix the other kind has finalized a document with or has in the retired numbers. A prefix change leaves Next Number as it is (INV-0215, then FAC-0216), and a prefix this kind has not used can start at 0001, because uniqueness is on prefix plus number.
- **Estimate or Quote (TERM-04).** While estimatePrefixIsDefault is true, changing the term sets estimatePrefix to EST or QUO. `setEstimatePrefix` sets estimatePrefixIsDefault to whether the saved prefix equals the current word's default, so typing the default back makes the prefix follow the word again. `PrefixValidator.estimatePrefix(current:isDefault:term:invoicePrefix:invoiceUsed:)` never moves the default onto the invoice prefix or a prefix invoices have used; then it stays as it was. A switch leaves Next Number alone, so the sequence continues (EST-0019, then QUO-0020). finalize writes issuedTermRaw from the current setting; new versions copy issuedTermRaw and the number from their original (TERM-05).
- **Duplicates (NUM-05).** DuplicateNumberDetector groups by kind, prefix and value.

```swift
public struct DocumentNumber: Hashable, Codable, Sendable {
    public var prefix: String        // "EST", "INV", "FAC"
    public var value: Int            // 42
    public var version: Int          // 1 = original, shown with no label
    public var display: String {     // "INV-0042", "INV-0042 v2"
        let digits = String(format: "%04d", value)   // grows past 9999 naturally
        return version > 1 ? "\(prefix)-\(digits) v\(version)" : "\(prefix)-\(digits)"
    }
}

public enum NumberAllocator {
    /// The first number at or above `start` that is not in `used` (NUM-02).
    /// `used` holds one kind's numbers under one prefix: documents plus retired numbers.
    public static func firstUnused(from start: Int, used: Set<Int>) -> Int
    public static let maxNextNumberDigits = 7
    // Also: padded, digitLimit(saved:), typedNextNumber(_:saved:) (the digits kept and
    // whether one did not fit), parseNextNumber(_:saved:) (NUM-03).
}

/// A number whose last document was removed for good (NUM-06).
public struct RetiredNumber: Hashable, Codable, Sendable { kind, prefix, value }

public enum PrefixIssue { case empty, tooLong, invalidCharacters, digitsTooLong, reserved, sameAsOtherKind, usedByOtherKind }
public enum PrefixValidator {
    public static let reserved = ["DRAFT", "VOID", "PAID"]
    public static let maxDigitsOnlyLength = 4
    public static func typed(_ text: String) -> String              // capitals, A to Z and 0 to 9, six characters
    public static func issue(for:otherKindPrefix:otherKindUsed:) -> PrefixIssue?
    public static func estimatePrefix(current:isDefault:term:invoicePrefix:invoiceUsed:) -> String
}
```

`.tooLong` and `.invalidCharacters` stay as validator cases with their tests; typing can no longer reach them, because `typed` filters first.

**The sheet's evaluation (NUM-07).** `NumberingSheet` (OutLoudDomain, `NumberingSheet.swift`) holds every rule of the numbering sheet, so none lives in the view. It is made from the saved prefix, the saved Next Number and `NumberingFacts` (the other kind's current prefix, every prefix the other kind has used, and this kind's used numbers by prefix). `evaluate(prefixText:nextText:)` returns an `Evaluation`: `prefixIssue`; `nextIssue`, a `NextNumberIssue` (`.empty`, or `.used(number, nextFree:)`, which carries the number for the Use button); `hasChanges`; `preview` and `previewIsSaved`; `note`, a `NumberingNote` (`.lowerThan(number)` or `.skips(count)`); `accepted`; and `canSave`. `savedPreview` is the next number as saved. A field that was not changed is not checked, so an old saved value the rules would now refuse does not block saving the other field. The view calls `evaluate` on every edit; the store calls it again inside the save with fresh facts (section 5.8).

> **TD-03 · Allocate at finalize from the local store; detect, never fix, cross-device duplicates**
>
> **Decision:** The number is computed on the device that finalizes: the first unused number at or above Next Number, from that device's copy of the store (reworded December 18; earlier, one more than the highest number in the store). New versions keep the original number and increase version. If two offline devices finalize the same kind, prefix and number, DuplicateNumberDetector flags both after sync (NUM-05). Nothing renumbers automatically.
>
> **Why:** CloudKit gives no atomic counter without a server, and a server is out of scope. Once a PDF has been shared, its number is part of a business record and must not change silently. Duplicates need two devices finalizing the same document type while both are offline, which is rare for a one-person business.

Next Number is stored in the profile, with the time it last changed. One store function, `NumberingQueries.nextNumber(for:prefix:profile:in:)`, gives the true next number for a kind: the first unused number at or above the saved Next Number, with a given prefix or the saved one. The sheet's preview after a save, the Settings and Numbering rows, the Estimate or Quote screens, Preview and finalize all call it; no view computes a next number itself, and `CompanyProfile.nextNumber(for:)` was removed so the old path cannot be used by accident. After each finalize, Next Number is set to the allocated value plus one and its edit time is stamped. When profiles merge (TD-05 and section 6.4), each Next Number is the one with the later edit time, and the retired numbers are the union.

### 4.9 Describe the job: reading words into lines

The pure value code that turns a description into staged lines: the tidy step, the trained basic reader, the yardstick labeller and the line builder. Capture, the Apple model, storage and failure handling are in section 7.5; verification is in section 4.10; the screens are in section 9.8. This section replaces the fixed-pattern voice phrase parser of versions up to 1.23.

**Core types**

```swift
public struct TidyToken: Sendable {
    public var text: String            // tidied form, e.g. "225"
    public var original: Range<String.Index>   // range in the user's words
    public var kind: Kind              // .number(Decimal), .money(Decimal), .word, .unit(LineUnit), .marker(Marker)
    public var confidence: Double?     // from the recognizer, when available
}

public struct StagedLine: Sendable, Identifiable {
    public var id: UUID
    public var description: String
    public var category: LineCategory
    public var unit: LineUnit
    public var quantity: Decimal?
    public var price: Decimal?
    public var sourceRanges: [Range<String.Index>]   // words this line came from
    public var heardMinutes: Int?
    public var flags: Set<LineFlag>    // see section 4.10
    public var isChecked: Bool
    public var source: ReaderSource    // .rules, .tagger, .appleModel
}
```

`sourceRanges` is what lets Check the Lines highlight the words behind a line, and what the heard check uses.

#### The tidy step

TextTidier turns raw words into a list of TidyTokens that every reader shares. Doing this once, in plain code, means both speech engines, typed text and both readers see the same numbers.

The passes run in this order:

1. **Tokenize** on whitespace and punctuation, keeping each token's range in the original words.
2. **Profanity mask.** Words on a short list are dropped from the tidied text. They never belong in a line, and they can trip the Apple model's safety filter.
3. **Filler.** `um`, `uh`, `like`, `so`, `you know`, `basically`, `and then` at clause starts are marked as filler, not deleted, so highlights still line up.
4. **Trade words.** TradeWords maps what recognizers tend to write to the right term before numbers are read, so `two by four` becomes one item token, not two quantities.
5. **Numbers.** NumberReader converts every number form to a Decimal token (table below).
6. **Money and units.** Dollar words mark the nearest number as money. Unit words and per-unit markers (`an hour`, `a day`, `each`, `apiece`, `a foot`, `per square foot`) become unit tokens.
7. **Markers.** Correction words, total words and refer-back words become marker tokens.

**NumberReader forms**

| Said or written | Read as | Note |
| --- | --- | --- |
| `85`, `$85`, `85 dollars`, `85 bucks` | 85 |  |
| `eighty five`, `eighty-five` | 85 |  |
| `two twenty five` | 225 | Never 2.25 or 220 and 5 |
| `twelve fifty` | 1,250 | Can also mean 12.50, so always marked doubtful |
| `a hundred and fifty`, `one fifty` | 150 |  |
| `eighty five hundred` | 8,500 |  |
| `two grand`, `2k`, `1.5k` | 2,000, 2,000, 1,500 |  |
| `a buck fifty` | 1.50 |  |
| `sixty two fifty` | 62.50 | Two two-digit groups read as dollars and cents; marked doubtful |
| `half an hour`, `an hour and a half`, `a quarter hour`, `three quarters of an hour` | 0.5, 1.5, 0.25, 0.75 |  |
| `45 minutes`, `90 minutes`, `20 minutes` | 0.75, 1.5, 0.333 hr | `heardMinutes` kept for the detail |
| `a dozen`, `a pair`, `a couple`, `a few` | 12, 2, empty, empty | Vague amounts stay empty and marked |
| `two to three`, `2-3` | empty | Ranges stay empty and marked |

Ambiguous forms produce a `doubtful` mark on the token when NumberReader converts them from words, so the verifier flags the line. A price that arrives already in digits, written by the speech engine or typed ($62.50), is taken as written; it is doubtful only through low recognizer confidence or a sound-alike pair (VOICE-31, section 4.10).

**TradeWords**

A table shipped in the app, grown from tester reports. Each row has the forms a recognizer writes and the term to show.

| Recognizer writes | Term |
| --- | --- |
| two by four, 2 by 4, two by fours | 2×4 |
| sheet rock | Sheetrock |
| pecs, pex pipe | PEX |
| row mex, romex | Romex |
| g f c i, gfi | GFCI |
| so fit | soffit |

When DictationTranscriber is the engine, the terms are also passed as contextualStrings (up to about 100 phrases).

**Markers**

| Marker | Words | Effect in the reader |
| --- | --- | --- |
| correction | no wait, actually, I mean, scratch that, make that, sorry | The next value of the same kind replaces the previous one |
| computedTotal | so, that's, which is, comes to (directly after a quantity and price) | Checked against quantity times price, then dropped |
| grandTotal | total, all in, altogether, comes to, all told (not attached to one charge) | Never a line; compared with the sum |
| referBack | of them, of those, same rate, same price, each (after a pause) | Attaches to the previous charge |
| notALine | plus tax, tax, percent off, discount, deposit, paid down | Handled by section 4.9 rules |

#### The basic reader: trained word tagger

TaggedReader is the basic reader. A small trained model labels each word's role, in place of the yardstick's boundary and attachment rules. LineBuilder, the tidy step and the verifier are unchanged, so the model has one narrow job and cannot invent a number.

It runs on every tier, offline, through Apple's Natural Language framework, and ships inside the app. It is the reader from round V1, and it must beat the yardstick and meet the bars on the real test set before outside testers receive it (R7, VOICE-90, VOICE-91).

**Labels**

| Label | Meaning | Example words |
| --- | --- | --- |
| B-ITEM, ITEM | What was done or bought; B- starts a new charge | treads, labor, dumpster |
| QTY | Quantity of the charge | four, six, 35 |
| UNIT | Unit of the quantity | hours, days, sheets, feet |
| PRICE | Rate or total for the charge | 62.50, 85 |
| PER | Per-unit marker | an hour, each, a foot |
| TOTAL | The amount is a total for the charge | total, all together (within a charge) |
| WHO | Who did the work | my helper, the crew |
| BACK | Refers to the previous charge | of them, same rate |
| FIX | Correction marker | no wait, actually |
| SUM | Computed or grand total, not a charge | so 510, comes to 1,200 |
| SKIP | Not part of a line | tax, deposit, customer names, asides |
| O | Filler and connectives | um, and, was, I needed |

The tagger sees tidied tokens, so numbers arrive as one token each and trade words as single terms. That keeps the model small and its vocabulary stable.

**Training and loading**

```swift
// On a Mac, in a training script (Create ML)
let data = try MLDataTable(contentsOf: corpusURL)        // columns: tokens, labels
let (train, validation) = data.randomSplit(by: 0.9, seed: 7)
let tagger = try MLWordTagger(
    trainingData: train, tokenColumn: "tokens", labelColumn: "labels",
    parameters: .init(validationData: validation))
try tagger.write(to: outputURL, metadata: .init(version: "dj-tagger-0.1"))

// In the app
let model = try NLModel(contentsOf: bundledModelURL)
let scheme = NLTagScheme("OutLoudRole")
let nl = NLTagger(tagSchemes: [scheme])
nl.setModels([model], forTagScheme: scheme)
nl.string = tidy.joined
nl.enumerateTags(in: range, unit: .word, scheme: scheme, options: [.omitWhitespace]) { tag, r in
    roles.append((r, tag?.rawValue ?? "O")); return true
}
```

Create ML documents this path: a word tagger is trained from token and label columns, saved as a model file, loaded as an NLModel and attached to an NLTagger ([MLWordTagger](https://developer.apple.com/documentation/createml/mlwordtagger), [NLModel](https://developer.apple.com/documentation/naturallanguage/nlmodel)).

**Guard rails around the model**

- Tokenization must match between training and the app. Training data is produced by the same TextTidier code, compiled for the Mac.
- A PRICE or QTY label on a token that is not a number is ignored.
- If the tagger yields no B-ITEM or PRICE at all for text that contains money tokens, the conversion falls back to the yardstick labeller for that description.
- The model file carries a version, shown in Settings › Describe the job in TestFlight builds. It changes only with an app update.
- Expected size and speed (small file, milliseconds per description) are estimates until the first model is trained.

#### Yardstick labeller: split around the money

MoneyAnchoredReader is rules only. It is not a release candidate: it gives the trained reader a score to beat, drives round V0 while real transcripts are collected, and is the emergency fallback (VOICE-90). Every money amount anchors one charge; the nearest quantity, unit and item words attach to it wherever they were said. It replaces the 12 fixed phrase patterns of the earlier design, which got 2 of 6 natural sentences right in a hand trace.

**Algorithm**

1. **Find anchors.** Every money token is an anchor, after corrections are applied (a corrected value replaces the earlier one and is not an anchor).
2. **Remove totals.** A computedTotal that equals quantity times price of the charge before it is dropped. A grandTotal is set aside for the verifier.
3. **Draw boundaries.** A boundary falls at a sentence end, at `and`, `plus`, `then` or `also` when the words after it contain their own anchor or a quantity with a unit, and between two anchors with no connective.
4. **Attach.** Within each span, attach the unit marker nearest the anchor (rate), the number nearest a unit word or item (quantity), and referBack phrases to the previous span.
5. **Charges without money.** A span with a quantity and a unit or item but no anchor becomes a line with the price empty.
6. **Rate without quantity.** An anchor with a per-unit marker and no quantity becomes a line with the quantity empty.
7. **Leftovers.** Words that fall in no span are not turned into lines. They stay visible, un-highlighted, in What you said.
8. **Build** each span into a StagedLine with LineBuilder.

**LineBuilder rules**

| Field | Rule |
| --- | --- |
| Unit | Per-unit marker if present (hour, day, each, foot, square foot). A money amount with no marker is Flat. Other spoken units (yards, gallons, bags, miles) are Each, with the unit word kept in the description. |
| Quantity | The attached number. With a Flat total, a stated count goes into the description (35 2×4s). |
| Price | The anchor. Never computed, never divided (R4). |
| Category | A rate in hours or days is Labor. Otherwise by keyword: hours, labor, helper, crew, install time give Labor; fee, permit, rental, dump, disposal, mileage, trip, delivery give Other; everything else is Materials. A rate unit beats a keyword. |
| Description | The span's naming words (nouns and their modifiers from NLTagger lexical classes), without filler, numbers or markers, in sentence case, at most 60 characters. |
| Not a line | Tax words are ignored and raise a one-time note that tax is set in Settings. Discount and deposit phrases become a description-only line that starts unchecked. Customer, address and scope remarks are left in What you said. |

**Worked example**

Words: "Treads were 62.50, I needed four of them, and labor was six hours, call it 85 an hour."

| Span | Anchor | Attached | Line |
| --- | --- | --- | --- |
| Treads were 62.50, I needed four of them | 62.50 | four (referBack), item treads | Treads · Materials · Each · 4 × $62.50 |
| labor was six hours, call it 85 an hour | 85, per hour | six hours | Labor · Labor · Hours · 6 × $85.00 |

The reader is deterministic, has no state, and is expected to run in a few milliseconds (to be measured), which is what allows the live tray while talking (VOICE-17) and instant lines at Done Talking.

### 4.10 Describe the job: verification

LineVerifier runs on every set of staged lines, from any reader, before the user sees them. It is the single place that enforces rules R2 to R4.

**Checks, in order**

| Check | Rule | Result when it fails |
| --- | --- | --- |
| Heard | Each quantity and price must equal a number token in the line's source words, or anywhere in the description if the reader gave no source range | The value is cleared; flag `missingPrice`, `missingQuantity` or `missingHours` |
| Range | 0 or more, at most 9 integer and 3 fraction digits (Requirements LINE-10) | The value is cleared and flagged as missing |
| Used once | A number token may supply only one value across all lines, unless it was said twice | The later use is cleared |
| Doubtful hearing | The token is marked doubtful by NumberReader, has low recognizer confidence, or is one of the sound-alike pairs 13/30, 14/40, 15/50, 16/60, 17/70, 18/80, 19/90 | Flag `checkNumber` on that field |
| Reader agreement | Where two readers ran and disagree on a number for the same source words | The basic reader's value is used if it passes Heard; flag `checkNumber` |
| Computed total | A spoken "so 510" that differs from quantity times price | Flag `checkNumber` on the price |
| Grand total | A spoken grand total that differs from the sum of checked lines | A note on Check the Lines: You said the total was $1,200. These lines add to $1,150. |
| Empty | No description and no numbers | The line is removed |

**Flags and how they show**

```swift
public enum LineFlag: Sendable {
    case missingPrice, missingQuantity, missingHours   // red, line starts unchecked (VOICE-03)
    case checkNumber(Field)                             // ochre, line stays checked
    case notALine                                       // discount or deposit: starts unchecked
}
```

- Missing values keep today's behaviour: red detail, a dash for the amount, unchecked.
- `checkNumber` is new: the line stays checked and counted, the doubtful number is underlined in ochre with Check this number under it, and tapping the number opens the number pad on that field.
- Amounts are always recomputed by our code from quantity and price (R3).

**What the verifier cannot catch**

A number that was misheard confidently and is not a sound-alike pair (for example "85" heard as "95") passes every check. Check the Lines, the highlighted words and the grand-total comparison are the remaining defences, and the speech bars in section 14.3 limit how often it happens.

---

