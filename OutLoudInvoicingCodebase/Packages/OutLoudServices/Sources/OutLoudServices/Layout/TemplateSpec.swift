import Foundation

/// A template is data, not a code path (PDF-01). Adding one means adding a spec and its tests.
public struct TemplateSpec: Hashable, Sendable, Identifiable {
    public enum Header: Sendable {
        /// Logo and company block at the left, title with labelled number and dates at the right.
        case blocks
        /// Everything on one row.
        case singleRow

        /// The column at the right for the title, number and dates. The company block has the rest.
        var documentWidth: CGFloat {
            switch self {
            case .blocks: 170
            case .singleRow: 210
            }
        }
    }

    /// The space between the company block and the document column.
    static let headerGap: CGFloat = 16

    public enum LineTable: Sendable {
        /// Description, Qty, Rate, Amount.
        case columns
        /// Description and Amount, with a detail line under each description.
        case detailLine
    }

    public var id: String
    public var header: Header
    public var lineTable: LineTable
    /// The Stone block under the header with the customer and the total in large type.
    public var showsSummaryBlock: Bool
    public var style: DocumentStyle

    public init(
        id: String, header: Header, lineTable: LineTable, showsSummaryBlock: Bool, style: DocumentStyle = .standard
    ) {
        self.id = id
        self.header = header
        self.lineTable = lineTable
        self.showsSummaryBlock = showsSummaryBlock
        self.style = style
    }

    public static let classic = TemplateSpec(
        id: "classic", header: .blocks, lineTable: .columns, showsSummaryBlock: false)
    public static let compact = TemplateSpec(
        id: "compact", header: .singleRow, lineTable: .detailLine, showsSummaryBlock: false)
    public static let statement = TemplateSpec(
        id: "statement", header: .blocks, lineTable: .columns, showsSummaryBlock: true)

    public static let all: [TemplateSpec] = [.classic, .compact, .statement]

    /// An ID this build does not know (written by a newer version) draws as Classic.
    public static func named(_ id: String) -> TemplateSpec {
        all.first { $0.id == id } ?? .classic
    }
}
