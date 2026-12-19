import OutLoudDomain
import OutLoudPersistence
import SwiftUI

/// Owed to you (LIST-06): the one big number on the list, per currency and never converted.
struct OwedHeader: View {
    let summary: OwedSummary
    let hasFinishedInvoices: Bool
    let locale: Locale
    @Binding var showsOthers: Bool
    /// Narrows the list to what is owed, or widens it again.
    let toggleOwedView: () -> Void
    /// The largest text on the list (LIST-06): about 40 points at the default size, and it grows
    /// and shrinks with Dynamic Type like the large title it replaces.
    @ScaledMetric(relativeTo: .largeTitle) private var totalSize: CGFloat = 40

    static func total(_ group: OwedSummary.Group?, fallback: CurrencyCode, locale: Locale) -> String {
        (group?.total ?? 0).formatted(.currency(code: (group?.currency ?? fallback).identifier).locale(locale))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: toggleOwedView) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Owed to you")
                        .font(.subheadline)
                        .foregroundStyle(Palette.secondary)
                    Text(Self.total(summary.main, fallback: .usd, locale: locale))
                        .font(.system(size: totalSize, weight: .bold))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .foregroundStyle(Palette.ink)
                        .accessibilityIdentifier("owed-total")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint(summary.main == nil ? "" : String(localized: "Shows unpaid invoices"))

            // The count line is part of the same target; only +1 currency beside it does something else.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    countButton
                    if showsCurrencyButton {
                        Text(verbatim: " · ").foregroundStyle(Palette.secondary)
                        currencyButton
                    }
                }
                // At large text sizes the button drops to its own line, without the dot.
                VStack(alignment: .leading, spacing: 0) {
                    countButton
                    if showsCurrencyButton { currencyButton.frame(minHeight: 44) }
                }
            }
            .font(.subheadline)

            if showsOthers, !summary.others.isEmpty { others }
        }
        // When nothing is owed there is nothing to narrow to. Not disabled: that would dim the total.
        .allowsHitTesting(summary.main != nil)
    }

    private var showsCurrencyButton: Bool { !summary.others.isEmpty && !showsOthers }

    private var countButton: some View {
        Button(action: toggleOwedView) {
            countLine.foregroundStyle(Palette.secondary).multilineTextAlignment(.leading)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("owed-count")
    }

    private var currencyButton: some View {
        Button("+\(summary.others.count) Currencies") { showsOthers = true }
            .fontWeight(.semibold)
            .buttonStyle(.borderless)
            .foregroundStyle(Palette.accent)
    }

    private var countLine: Text {
        guard let main = summary.main else {
            return Text(hasFinishedInvoices ? "All invoices paid" : "No invoices yet")
        }
        let count = Text("\(main.count) unpaid invoices")
        guard main.overdueCount > 0 else { return count }
        let overdue = Text("\(main.overdueCount) overdue").fontWeight(.semibold).foregroundStyle(Palette.overdue)
        return Text("\(count) · \(overdue)")
    }

    private var others: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(Palette.separator).frame(height: 1).padding(.top, 10)
            ForEach(summary.others, id: \.currency) { group in
                HStack(alignment: .firstTextBaseline) {
                    Text(Self.total(group, fallback: .usd, locale: locale))
                        .font(.body.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(Palette.ink)
                    Spacer()
                    Text("\(group.count) unpaid invoices")
                        .font(.subheadline)
                        .foregroundStyle(Palette.secondary)
                }
                .padding(.top, 10)
                .accessibilityElement(children: .combine)
            }
            Button("Show Less") { showsOthers = false }
                .font(.subheadline.weight(.semibold))
                .buttonStyle(.borderless)
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
        }
    }
}
