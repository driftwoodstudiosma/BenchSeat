import Foundation
import Testing

@testable import OutLoudDomain

@Suite("States and transitions (LIFE-01 to LIFE-10, LIST-05)")
struct StateMachineTests {
    struct Row: Hashable, CustomTestStringConvertible {
        let transition: Transition
        let kind: DocumentKind
        let from: DocumentState
        let to: DocumentState
        let confirm: Bool
        var testDescription: String { "\(kind) \(from) \(transition)" }
    }

    /// Technical Design 4.7, row by row. `restore` is checked on its own because it needs the earlier state.
    static let table: [Row] = [
        Row(transition: .finalize, kind: .estimate, from: .draft, to: .open, confirm: true),
        Row(transition: .finalize, kind: .invoice, from: .draft, to: .unpaid, confirm: true),
        Row(transition: .markAccepted, kind: .estimate, from: .open, to: .accepted, confirm: false),
        Row(transition: .markDeclined, kind: .estimate, from: .open, to: .declined, confirm: false),
        Row(transition: .reopen, kind: .estimate, from: .accepted, to: .open, confirm: false),
        Row(transition: .reopen, kind: .estimate, from: .declined, to: .open, confirm: false),
        Row(transition: .markPaid, kind: .invoice, from: .unpaid, to: .paid, confirm: false),
        Row(transition: .markUnpaid, kind: .invoice, from: .paid, to: .unpaid, confirm: false),
        Row(transition: .void, kind: .invoice, from: .unpaid, to: .void, confirm: true),
        Row(transition: .void, kind: .invoice, from: .paid, to: .void, confirm: true),
        Row(transition: .newVersion, kind: .estimate, from: .open, to: .open, confirm: false),
        Row(transition: .newVersion, kind: .invoice, from: .unpaid, to: .unpaid, confirm: false),
        Row(transition: .newVersion, kind: .estimate, from: .accepted, to: .accepted, confirm: true),
        Row(transition: .newVersion, kind: .estimate, from: .declined, to: .declined, confirm: true),
        Row(transition: .newVersion, kind: .invoice, from: .paid, to: .paid, confirm: true),
        Row(transition: .replace, kind: .estimate, from: .open, to: .replaced, confirm: false),
        Row(transition: .replace, kind: .estimate, from: .accepted, to: .replaced, confirm: false),
        Row(transition: .replace, kind: .estimate, from: .declined, to: .replaced, confirm: false),
        Row(transition: .replace, kind: .invoice, from: .unpaid, to: .replaced, confirm: false),
        Row(transition: .replace, kind: .invoice, from: .paid, to: .replaced, confirm: false),
        Row(transition: .delete, kind: .estimate, from: .draft, to: .deleted, confirm: true),
        Row(transition: .delete, kind: .invoice, from: .draft, to: .deleted, confirm: true),
        Row(transition: .delete, kind: .estimate, from: .open, to: .deleted, confirm: true),
        Row(transition: .delete, kind: .estimate, from: .accepted, to: .deleted, confirm: true),
        Row(transition: .delete, kind: .estimate, from: .declined, to: .deleted, confirm: true),
        Row(transition: .delete, kind: .estimate, from: .replaced, to: .deleted, confirm: true),
    ]

    @Test("Every allowed transition gives its state and confirmation flag", arguments: table)
    func allowed(row: Row) throws {
        #expect(StateMachine.canApply(row.transition, kind: row.kind, state: row.from))
        #expect(try StateMachine.apply(row.transition, kind: row.kind, state: row.from) == row.to)
        #expect(StateMachine.needsConfirmation(row.transition, kind: row.kind, state: row.from) == row.confirm)
    }

    @Test("Everything not in the table is refused")
    func disallowed() {
        let allowed = Set(Self.table.map { [$0.transition.hashValue, $0.kind.hashValue, $0.from.hashValue] })
        var refused = 0
        for transition in Transition.allCases where transition != .restore {
            for kind in DocumentKind.allCases {
                for state in DocumentState.allCases
                where !allowed.contains([transition.hashValue, kind.hashValue, state.hashValue]) {
                    #expect(!StateMachine.canApply(transition, kind: kind, state: state))
                    #expect(throws: TransitionError.self) {
                        try StateMachine.apply(transition, kind: kind, state: state)
                    }
                    refused += 1
                }
            }
        }
        #expect(refused == 10 * 2 * 9 - Self.table.count)
    }

    @Test("A finalized invoice can never be deleted", arguments: [DocumentState.unpaid, .paid, .void, .replaced])
    func noDeleteOnFinalizedInvoices(state: DocumentState) {
        #expect(!StateMachine.canApply(.delete, kind: .invoice, state: state))
    }

    @Test("Void is final", arguments: Transition.allCases)
    func voidIsTerminal(transition: Transition) {
        #expect(!StateMachine.canApply(transition, kind: .invoice, state: .void))
    }

    @Test("A replaced version accepts nothing but deletion with its estimate chain", arguments: Transition.allCases)
    func replacedIsReadOnly(transition: Transition) {
        #expect(!StateMachine.canApply(transition, kind: .invoice, state: .replaced))
        #expect(StateMachine.canApply(transition, kind: .estimate, state: .replaced) == (transition == .delete))
    }

    @Test(
        "Restore returns the state held before deletion", arguments: [DocumentState.draft, .open, .accepted, .declined])
    func restore(previous: DocumentState) throws {
        #expect(
            try StateMachine.apply(.restore, kind: .estimate, state: .deleted, stateBeforeDeletion: previous)
                == previous)
        #expect(!StateMachine.needsConfirmation(.restore, kind: .estimate, state: .deleted))
    }

    @Test("Restore without an earlier state, or outside Recently Deleted, is refused")
    func restoreRefused() {
        #expect(throws: TransitionError.self) { try StateMachine.apply(.restore, kind: .estimate, state: .deleted) }
        #expect(throws: TransitionError.self) {
            try StateMachine.apply(.restore, kind: .estimate, state: .deleted, stateBeforeDeletion: .deleted)
        }
        #expect(!StateMachine.canApply(.restore, kind: .estimate, state: .open))
    }

    @Test("Invoicing accepts an open or declined estimate and leaves the rest alone")
    func invoicingAccepts() {
        #expect(StateMachine.estimateStateAfterInvoicing(.open) == .accepted)
        #expect(StateMachine.estimateStateAfterInvoicing(.declined) == .accepted)
        for state in [DocumentState.accepted, .deleted, .replaced, .draft] {
            #expect(StateMachine.estimateStateAfterInvoicing(state) == nil)
        }
    }

    @Test("Draft and deleted are not finalized; every other state is")
    func isFinalized() {
        #expect(DocumentState.allCases.filter { !$0.isFinalized } == [.draft, .deleted])
    }

    @Test("Stored raw values are fixed, because they are written to disk and to iCloud")
    func rawValues() {
        #expect(
            DocumentState.allCases.map(\.rawValue) == [
                "draft", "open", "accepted", "declined", "unpaid", "paid", "void", "replaced", "deleted",
            ])
        #expect(DocumentKind.allCases.map(\.rawValue) == ["estimate", "invoice"])
        #expect(DocumentTerm.allCases.map(\.rawValue) == ["estimate", "quote"])
        #expect(LaborWord.allCases.map(\.rawValue) == ["labor", "time"])
        #expect(LineCategory.allCases.map(\.rawValue) == ["labor", "materials", "other"])
        #expect(LineUnit.allCases.map(\.rawValue) == ["hours", "days", "each", "feet", "squareFeet", "flat"])
    }
}
