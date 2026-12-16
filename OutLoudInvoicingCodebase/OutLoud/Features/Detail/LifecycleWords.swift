import Foundation
import OutLoudDomain
import OutLoudPersistence

/// The wording of finalize, share and the questions before an action (Requirements sections 9
/// and 10). Whole phrases for each of estimate, quote and invoice, so each translates with its article.
enum LifecycleWords {
    private static func pick(
        _ kind: DocumentKind, _ term: DocumentTerm, estimate: String, quote: String, invoice: String
    ) -> String {
        kind == .invoice ? invoice : term == .quote ? quote : estimate
    }

    static func share(_ kind: DocumentKind, _ term: DocumentTerm) -> String {
        pick(
            kind, term, estimate: String(localized: "Share Estimate"), quote: String(localized: "Share Quote"),
            invoice: String(localized: "Share Invoice"))
    }

    static func delete(_ term: DocumentTerm) -> String {
        term == .quote ? String(localized: "Delete Quote") : String(localized: "Delete Estimate")
    }

    static func previewNote(_ number: String, _ kind: DocumentKind, _ term: DocumentTerm) -> String {
        pick(
            kind, term,
            estimate: String(localized: "\(number) is the number this estimate will get when you finalize it."),
            quote: String(localized: "\(number) is the number this quote will get when you finalize it."),
            invoice: String(localized: "\(number) is the number this invoice will get when you finalize it."))
    }

    static func finalizedLine(customer: String, _ kind: DocumentKind, _ term: DocumentTerm) -> String {
        if customer.isEmpty {
            return pick(
                kind, term,
                estimate: String(localized: "It's locked with its number. Send it now, or any time from the estimate."),
                quote: String(localized: "It's locked with its number. Send it now, or any time from the quote."),
                invoice: String(localized: "It's locked with its number. Send it now, or any time from the invoice."))
        }
        return pick(
            kind, term,
            estimate: String(
                localized: "It's locked with its number. Send it to \(customer) now, or any time from the estimate."),
            quote: String(
                localized: "It's locked with its number. Send it to \(customer) now, or any time from the quote."),
            invoice: String(
                localized: "It's locked with its number. Send it to \(customer) now, or any time from the invoice."))
    }

    static func readyToSend(customer: String) -> String {
        customer.isEmpty ? String(localized: "Ready to send.") : String(localized: "Ready to send to \(customer).")
    }

    static func state(_ state: DocumentState) -> String {
        switch state {
        case .paid: String(localized: "Paid")
        case .accepted: String(localized: "Accepted")
        case .declined: String(localized: "Declined")
        case .unpaid: String(localized: "Unpaid")
        case .open: String(localized: "Open")
        case .void: String(localized: "Void")
        case .replaced: String(localized: "Replaced")
        case .draft: String(localized: "Draft")
        case .deleted: String(localized: "Deleted")
        }
    }

    static func terms(_ terms: DraftTerms) -> String {
        switch terms {
        case .invoice(.dueOnReceipt): String(localized: "Due on receipt")
        case .estimate(.none): String(localized: "No end date")
        default: String(localized: "\(terms.days ?? 0) days")
        }
    }

    /// The same terms inside a button: Use 30 Days and Finalize.
    /// The banner on a version draft (LIFE-05).
    static func versionBanner(_ number: String, _ original: OriginalUntilFinalized) -> String {
        switch original {
        case .staysPaid:
            String(localized: "New version of \(number). \(number) stays Paid until you finalize this one.")
        case .staysAccepted:
            String(localized: "New version of \(number). \(number) stays Accepted until you finalize this one.")
        case .staysDeclined:
            String(localized: "New version of \(number). \(number) stays Declined until you finalize this one.")
        case .staysAsItIs:
            String(localized: "New version of \(number). \(number) stays as it is until you finalize this one.")
        }
    }

    static func termsTitle(_ terms: DraftTerms) -> String {
        switch terms {
        case .invoice(.dueOnReceipt): String(localized: "Due on Receipt")
        case .estimate(.none): String(localized: "No End Date")
        default: String(localized: "\(terms.days ?? 0) Days")
        }
    }
}

extension FinalizeQuestion {
    var number: String { plan.number.display }
    var title: String { String(localized: "Finalize \(number)?") }

    /// The unfinished-lines question (SEND-10), asked before the missing-name question.
    var unfinishedTitle: String {
        let count = prompt.unfinishedLineCount
        return count == 1
            ? String(localized: "Finalize \(number) with 1 unfinished line?")
            : String(localized: "Finalize \(number) with \(count) unfinished lines?")
    }

    /// The missing-name question (SEND-10): it names only what is missing.
    var nameTitle: String {
        switch prompt.missing {
        case .both: String(localized: "Finalize \(number) without a business name or customer?")
        case .business: String(localized: "Finalize \(number) without a business name?")
        case .customer: String(localized: "Finalize \(number) without a customer?")
        case .none: title
        }
    }

    /// Under the missing-name question only a new version's or a zero total's text shows; the
    /// standard message and the passed date are left out (the date is asked after Finalize).
    func nameMessage(locale: Locale) -> String? {
        var parts: [String] = []
        if prompt.replacing != nil, replacedNumber != nil { parts.append(opening) }
        if prompt.notes.contains(.zeroTotal) { parts.append(zeroNote(locale: locale)) }
        return parts.isEmpty ? nil : parts.joined(separator: "\n\n")
    }

    var actions: [FinalizePrompt.Action] { prompt.actions }

    private var pickedDate: Date? {
        for case .pastEndDate(let picked, _) in prompt.notes { return picked }
        return nil
    }

    func label(for action: FinalizePrompt.Action, today: Date, calendar: Calendar, locale: Locale) -> String {
        switch action {
        case .finalize: String(localized: "Finalize")
        case .useDefaultDateAndFinalize:
            String(localized: "Use \(LifecycleWords.termsTitle(defaultTerms)) and Finalize")
        case .keepDateAndFinalize:
            String(
                localized:
                    "Keep \(pickedDate.map { DateWords.short($0, today: today, calendar: calendar, locale: locale) } ?? "") and Finalize"
            )
        case .addBusinessName: String(localized: "Add Business Name")
        case .addCustomer: String(localized: "Add Customer")
        case .addBusinessAndCustomer: String(localized: "Add Them First")
        case .fixUnfinishedLines: String(localized: "Fix Them First")
        }
    }

    /// The message with its notes. A confirmation shows plain text, so each note is its own paragraph.
    func message(today: Date, calendar: Calendar, locale: Locale) -> String {
        var parts = [opening]
        for note in prompt.notes {
            switch note {
            case .pastEndDate(let picked, let fallback):
                let date = DateWords.short(picked, today: today, calendar: calendar, locale: locale)
                let passed =
                    kind == .invoice
                    ? String(localized: "Due \(date) has already passed.")
                    : String(localized: "Valid until \(date) has already passed.")
                let terms = LifecycleWords.terms(defaultTerms)
                let offer =
                    fallback.map {
                        let date = DateWords.short($0, today: today, calendar: calendar, locale: locale)
                        return String(localized: "Use your default of \(terms) (\(date)) instead?")
                    } ?? String(localized: "Use your default of \(terms) instead?")
                parts.append("\(passed) \(offer)")
            case .zeroTotal:
                parts.append(zeroNote(locale: locale))
            }
        }
        return parts.joined(separator: "\n\n")
    }

    private func zeroNote(locale: Locale) -> String {
        let zero = plan.totals.total.amount.formatted(
            .currency(code: plan.totals.total.currency.identifier).locale(locale))
        return word(
            estimate: String(localized: "This estimate totals \(zero)."),
            quote: String(localized: "This quote totals \(zero)."),
            invoice: String(localized: "This invoice totals \(zero)."))
    }

    private func word(estimate: String, quote: String, invoice: String) -> String {
        kind == .invoice ? invoice : term == .quote ? quote : estimate
    }

    private var opening: String {
        guard let replaced = replacedNumber, let state = prompt.replacing else {
            return String(
                localized: "This locks this version and gives it its number. You can make a new version of it later.")
        }
        let version = "v\(plan.number.version)"
        let was = LifecycleWords.state(state)
        switch state {
        case .paid:
            return String(
                localized:
                    "This replaces the current version of \(replaced), which was marked \(was). \(version) will be Unpaid. The earlier version stays under Previous Versions."
            )
        case .accepted, .declined:
            return String(
                localized:
                    "This replaces the current version of \(replaced), which was marked \(was). \(version) will be Open. The earlier version stays under Previous Versions."
            )
        default:
            return String(
                localized:
                    "This replaces the current version of \(replaced). The earlier version stays under Previous Versions."
            )
        }
    }
}

extension DocumentQuestion {
    func title(calendar: Calendar, locale: Locale, today: Date) -> String {
        switch kind {
        case .void(let paidOn?, _):
            let date = DateWords.short(paidOn, today: today, calendar: calendar, locale: locale)
            return String(localized: "\(number) was marked paid on \(date). Void it anyway?")
        case .void: return String(localized: "Void \(number)?")
        case .deleteEstimate: return String(localized: "Delete \(number)?")
        case .startFromDeclined: return String(localized: "\(number) was declined. Start an invoice anyway?")
        case .startWithInvoice(_, let invoice?):
            return String(localized: "\(number) already has \(invoice). Start another invoice from it?")
        case .startWithInvoice:
            return String(localized: "\(number) already has an invoice draft. Start another invoice from it?")
        }
    }

    var message: String? {
        switch kind {
        case .void(let paidOn, let draft):
            var text =
                paidOn == nil
                ? String(
                    localized:
                        "It stays in your records with its number, marked Void, and no longer counts as owed. This can't be undone."
                )
                : String(localized: "It stays in your records with its number, marked Void. This can't be undone.")
            if let draft { text += " " + String(localized: "The draft \(draft) will be discarded.") }
            return text
        case .deleteEstimate:
            return String(localized: "It moves to Recently Deleted, where it is kept for 30 days.")
        case .startFromDeclined, .startWithInvoice: return nil
        }
    }
}
