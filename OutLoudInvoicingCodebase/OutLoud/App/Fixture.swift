#if DEBUG
    import Foundation
    import OutLoudDomain
    import OutLoudPersistence
    import OutLoudServices
    import SwiftData
    import UIKit

    /// In-memory documents for UI tests, previews and screenshots, chosen with the launch
    /// argument `-fixture <name>`. The data is the golden screens' list (Styling Guidelines 9.1);
    /// nothing here touches the user's store or iCloud.
    enum Fixture: String {
        /// No documents: the first-launch empty state.
        case empty
        /// The list on golden screen 05.
        case documents
        /// Screen 05c: one more invoice, owed in Mexican pesos.
        case currencies
        /// Screen 05f: the same list after the user switched to Quote.
        case quotes
        /// Screen 11e: Rosa Kettering's estimate and its invoice only, so every estimate is invoiced.
        case invoiced
        /// The same, after the user switched to Quote.
        case invoicedQuotes
        /// No documents, with Quote chosen.
        case emptyQuotes

        /// Only the estimates that already have an invoice.
        private var allInvoiced: Bool { self == .invoiced || self == .invoicedQuotes }

        static var requested: Fixture? {
            UserDefaults.standard.string(forKey: "fixture").flatMap(Fixture.init(rawValue:))
        }

        /// `-profile long`: the longest company details a header has to hold (EDIT-06). Invented,
        /// with a 555-01xx phone and .example addresses.
        private static var longProfile: Bool { UserDefaults.standard.string(forKey: "profile") == "long" }

        /// `-profile noContact`: the name and logo with no address, phone or email, so removing the
        /// name and logo leaves nothing that says who sent it (SEND-10). `phoneOnly` and
        /// `websiteOnly`: nothing else at all.
        private static var profileVariant: String? { UserDefaults.standard.string(forKey: "profile") }

        /// The day the golden screens were drawn for: Rosa Kettering's invoice is due in six days.
        static let today = day(12, 12, hour: 12)

        private static func day(_ month: Int, _ day: Int, hour: Int = 9) -> Date {
            Calendar.current.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour))!
        }

        private static let stairLines = [
            LineValues(
                description: "Remove and rebuild lower stair treads", category: .labor, unit: .hours, quantity: 6,
                price: 85, isTaxable: false),
            LineValues(
                description: "Pressure-treated treads", category: .materials, unit: .each, quantity: 4,
                price: Decimal(string: "62.50"), isTaxable: true),
            LineValues(
                description: "Exterior screws and hardware", category: .materials, unit: .flat, quantity: nil,
                price: 60, isTaxable: true),
        ]

        /// An invented mark for the sample business: a tree over a waterline.
        static func sampleLogo() -> Data? {
            let side: CGFloat = 300
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            format.opaque = false
            return UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).pngData { context in
                let ink =
                    UIColor(named: "Ink")?.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light)) ?? .black
                ink.setFill()
                let tree = UIBezierPath()
                for (top, width) in [(40.0, 90.0), (90.0, 130.0), (140.0, 170.0)] {
                    tree.move(to: CGPoint(x: side / 2, y: top))
                    tree.addLine(to: CGPoint(x: side / 2 + width / 2, y: top + 80))
                    tree.addLine(to: CGPoint(x: side / 2 - width / 2, y: top + 80))
                    tree.close()
                }
                tree.fill()
                context.fill(CGRect(x: side / 2 - 9, y: 220, width: 18, height: 30))
                context.fill(CGRect(x: 60, y: 258, width: 180, height: 7))
            }
        }

        func seed(_ context: ModelContext, defaults: ProfileStore.Defaults) {
            guard let profile = try? ProfileStore.current(in: context, defaults: defaults) else { return }
            profile.name = "Brindle Falls Woodworks"
            profile.logoData = Self.sampleLogo()
            profile.logoShapeRaw = "square"
            profile.address = "65 Millrace Ln, Brindle Falls, IA 51734"
            profile.phone = "(515) 555-0163"
            profile.email = "hello@brindlefalls.example"
            profile.website = "brindlefalls.example"
            profile.idNumber1 = "104-2231"
            profile.paymentInstructions = "Zelle to (515) 555-0163, or checks payable to Brindle Falls Woodworks."
            if Self.longProfile {
                profile.name = "Brindle Falls Woodworks and Stair Restoration, Custom Cabinetry and Finish Carpentry"
                profile.phone = "(515) 555-0199 ext. 12345"
                profile.email = "stairs@brindlefallswoodworks.example"
                profile.website = "brindlefallswoodworksandstairs.example"
                profile.idNumber2 = "92-0000417"
            }
            switch Self.profileVariant {
            case "noContact":
                profile.address = ""
                profile.phone = ""
                profile.email = ""
            case "phoneOnly", "websiteOnly":
                let phoneOnly = Self.profileVariant == "phoneOnly"
                profile.name = ""
                profile.logoData = nil
                profile.address = ""
                profile.phone = phoneOnly ? "(515) 555-0163" : ""
                profile.email = ""
                profile.website = phoneOnly ? "" : "brindlefalls.example"
                profile.idNumber1 = ""
                profile.paymentInstructions = ""
            default: break
            }
            if [.quotes, .invoicedQuotes, .emptyQuotes].contains(self) { profile.documentTerm = .quote }
            guard self != .empty, self != .emptyQuotes else {
                try? context.save()
                return
            }
            func day(_ month: Int, _ day: Int, hour: Int = 9) -> Date { Fixture.day(month, day, hour: hour) }

            func add(
                _ kind: DocumentKind, _ number: Int?, _ customer: String, _ job: String, _ total: String,
                state: DocumentState, issued: Date?, end: Date?, activity: Date,
                lines: [LineValues]? = nil, configure: (Document) -> Void = { _ in }
            ) -> Document {
                let document = Document.draft(kind: kind, profile: profile, now: activity)
                document.customerName = customer
                document.jobName = job
                context.insert(document)
                let amount = Decimal(string: total) ?? 0
                document.setFixtureLines(
                    lines ?? [
                        LineValues(
                            description: job, category: .other, unit: .flat, quantity: nil, price: amount,
                            isTaxable: false)
                    ], in: context)
                document.state = state
                if let number {
                    document.number = DocumentNumber(prefix: kind == .estimate ? "EST" : "INV", value: number)
                    document.issuedTerm = kind == .estimate ? .estimate : nil
                    document.finalizedAt = issued
                }
                // Days as the device's calendar reads them, the way finalize stores them.
                document.issueDay = issued.map { CalendarDay($0, calendar: .current) }
                document.endDay = end.map { CalendarDay($0, calendar: .current) }
                document.subtotalAmount = amount
                document.totalAmount = amount
                configure(document)
                document.rebuildSearchText()
                if number != nil {
                    // A finished document carries what it was finalized with, page included (LIFE-01).
                    document.companySnapshot = profile.snapshot
                    document.templateID = profile.templateID
                    document.paperSize = profile.paperSize
                    let source = RenderSource(
                        document: document, profile: profile, provisional: false, now: Fixture.today,
                        calendar: .current, locale: .current)
                    let rendered = DocumentRenderer().rendered(source)
                    document.pdfData = rendered.pdf
                    document.thumbnailData = rendered.thumbnail
                }
                return document
            }

            if !allInvoiced {
                _ = add(
                    .estimate, nil, "José Ortega", "Bathroom tile", "2950", state: .draft, issued: nil, end: nil,
                    activity: day(12, 12))
            }
            let rosaEstimate = add(
                .estimate, 17, "Rosa Kettering", "Back stair repair", "820", state: .accepted,
                issued: day(11, 8), end: day(12, 8), activity: day(11, 8), lines: Fixture.stairLines
            ) {
                $0.address = "803 Sorrel Ct, Brindle Falls"
                $0.acceptedDay = CalendarDay(day(12, 3), calendar: .current)
            }
            _ = add(
                .invoice, 42, "Rosa Kettering", "Back stair repair", "820", state: .unpaid, issued: day(12, 3),
                end: day(12, 18), activity: day(12, 3), lines: Fixture.stairLines
            ) {
                $0.address = "803 Sorrel Ct, Brindle Falls"
                $0.sourceEstimate = rosaEstimate
                $0.sourceEstimateNumberDisplay = "EST-0017"
            }
            guard !allInvoiced else {
                profile.nextEstimateNumber = 18
                profile.nextInvoiceNumber = 43
                try? context.save()
                return
            }
            _ = add(
                .estimate, 18, "Dana Whitfield", "Back deck rebuild", "4310", state: .open,
                issued: day(12, 1, hour: 15), end: day(12, 31), activity: day(12, 1, hour: 15))
            _ = add(
                .invoice, 41, "Hollis Property", "Unit 3B drywall", "1265.50", state: .paid, issued: day(11, 20),
                end: day(12, 5), activity: day(12, 1)
            ) { $0.paidDay = CalendarDay(day(12, 1), calendar: .current) }
            _ = add(
                .invoice, 40, "Ray Okafor", "Water heater swap", "1480", state: .paid, issued: day(11, 12),
                end: day(11, 27), activity: day(11, 24)
            ) { $0.paidDay = CalendarDay(day(11, 24), calendar: .current) }
            _ = add(
                .invoice, 39, "Pat Lindqvist", "Fence repair, 88 Elder Row", "640", state: .unpaid,
                issued: day(11, 10), end: day(11, 25), activity: day(11, 10)
            ) { $0.notes = "50% deposit received Nov 10." }
            _ = add(
                .estimate, 16, "Lena Park", "Porch railing", "1120", state: .declined, issued: day(11, 6),
                end: day(12, 6), activity: day(11, 9)
            ) { $0.declinedDay = CalendarDay(day(11, 30), calendar: .current) }
            _ = add(
                .estimate, 15, "Hollis Property", "Unit 3B drywall", "1265.50", state: .accepted,
                issued: day(11, 4), end: day(12, 4), activity: day(11, 5)
            ) { $0.acceptedDay = CalendarDay(day(11, 18), calendar: .current) }

            if self == .currencies {
                _ = add(
                    .invoice, 44, "Lucía Ramírez", "Kitchen cabinets, Monterrey", "12500", state: .unpaid,
                    issued: day(12, 5), end: day(12, 20), activity: day(12, 5)
                ) { $0.currencyCode = "MXN" }
            }
            // The documents above are what is used; these are only where counting goes on (NUM-06).
            profile.nextEstimateNumber = 19
            profile.nextInvoiceNumber = self == .currencies ? 45 : 43
            try? context.save()
        }
    }

    extension Document {
        fileprivate func setFixtureLines(_ values: [LineValues], in context: ModelContext) {
            var items: [LineItem] = []
            for (position, value) in values.enumerated() {
                let item = LineItem()
                item.position = position
                item.values = value
                context.insert(item)
                items.append(item)
            }
            lines = items
        }
    }
#endif
