import SwiftUI

/// Coastal Deep (Styling Guidelines section 5). The only place the app's colors are named:
/// views never use color literals (VIS-01), and document colors live in the PDF templates.
enum Palette {
    static let ink = Color(ColorResource.ink)
    static let accent = Color(ColorResource.accent)
    static let tint = Color(ColorResource.tint)
    static let background = Color(ColorResource.background)
    static let card = Color(ColorResource.card)
    static let separator = Color(ColorResource.separator)
    static let secondary = Color(ColorResource.secondary)
    static let paid = Color(ColorResource.paid)
    static let paidFill = Color(ColorResource.paidFill)
    static let due = Color(ColorResource.due)
    static let dueFill = Color(ColorResource.dueFill)
    static let overdue = Color(ColorResource.overdue)
    static let overdueFill = Color(ColorResource.overdueFill)
    static let danger = Color(ColorResource.danger)
    static let segmentSelected = Color(ColorResource.segmentSelected)
}
