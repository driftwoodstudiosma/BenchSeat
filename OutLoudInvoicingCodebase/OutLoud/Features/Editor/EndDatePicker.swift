import SwiftUI

/// The compact calendar for the valid-until or due date (DATE-02, DATE-04, screen 14b). The
/// footer names the default while the date follows it, and offers to go back once it does not.
struct EndDatePicker: View {
    @Bindable var model: EditorModel
    @Binding var isPresented: Bool

    var body: some View {
        VStack(spacing: 0) {
            DatePicker(model.endDateLabel, selection: date, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .environment(\.calendar, model.pickerCalendar)
                .labelsHidden()
                .tint(Palette.accent)
            Divider()
            HStack {
                if model.followsTerms {
                    Text(model.defaultFooter).foregroundStyle(Palette.secondary)
                } else {
                    Button(model.resetTitle) {
                        model.resetEndDate()
                        isPresented = false
                    }
                }
                Spacer(minLength: 12)
                Button(model.noEndDateButton) {
                    model.pickEndDate(nil)
                    isPresented = false
                }
                .fontWeight(.semibold)
            }
            .font(.subheadline)
            .foregroundStyle(Palette.accent)
            .frame(minHeight: 44)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(minWidth: 320, idealWidth: 340)
    }

    private var date: Binding<Date> {
        Binding(get: { model.calendarDate }, set: { model.pickEndDate(fromPicker: $0) })
    }
}
