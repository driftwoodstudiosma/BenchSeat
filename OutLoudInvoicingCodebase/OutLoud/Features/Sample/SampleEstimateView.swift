import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// View sample estimate (SAMPLE-01, screen 04): the sample job, read-only, with one way forward.
struct SampleEstimateView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [CompanyProfile]
    @Query(SampleEstimateView.anyDocument) private var documents: [Document]

    private static var anyDocument: FetchDescriptor<Document> {
        var descriptor = DocumentQueries.list(filter: .all)
        descriptor.fetchLimit = 1
        return descriptor
    }

    private var term: DocumentTerm { profiles.first?.documentTerm ?? .estimate }

    var body: some View {
        let sample = SampleJob(term: term, currency: profiles.first?.currency ?? .usd, calendar: app.calendar)
        let total = sample.totals.total.amount.formatted(.currency(code: sample.currency.identifier).locale(app.locale))
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Label {
                        Text("This is an example. It isn't saved to your documents and never gets a number.")
                            .foregroundStyle(Palette.ink)
                    } icon: {
                        Image(systemName: "doc.text").foregroundStyle(Palette.accent)
                    }
                    .font(.subheadline)
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.tint, in: .rect(cornerRadius: 12))

                    Text(verbatim: "\(sample.number) · \(sample.customer) · \(sample.job)")
                        .font(.subheadline)
                        .foregroundStyle(Palette.secondary)
                        .padding(.top, 16)
                    Text(term.totalLabel)
                        .font(.subheadline)
                        .foregroundStyle(Palette.secondary)
                        .padding(.top, 10)
                    Text(total)
                        .font(.largeTitle.bold())
                        .monospacedDigit()
                        .foregroundStyle(Palette.ink)
                        .accessibilityIdentifier("sample-total")

                    SamplePageView(sample: sample, term: term, total: total, locale: app.locale, calendar: app.calendar)
                        .padding(.top, 16)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
            .background(Palette.background)
            .safeAreaInset(edge: .bottom) {
                Button(documents.isEmpty ? term.startFirst : term.newTitle) { app.router.startNew(.estimate) }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(Palette.background)
            }
            .navigationTitle(term.sampleTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

/// A stand-in page for the sample until the layout engine draws it (M4). Laid out at Letter size
/// in points and scaled to the width it is given, so it keeps the paper's proportions.
private struct SamplePageView: View {
    let sample: SampleJob
    let term: DocumentTerm
    let total: String
    let locale: Locale
    let calendar: Calendar

    private let paper = CGSize(width: 612, height: 792)

    var body: some View {
        Color.clear
            .aspectRatio(paper.width / paper.height, contentMode: .fit)
            .overlay {
                GeometryReader { geometry in
                    page
                        .frame(width: paper.width, height: paper.height, alignment: .top)
                        .scaleEffect(geometry.size.width / paper.width, anchor: .topLeading)
                }
            }
            .background(Palette.paper)
            .compositingGroup()
            .shadow(color: Palette.paperInk.opacity(0.16), radius: 0.75, y: 1)
            .shadow(color: Palette.paperInk.opacity(0.08), radius: 6, y: 4)
            .accessibilityElement(children: .combine)
    }

    private func money(_ amount: Decimal?) -> String {
        (amount ?? 0).formatted(.currency(code: sample.currency.identifier).locale(locale))
    }

    private func date(_ date: Date) -> String {
        let style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
        return date.formatted(style.month(.abbreviated).day().year())
    }

    private func face(_ size: CGFloat, bold: Bool = false) -> Font {
        .system(size: size, weight: bold ? .bold : .regular)
    }

    private var page: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(verbatim: sample.businessName).font(face(18, bold: true))
                    Text(verbatim: sample.businessAddress)
                    Text(verbatim: sample.businessPhone)
                    Text(verbatim: sample.licenseLine)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(term.title).font(face(18, bold: true))
                    Text(verbatim: "\(sample.number) | \(date(sample.issueDate))")
                    Text("Valid until \(date(sample.validUntil))")
                }
            }
            rule(Palette.paperInk, 1.2).padding(.vertical, 18)
            Text("Prepared for").font(face(11, bold: true))
            Text(verbatim: sample.customer).font(face(15, bold: true)).padding(.top, 2)
            Text(verbatim: "\(sample.job) | \(sample.address)").padding(.top, 2)

            HStack {
                Text("Description")
                Spacer()
                Text("Qty").frame(width: 70, alignment: .trailing)
                Text("Rate").frame(width: 80, alignment: .trailing)
                Text("Amount").frame(width: 90, alignment: .trailing)
            }
            .font(face(10.5, bold: true))
            .padding(.top, 18)
            rule(Palette.paperInk, 1.2).padding(.top, 6)
            ForEach(Array(sample.lines.enumerated()), id: \.offset) { _, line in
                HStack {
                    Text(verbatim: line.description)
                    Spacer()
                    if line.unit.usesQuantity, let quantity = line.quantity {
                        Text(verbatim: "\(QuantityFormatter.string(quantity, locale: locale)) \(line.unit.shortLabel)")
                            .frame(width: 70, alignment: .trailing)
                        Text(verbatim: money(line.price)).frame(width: 80, alignment: .trailing)
                    } else {
                        Text(verbatim: line.unit.shortLabel).frame(width: 150, alignment: .trailing)
                    }
                    Text(verbatim: money(line.amount(in: sample.currency).amount))
                        .frame(width: 90, alignment: .trailing)
                }
                .font(face(12.5))
                .padding(.vertical, 12)
                rule(Palette.paperRule, 1)
            }
            HStack {
                Spacer()
                HStack {
                    Text(term.totalLabel).font(face(13, bold: true))
                    Spacer()
                    Text(verbatim: total).font(face(17, bold: true))
                }
                .padding(.horizontal, 12)
                .frame(width: 320, height: 42)
                .background(Palette.stone)
            }
            .padding(.top, 24)
            Text("Notes").font(face(10.5, bold: true)).padding(.top, 18)
            Text(verbatim: sample.notes).padding(.top, 3)
            Spacer()
            Text("Page 1 of 1").font(face(10)).frame(maxWidth: .infinity, alignment: .trailing)
        }
        .font(face(11.5))
        .monospacedDigit()
        .foregroundStyle(Palette.paperInk)
        .padding(36)
    }

    private func rule(_ color: Color, _ height: CGFloat) -> some View {
        Rectangle().fill(color).frame(height: height)
    }
}
