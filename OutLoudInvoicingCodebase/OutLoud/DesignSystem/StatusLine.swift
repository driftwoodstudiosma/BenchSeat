import OutLoudDomain
import SwiftUI

/// The words of one status line (LIST-04, Styling Guidelines 7), worked out once per row update.
struct StatusText: Equatable {
    enum Tone { case quiet, paid, due, overdue }

    var word: String
    var detail: String?
    var tone: Tone = .quiet
    /// The detail is a warning that needs a fix, such as Duplicate number (NUM-05).
    var detailIsWarning = false
    /// What VoiceOver reads: the status in full, never an abbreviation.
    var spoken: String

    /// A match in a line or the notes takes the status line's place while searching (LIST-08).
    static func match(label: String, text: String) -> StatusText {
        StatusText(word: label, detail: text, spoken: "\(label) \(text)")
    }
}

extension StatusText {
    /// - Parameters:
    ///   - endDate: the due date or valid-until date, when the document has one.
    ///   - edited: when a draft was last changed.
    ///   - reference: replaces the detail, as the picker does with an estimate's invoice.
    init(
        _ status: DisplayStatus, endDate: Date?, edited: Date, voidedAt: Date?, duplicateNumber: Bool = false,
        reference: String? = nil, today: Date, calendar: Calendar, locale: Locale
    ) {
        func short(_ date: Date?) -> String? {
            guard let date else { return nil }
            let sameYear = calendar.component(.year, from: date) == calendar.component(.year, from: today)
            let style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
            return date.formatted(sameYear ? style.month(.abbreviated).day() : style.month(.abbreviated).day().year())
        }
        func long(_ date: Date?) -> String {
            guard let date else { return "" }
            let style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
            return date.formatted(style.month(.wide).day().year())
        }

        switch status {
        case .draft:
            let days = StatusCalculator.days(from: edited, to: today, calendar: calendar)
            let when =
                days <= 0
                ? String(localized: "Today") : days == 1 ? String(localized: "Yesterday") : short(edited) ?? ""
            self.init(
                word: String(localized: "Draft"), detail: when, spoken: String(localized: "Draft, edited \(when)"))
        case .open:
            let detail = short(endDate).map { String(localized: "Valid until \($0)") }
            self.init(
                word: String(localized: "Open"), detail: detail,
                spoken: endDate == nil
                    ? String(localized: "Open") : String(localized: "Open, valid until \(long(endDate))"))
        case .expired:
            self.init(
                word: String(localized: "Expired"), detail: short(endDate), tone: .due,
                spoken: String(localized: "Expired on \(long(endDate))"))
        case .accepted(let date):
            self.init(
                word: String(localized: "Accepted"), detail: short(date), tone: .paid,
                spoken: String(localized: "Accepted on \(long(date))"))
        case .declined(let date):
            self.init(
                word: String(localized: "Declined"), detail: short(date),
                spoken: String(localized: "Declined on \(long(date))"))
        case .unpaid:
            if let endDate {
                self.init(
                    word: String(localized: "Unpaid"), detail: String(localized: "Due \(short(endDate) ?? "")"),
                    tone: .due, spoken: String(localized: "Unpaid, due \(long(endDate))"))
            } else {
                self.init(
                    word: String(localized: "Unpaid"), detail: String(localized: "Due on receipt"), tone: .due,
                    spoken: String(localized: "Unpaid, due on receipt"))
            }
        case .overdue(let days):
            self.init(
                word: String(localized: "Overdue"), detail: String(localized: "\(days) days"), tone: .overdue,
                spoken: String(localized: "Overdue by \(days) days"))
        case .paid(let date):
            // Paid today reads Today, as on screen 09; any other day shows its date (LIST-04).
            if let date, calendar.isDate(date, inSameDayAs: today) {
                self.init(
                    word: String(localized: "Paid"), detail: String(localized: "Today"), tone: .paid,
                    spoken: String(localized: "Paid today"))
            } else {
                self.init(
                    word: String(localized: "Paid"), detail: short(date), tone: .paid,
                    spoken: String(localized: "Paid on \(long(date))"))
            }
        case .void:
            self.init(
                word: String(localized: "Void"), detail: short(voidedAt),
                spoken: String(localized: "Void since \(long(voidedAt))"))
        case .replaced:
            self.init(word: String(localized: "Replaced"), detail: nil, spoken: String(localized: "Replaced"))
        case .deleted:
            self.init(word: String(localized: "Deleted"), detail: nil, spoken: String(localized: "Deleted"))
        }
        if let reference {
            detail = reference
            spoken = "\(word), \(reference)"
        }
        if duplicateNumber {
            detail = String(localized: "Duplicate number")
            detailIsWarning = true
            spoken = "\(word), \(String(localized: "Duplicate number"))"
        }
    }
}

/// Quiet text: the status word in its color, the detail in secondary text. Never a pill, dot or badge.
struct StatusLine: View {
    let status: StatusText

    var body: some View {
        Text("\(word)\(separator)\(detail)")
            .font(.subheadline)
            .foregroundStyle(Palette.secondary)
            .accessibilityLabel(status.spoken)
    }

    private var word: Text {
        Text(verbatim: status.word).fontWeight(.semibold).foregroundStyle(wordColor)
    }

    private var separator: Text {
        guard status.detail != nil else { return Text(verbatim: "") }
        // A match hint reads "Line: text"; a status reads "Unpaid · Due Dec 18".
        return Text(verbatim: status.word.hasSuffix(":") ? " " : " · ")
    }

    private var detail: Text {
        Text(verbatim: status.detail ?? "")
            .foregroundStyle(status.detailIsWarning ? Palette.overdue : Palette.secondary)
    }

    private var wordColor: Color {
        switch status.tone {
        case .quiet: Palette.secondary
        case .paid: Palette.paid
        case .due: Palette.due
        case .overdue: Palette.overdue
        }
    }
}
