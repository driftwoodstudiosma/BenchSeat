import ContactsUI
import SwiftUI

/// Choose from Contacts (EDIT-03): the system picker, which needs no Contacts permission
/// because the app only receives the one person the user picks. Nothing else is read or kept.
struct ContactPicker: UIViewControllerRepresentable {
    @Binding var isPresented: Bool
    /// Name, phone (mobile first) and email of the chosen person; empty where the contact has none.
    let onPick: (String, String, String) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> UIViewController {
        let host = UIViewController()
        host.view.isHidden = true
        return host
    }

    // The picker is presented from a plain controller: hosted directly in a SwiftUI sheet it draws blank.
    func updateUIViewController(_ host: UIViewController, context: Context) {
        context.coordinator.parent = self
        guard isPresented, host.presentedViewController == nil, host.view.window != nil else { return }
        let picker = CNContactPickerViewController()
        picker.delegate = context.coordinator
        host.present(picker, animated: true)
    }

    final class Coordinator: NSObject, CNContactPickerDelegate {
        var parent: ContactPicker

        init(_ parent: ContactPicker) {
            self.parent = parent
        }

        func contactPickerDidCancel(_ picker: CNContactPickerViewController) {
            parent.isPresented = false
        }

        func contactPicker(_ picker: CNContactPickerViewController, didSelect contact: CNContact) {
            let name = CNContactFormatter.string(from: contact, style: .fullName) ?? contact.organizationName
            let mobile = contact.phoneNumbers.first {
                $0.label == CNLabelPhoneNumberMobile || $0.label == CNLabelPhoneNumberiPhone
            }
            let phone = (mobile ?? contact.phoneNumbers.first)?.value.stringValue ?? ""
            let email = contact.emailAddresses.first.map { $0.value as String } ?? ""
            parent.isPresented = false
            parent.onPick(name, phone, email)
        }
    }
}
