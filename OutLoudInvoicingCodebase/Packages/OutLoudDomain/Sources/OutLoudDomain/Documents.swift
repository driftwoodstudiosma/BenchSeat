import Foundation

public enum DocumentKind: String, Codable, CaseIterable, Sendable {
    case estimate, invoice
}

/// The user's word for estimates (TERM-01). The kind stays `.estimate`; only the word and the
/// default prefix change.
public enum DocumentTerm: String, Codable, CaseIterable, Sendable {
    case estimate, quote

    public var defaultPrefix: String {
        switch self {
        case .estimate: "EST"
        case .quote: "QUO"
        }
    }
}

/// The user's word for the first line category (TERM-10). Display only: lines store `.labor`.
public enum LaborWord: String, Codable, CaseIterable, Sendable {
    case labor, time
}

public enum DocumentState: String, Codable, CaseIterable, Sendable {
    case draft
    case open, accepted, declined
    case unpaid, paid, void
    case replaced, deleted

    public var isFinalized: Bool {
        switch self {
        case .draft, .deleted: false
        case .open, .accepted, .declined, .unpaid, .paid, .void, .replaced: true
        }
    }
}

public enum Transition: Hashable, CaseIterable, Sendable {
    case finalize, markAccepted, markDeclined, reopen
    case markPaid, markUnpaid, void
    /// Creates a new draft and leaves the original unchanged. Always labelled "Replace with new version".
    case newVersion
    /// Applied to the original when its new version is finalized.
    case replace
    case delete, restore
}

public struct TransitionError: Error, Equatable, Sendable {
    public let transition: Transition
    public let kind: DocumentKind
    public let state: DocumentState
}

/// The actions table in Requirements 9.2, in one place. Every action button asks `canApply`
/// before it is shown; invoices never accept `delete` once finalized, which is the whole
/// guarantee behind "no Delete on finalized invoices" (LIFE-06).
public enum StateMachine {
    public static func canApply(_ transition: Transition, kind: DocumentKind, state: DocumentState) -> Bool {
        switch (transition, kind, state) {
        case (.finalize, _, .draft): true
        case (.markAccepted, .estimate, .open), (.markDeclined, .estimate, .open): true
        case (.reopen, .estimate, .accepted), (.reopen, .estimate, .declined): true
        case (.markPaid, .invoice, .unpaid): true
        case (.markUnpaid, .invoice, .paid): true
        case (.void, .invoice, .unpaid), (.void, .invoice, .paid): true
        case (.newVersion, .estimate, .open), (.newVersion, .estimate, .accepted),
            (.newVersion, .estimate, .declined):
            true
        case (.newVersion, .invoice, .unpaid), (.newVersion, .invoice, .paid): true
        case (.replace, .estimate, .open), (.replace, .estimate, .accepted), (.replace, .estimate, .declined):
            true
        case (.replace, .invoice, .unpaid), (.replace, .invoice, .paid): true
        case (.delete, _, .draft): true
        case (.delete, .estimate, .open), (.delete, .estimate, .accepted), (.delete, .estimate, .declined),
            (.delete, .estimate, .replaced):
            true
        case (.restore, _, .deleted): true
        default: false
        }
    }

    /// `stateBeforeDeletion` is needed only for `.restore`.
    public static func apply(
        _ transition: Transition, kind: DocumentKind, state: DocumentState,
        stateBeforeDeletion: DocumentState? = nil
    ) throws -> DocumentState {
        guard canApply(transition, kind: kind, state: state) else {
            throw TransitionError(transition: transition, kind: kind, state: state)
        }
        switch transition {
        // A finalized version always starts Open or Unpaid, whatever the version it replaces was (LIFE-05).
        case .finalize: return kind == .estimate ? .open : .unpaid
        case .markAccepted: return .accepted
        case .markDeclined: return .declined
        case .reopen: return .open
        case .markPaid: return .paid
        case .markUnpaid: return .unpaid
        case .void: return .void
        case .newVersion: return state
        case .replace: return .replaced
        case .delete: return .deleted
        case .restore:
            guard let stateBeforeDeletion, stateBeforeDeletion != .deleted else {
                throw TransitionError(transition: transition, kind: kind, state: state)
            }
            return stateBeforeDeletion
        }
    }

    /// Whether the app asks before acting. Transitions with Undo never ask.
    public static func needsConfirmation(
        _ transition: Transition, kind: DocumentKind, state: DocumentState
    ) -> Bool {
        switch transition {
        case .finalize, .void, .delete: true
        case .newVersion: state == .accepted || state == .declined || state == .paid
        case .markAccepted, .markDeclined, .reopen, .markPaid, .markUnpaid, .replace, .restore: false
        }
    }

    /// The source estimate's state once an invoice made from it is finalized (LIFE-10): open and
    /// declined become accepted. nil means leave it alone (already accepted, deleted, or not current).
    public static func estimateStateAfterInvoicing(_ state: DocumentState) -> DocumentState? {
        switch state {
        case .open, .declined: .accepted
        case .draft, .accepted, .unpaid, .paid, .void, .replaced, .deleted: nil
        }
    }
}
