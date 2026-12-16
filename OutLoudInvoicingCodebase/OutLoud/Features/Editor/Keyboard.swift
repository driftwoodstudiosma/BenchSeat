import UIKit

enum Keyboard {
    /// Puts the keyboard away whichever field has it, from the page's Done or the line sheet's Hide Keyboard.
    static func dismiss() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
