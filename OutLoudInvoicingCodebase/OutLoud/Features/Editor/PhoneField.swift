import OutLoudDomain
import SwiftUI
import UIKit

/// The customer phone field on the page (EDIT-04) and the company phone in Settings (PROF-02). A
/// UIKit field, because the text is reshaped on every key and a SwiftUI field that is rewritten
/// while it is being typed in loses digits.
struct PhoneField: UIViewRepresentable {
    @Binding var text: String
    @Binding var isEditing: Bool
    let prompt: String
    let label: String
    let format: (String) -> String
    var textColor = UIColor(Palette.paperInk)
    var alignment = NSTextAlignment.natural
    var identifier = "field-phone"

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.keyboardType = .phonePad
        field.textContentType = .telephoneNumber
        field.font = .preferredFont(forTextStyle: .body)
        field.adjustsFontForContentSizeCategory = true
        field.textColor = textColor
        field.textAlignment = alignment
        field.placeholder = prompt
        field.accessibilityLabel = label
        field.accessibilityIdentifier = identifier
        field.delegate = context.coordinator
        field.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .editingChanged)
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        // The phone pad has no return key and no bar over it: on the page the editor's checkmark,
        // a tap on the page or a scroll ends editing (EDIT-02); in Settings, a scroll.
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        context.coordinator.parent = self
        if field.text != text { field.text = text }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextField, context: Context) -> CGSize? {
        CGSize(width: proposal.width ?? uiView.intrinsicContentSize.width, height: uiView.intrinsicContentSize.height)
    }

    @MainActor
    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: PhoneField

        init(_ parent: PhoneField) { self.parent = parent }

        @objc func changed(_ field: UITextField) {
            let typed = field.text ?? ""
            let shaped = TextRules.limited(parent.format(typed), to: TextLimit.contact)
            // Setting the text puts the cursor at the end, where the next digit belongs.
            if shaped != typed { field.text = shaped }
            parent.text = shaped
        }

        func textFieldDidBeginEditing(_ textField: UITextField) { parent.isEditing = true }
        func textFieldDidEndEditing(_ textField: UITextField) { parent.isEditing = false }
    }
}
