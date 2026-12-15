import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// New (NEW-01, screen 10): three ways to start, each with one line of explanation.
struct NewDocumentSheet: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [CompanyProfile]
    @State private var showsPicker: Bool

    init(startsAtPicker: Bool = false) {
        _showsPicker = State(initialValue: startsAtPicker)
    }

    private var term: DocumentTerm { profiles.first?.documentTerm ?? .estimate }

    var body: some View {
        NavigationStack {
            List {
                choice(term.newTitle, "Price a job before you start.", "doc.badge.plus") {
                    app.router.startNew(.estimate)
                }
                choice("New Invoice", "Bill for work you've done.", "doc.text") {
                    app.router.startNew(.invoice)
                }
                choice(term.invoiceFromTitle, term.invoiceFromDetail, "arrow.left.arrow.right") {
                    showsPicker = true
                }
            }
            .scrollContentBackground(.hidden)
            .background(Palette.card)
            .navigationTitle("New")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .navigationDestination(isPresented: $showsPicker) {
                EstimatePickerView(term: term)
            }
        }
        // Three choices fit at half height; growing would only add empty space (owner, December 14).
        .presentationDetents(showsPicker ? [.large] : [.medium])
    }

    private func choice(
        _ title: String, _ detail: String, _ symbol: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(.title3)
                    .foregroundStyle(Palette.accent)
                    .frame(width: 44, height: 44)
                    .background(Palette.tint, in: .rect(cornerRadius: 10))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.headline).foregroundStyle(Palette.ink)
                    Text(detail).font(.subheadline).foregroundStyle(Palette.secondary)
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.forward")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.secondary)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 6)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .listRowBackground(Palette.background)
    }
}
