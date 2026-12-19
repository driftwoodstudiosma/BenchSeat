import Foundation
import OutLoudDomain
import SwiftData

/// Every model follows the CloudKit rules in Technical Design 5.2: a default or an optional on
/// every property, no unique constraints, optional relationships with inverses, enums stored as
/// raw strings so a value from a newer app version still decodes.
public enum SchemaV1: VersionedSchema {
    public static let versionIdentifier = Schema.Version(1, 0, 0)
    public static var models: [any PersistentModel.Type] {
        [Document.self, LineItem.self, CompanyProfile.self]
    }

    @Model public final class Document {
        #Index<Document>([\.lastActivityAt], [\.modifiedAt], [\.kindRaw, \.numberValue], [\.stateRaw])

        public var id: UUID = UUID()
        public var kindRaw: String = DocumentKind.estimate.rawValue
        public var issuedTermRaw: String?
        public var stateRaw: String = DocumentState.draft.rawValue
        public var stateBeforeDeletionRaw: String?

        public var numberPrefix: String?
        public var numberValue: Int?
        public var version: Int = 1
        public var duplicateNumberFlag: Bool = false

        public var customerName: String = ""
        public var jobName: String = ""
        public var address: String = ""
        public var customerPhone: String = ""
        public var customerEmail: String = ""
        public var notes: String = ""
        public var searchText: String = ""
        public var primarySearchText: String = ""

        public var createdAt: Date = Date()
        public var modifiedAt: Date = Date()
        public var lastActivityAt: Date = Date()
        /// The document's own dates are calendar days, stored as 20261218 (`CalendarDay`).
        public var issueDayRaw: Int?
        public var dueDayRaw: Int?
        public var validUntilDayRaw: Int?
        public var paidDayRaw: Int?
        public var acceptedDayRaw: Int?
        public var declinedDayRaw: Int?
        /// Retired December 18: the same six dates as moments, kept only so a store from an
        /// earlier test build keeps its dates (`LegacyDates`). Removed at the schema review
        /// before the production CloudKit schema is deployed.
        var issueDate: Date?
        var dueDate: Date?
        var validUntil: Date?
        public var termsData: Data?
        public var endDatePickedByUser: Bool = false
        public var finalizedAt: Date?
        var paidAt: Date?
        var acceptedAt: Date?
        var declinedAt: Date?
        public var voidedAt: Date?
        public var deletedAt: Date?

        public var currencyCode: String = "USD"
        public var paperSizeRaw: String = PaperSize.letter.rawValue
        public var templateID: String = "classic"
        public var taxRate: Decimal?
        public var taxLabel: String?
        public var taxFromOriginal: Bool = false
        /// An invoice draft from an estimate has answered whether it uses the estimate's tax or
        /// the current setting, so the question is not asked again.
        public var sourceTaxSettled: Bool = false
        public var reissuedAs: UUID?
        public var companySnapshotData: Data?

        public var subtotalAmount: Decimal = 0
        public var taxAmount: Decimal = 0
        public var totalAmount: Decimal = 0

        @Attribute(.externalStorage) public var pdfData: Data?
        @Attribute(.externalStorage) public var thumbnailData: Data?

        @Relationship(deleteRule: .cascade, inverse: \LineItem.document)
        public var lines: [LineItem]? = []
        @Relationship(inverse: \Document.versions) public var previousVersion: Document?
        public var versions: [Document]? = []
        @Relationship(inverse: \Document.invoicesFromThis) public var sourceEstimate: Document?
        public var invoicesFromThis: [Document]? = []
        public var sourceEstimateNumberDisplay: String?

        public init() {}
    }

    @Model public final class LineItem {
        public var id: UUID = UUID()
        public var position: Int = 0
        public var itemDescription: String = ""
        public var categoryRaw: String = LineCategory.labor.rawValue
        public var unitRaw: String = LineUnit.hours.rawValue
        public var quantity: Decimal?
        public var price: Decimal?
        public var isTaxable: Bool = false
        public var addedByVoice: Bool = false
        public var needsNumberCheck: Bool = false
        public var document: Document?

        public init() {}
    }

    @Model public final class CompanyProfile {
        public var singletonKey: String = "company"
        public var name: String = ""
        public var address: String = ""
        public var phone: String = ""
        public var email: String = ""
        public var website: String = ""
        public var idLabel1: String = "Lic."
        public var idNumber1: String = ""
        public var idLabel2: String = "Tax ID"
        public var idNumber2: String = ""
        public var paymentInstructions: String = ""
        @Attribute(.externalStorage) public var logoData: Data?
        public var logoShapeRaw: String = "square"
        public var templateID: String = "classic"
        public var paperSizeRaw: String = PaperSize.letter.rawValue
        public var currencyCode: String?
        public var invoiceTermsData: Data?
        public var estimateValidityData: Data?
        public var taxSettingsData: Data?
        public var estimatePrefix: String = "EST"
        public var estimatePrefixIsDefault: Bool = true
        public var documentTermRaw: String = DocumentTerm.estimate.rawValue
        public var invoicePrefix: String = "INV"
        public var laborWordRaw: String = LaborWord.labor.rawValue
        public var remindMissingCustomer: Bool = true
        public var nextEstimateNumber: Int = 1
        public var nextInvoiceNumber: Int = 1
        /// When each Next Number last changed, by Settings or by a finalize: in sync the later
        /// change wins (NUM-06).
        public var nextEstimateNumberEditedAt: Date?
        public var nextInvoiceNumberEditedAt: Date?
        /// The numbers of documents removed for good, encoded as one value (NUM-06).
        public var retiredNumbersData: Data?
        public var editedAt: Date = Date()

        public init() {}
    }
}

// The rest of the code names the current version only through these, so a future SchemaV2
// freezes V1 by construction (Technical Design 5.5).
public typealias Document = SchemaV1.Document
public typealias LineItem = SchemaV1.LineItem
public typealias CompanyProfile = SchemaV1.CompanyProfile

public enum OutLoudMigrationPlan: SchemaMigrationPlan {
    public static var schemas: [any VersionedSchema.Type] { [SchemaV1.self] }
    public static var stages: [MigrationStage] { [] }
}
