import Foundation
import OutLoudDomain

/// The business details a document was finalized with (LIFE-01). The logo is not here: it is
/// already inside the stored PDF and thumbnail, and a copy per document would only cost storage.
public struct CompanySnapshot: Hashable, Codable, Sendable {
    public var name: String
    public var address: String
    public var phone: String
    public var email: String
    public var website: String
    public var idLabel1: String
    public var idNumber1: String
    public var idLabel2: String
    public var idNumber2: String
    public var paymentInstructions: String
    /// The word for the first line category in force at finalize (TERM-14).
    public var laborWord: LaborWord

    public init(
        name: String = "", address: String = "", phone: String = "", email: String = "", website: String = "",
        idLabel1: String = "", idNumber1: String = "", idLabel2: String = "", idNumber2: String = "",
        paymentInstructions: String = "", laborWord: LaborWord = .labor
    ) {
        self.name = name
        self.address = address
        self.phone = phone
        self.email = email
        self.website = website
        self.idLabel1 = idLabel1
        self.idNumber1 = idNumber1
        self.idLabel2 = idLabel2
        self.idNumber2 = idNumber2
        self.paymentInstructions = paymentInstructions
        self.laborWord = laborWord
    }
}
