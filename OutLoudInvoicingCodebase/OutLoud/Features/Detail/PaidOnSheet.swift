import OutLoudDomain
import SwiftUI

/// Paid On… (LIFE-11): the day the money came, when it was not the day Mark Paid was tapped.
/// A calendar of any day up to today, opening on the paid day now set. Days before the issue
/// day are allowed: an invoice is often written after the money came.
/// Choosing a day saves it and closes; the message has Undo.
struct PaidOnSheet: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    let id: UUID

    @State private var range: PartialRangeThrough<Date>?
    @State private var current: CalendarDay?
    @State private var selection = Date()

    private var calendar: Calendar { DayWords.pickerCalendar(zone: app.calendar.timeZone) }

    var body: some View {
        NavigationStack {
            Group {
                if let range {
                    DatePicker("Paid On", selection: $selection, in: range, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .environment(\.calendar, calendar)
                        .labelsHidden()
                        .tint(Palette.accent)
                        .padding(.horizontal, 16)
                        .accessibilityIdentifier("paid-on-calendar")
                        .onChange(of: selection) { _, picked in choose(picked) }
                } else {
                    Palette.background.ignoresSafeArea()
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .navigationTitle("Paid On")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .task {
            guard range == nil, let facts = await app.paidOnFacts(for: id) else {
                if range == nil { dismiss() }
                return
            }
            current = facts.paid
            selection = min(facts.paid, app.today).date(in: calendar)
            range = ...app.today.date(in: calendar)
        }
    }

    private func choose(_ picked: Date) {
        let day = CalendarDay(picked, calendar: calendar)
        guard range != nil, day != current else { return }
        current = day
        dismiss()
        Task { await app.setPaidDay(id, to: day) }
    }
}
