import OutLoudDomain
import SwiftUI

/// Duplicate as New Invoice (or Estimate, Quote), for the same customer or a new one (NEW-07).
/// With no customer to name there is nothing to choose, so it is one plain item.
struct DuplicateChoices: View {
    enum Style { case menuItem, primary }

    @Environment(AppModel.self) private var app
    let snapshot: RowSnapshot
    var style = Style.menuItem

    private var title: String { LifecycleWords.duplicate(snapshot.kind, snapshot.copyTerm) }

    var body: some View {
        if snapshot.customer.isEmpty {
            switch style {
            case .menuItem:
                Button(title, systemImage: "square.on.square") { duplicate(for: .sameCustomer) }
            case .primary:
                Button {
                    duplicate(for: .sameCustomer)
                } label: {
                    primaryLabel
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        } else {
            switch style {
            case .menuItem:
                Menu {
                    choices
                } label: {
                    Label(title, systemImage: "square.on.square")
                }
            case .primary:
                Menu {
                    choices
                } label: {
                    primaryLabel
                }
                .menuStyle(.button)
                .buttonStyle(PrimaryButtonStyle())
            }
        }
    }

    @ViewBuilder private var choices: some View {
        Button("For \(snapshot.customer)", systemImage: "square.on.square") { duplicate(for: .sameCustomer) }
        Button("For a New Customer", systemImage: "person.badge.plus") { duplicate(for: .newCustomer) }
    }

    private var primaryLabel: some View {
        Label(title, systemImage: "square.on.square").frame(maxWidth: .infinity)
    }

    private func duplicate(for recipient: DuplicateRecipient) {
        let message = LifecycleWords.duplicated(from: snapshot.number)
        Task { await app.duplicate(snapshot.id, for: recipient, message: message) }
    }
}
