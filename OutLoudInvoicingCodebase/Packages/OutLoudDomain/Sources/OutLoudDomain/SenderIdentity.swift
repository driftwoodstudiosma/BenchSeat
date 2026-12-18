import Foundation

/// Whether anything on a document says who sent it (SEND-10, EDIT-06; owner, December 18).
/// A website, ID numbers and payment instructions alone don't count: they rarely say who you
/// are. Values are the profile's as stored; spaces alone are nothing.
public enum SenderIdentity {
    public static func isIdentified(name: String, hasLogo: Bool, address: String, phone: String, email: String)
        -> Bool
    {
        hasLogo
            || [name, address, phone, email].contains {
                !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            }
    }
}
