import UIKit

enum Keyboard {
    /// Puts the keyboard away whichever field has it, so one Done works on the page and in a sheet.
    static func dismiss() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
