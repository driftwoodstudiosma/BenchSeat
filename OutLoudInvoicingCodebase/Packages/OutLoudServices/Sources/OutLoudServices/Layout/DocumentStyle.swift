import OutLoudDomain
import UIKit

/// A fixed color on a document. Never read from the trait collection, so dark mode cannot
/// change a PDF (PDF-07).
public struct InkColor: Hashable, Sendable {
    public let red: Double
    public let green: Double
    public let blue: Double

    public init(hex: UInt32) {
        red = Double((hex >> 16) & 0xFF) / 255
        green = Double((hex >> 8) & 0xFF) / 255
        blue = Double(hex & 0xFF) / 255
    }

    public var uiColor: UIColor { UIColor(red: red, green: green, blue: blue, alpha: 1) }
}

/// The look every template and the editor page share (Styling Guidelines 10.1, TD-08).
public struct DocumentStyle: Hashable, Sendable {
    public var regularFont = "Arimo-Regular"
    public var boldFont = "Arimo-Bold"

    public var ink = InkColor(hex: 0x111111)
    public var secondary = InkColor(hex: 0x444444)
    public var hairline = InkColor(hex: 0xCFCFCF)
    public var stone = InkColor(hex: 0xECEAE6)
    /// Preview only: the note beside a number the draft has not been given yet (SEND-01).
    public var provisional = InkColor(hex: 0x7A5410)
    public var paidStamp = InkColor(hex: 0x1E6B47)
    public var voidStamp = InkColor(hex: 0xB42318)
    /// A neutral gray: a printed draft is not a status, only a warning that it is not final.
    public var draftStamp = InkColor(hex: 0x5F5F5F)

    public var sideMargin: CGFloat = 44
    public var topMargin: CGFloat = 40
    public var bottomMargin: CGFloat = 36

    public var companyNameSize: CGFloat = 15
    public var titleSize: CGFloat = 22
    public var smallSize: CGFloat = 9.5
    public var labelSize: CGFloat = 9
    public var lineSize: CGFloat = 10.5
    public var detailSize: CGFloat = 8.5
    public var bandSize: CGFloat = 12
    public var statementTotalSize: CGFloat = 26
    public var continuationSize: CGFloat = 10
    public var pageNumberSize: CGFloat = 8
    public var smallLineHeight: CGFloat = 1.4

    public var ruleWeight: CGFloat = 1
    public var hairlineWeight: CGFloat = 0.5
    public var logoHeight: CGFloat = 36

    public init() {}

    public static let standard = DocumentStyle()
}

extension PaperSize {
    /// Points, 72 to the inch.
    public var pointSize: CGSize {
        switch self {
        case .letter: CGSize(width: 612, height: 792)
        case .a4: CGSize(width: 595, height: 842)
        }
    }
}

/// How one run of text is set. Measuring and drawing build the same attributed string from
/// this, so a measured height can never disagree with what is drawn (TD-08).
public struct TextStyle: Hashable, Sendable {
    public enum Alignment: Sendable { case leading, trailing, center }

    public var isBold: Bool
    public var size: CGFloat
    public var color: InkColor
    public var alignment: Alignment
    public var lineHeight: CGFloat

    public init(
        isBold: Bool = false, size: CGFloat, color: InkColor, alignment: Alignment = .leading, lineHeight: CGFloat = 1
    ) {
        self.isBold = isBold
        self.size = size
        self.color = color
        self.alignment = alignment
        self.lineHeight = lineHeight
    }

    func aligned(_ alignment: Alignment) -> TextStyle {
        var copy = self
        copy.alignment = alignment
        return copy
    }
}

enum TextSetter {
    static func attributed(_ text: String, _ style: TextStyle, fonts: DocumentStyle) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakMode = .byWordWrapping
        paragraph.lineHeightMultiple = style.lineHeight
        // Natural leading keeps right-to-left names reading from the right; an explicit side
        // is used only where a column must hug an edge.
        switch style.alignment {
        case .leading: paragraph.alignment = .natural
        case .trailing: paragraph.alignment = .right
        case .center: paragraph.alignment = .center
        }
        return NSAttributedString(
            string: text,
            attributes: [
                .font: DocumentFonts.font(bold: style.isBold, size: style.size, style: fonts),
                .foregroundColor: style.color.uiColor,
                .paragraphStyle: paragraph,
            ])
    }

    static let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]

    /// Height of the text wrapped to a width, rounded up to a whole point.
    static func height(_ text: String, _ style: TextStyle, width: CGFloat, fonts: DocumentStyle) -> CGFloat {
        guard !text.isEmpty else { return 0 }
        let bounds = attributed(text, style, fonts: fonts).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude), options: options, context: nil)
        return bounds.height.rounded(.up)
    }

    static func width(_ text: String, _ style: TextStyle, fonts: DocumentStyle) -> CGFloat {
        attributed(text, style, fonts: fonts).size().width.rounded(.up)
    }

    /// How many UTF-16 units of the text, from `location`, fit in a box. Used only to carry a
    /// block taller than a page onto the next one (PDF-05).
    static func fittingLength(
        _ text: NSAttributedString, from location: Int, width: CGFloat, height: CGFloat
    ) -> Int {
        let setter = CTFramesetterCreateWithAttributedString(text)
        let path = CGPath(rect: CGRect(x: 0, y: 0, width: width, height: height), transform: nil)
        let frame = CTFramesetterCreateFrame(setter, CFRange(location: location, length: 0), path, nil)
        return CTFrameGetVisibleStringRange(frame).length
    }
}
