import Foundation
import OutLoudDomain
import SwiftData
import Testing

@testable import OutLoudPersistence

@Suite("Schema (DATA-01 to DATA-03, Technical Design 5.2)")
struct SchemaTests {
    let schema = Schema(versionedSchema: SchemaV1.self)

    @Test("Version 1 holds exactly Document, LineItem and CompanyProfile")
    func models() {
        #expect(Set(schema.entities.map(\.name)) == ["Document", "LineItem", "CompanyProfile"])
        #expect(SchemaV1.versionIdentifier == Schema.Version(1, 0, 0))
        #expect(OutLoudMigrationPlan.schemas.count == 1 && OutLoudMigrationPlan.stages.isEmpty)
    }

    @Test("iCloud rule: every stored property is optional or has a default, and none is unique")
    func attributes() {
        for entity in schema.entities {
            for attribute in entity.attributes {
                #expect(
                    attribute.isOptional || attribute.defaultValue != nil,
                    "\(entity.name).\(attribute.name) needs a default or to be optional")
                #expect(!attribute.isUnique, "\(entity.name).\(attribute.name) must not be unique")
            }
            #expect(entity.uniquenessConstraints.isEmpty)
        }
    }

    @Test("iCloud rule: every relationship is optional, has an inverse and never denies deletion")
    func relationships() {
        var count = 0
        for entity in schema.entities {
            for relationship in entity.relationships {
                count += 1
                #expect(relationship.isOptional, "\(entity.name).\(relationship.name) must be optional")
                #expect(relationship.inverseName != nil, "\(entity.name).\(relationship.name) needs an inverse")
                #expect(relationship.deleteRule != .deny)
            }
        }
        #expect(count == 6)
    }

    @Test("Large data is kept outside the database rows")
    func externalStorage() throws {
        let document = try #require(schema.entities.first { $0.name == "Document" })
        let profile = try #require(schema.entities.first { $0.name == "CompanyProfile" })
        for name in ["pdfData", "thumbnailData"] {
            #expect(document.attributesByName[name]?.options.contains(.externalStorage) == true)
        }
        #expect(profile.attributesByName["logoData"]?.options.contains(.externalStorage) == true)
    }

    @Test("The schema review gate: every field the 2.0 release needs is in version 1")
    func reviewGate() throws {
        func names(_ entity: String) throws -> Set<String> {
            let found = try #require(schema.entities.first { $0.name == entity })
            return Set(found.attributes.map(\.name) + found.relationships.map(\.name))
        }
        let document: Set<String> = [
            "id", "kindRaw", "issuedTermRaw", "stateRaw", "stateBeforeDeletionRaw", "numberPrefix", "numberValue",
            "version", "duplicateNumberFlag", "customerName", "jobName", "address", "customerPhone", "customerEmail",
            "notes", "searchText", "primarySearchText", "createdAt", "modifiedAt", "lastActivityAt",
            "issueDayRaw", "dueDayRaw", "validUntilDayRaw", "paidDayRaw", "acceptedDayRaw", "declinedDayRaw",
            "sourceTaxSettled",
            // Retired December 18, kept until the schema review before release (`LegacyDates`).
            "issueDate",
            "dueDate", "validUntil", "termsData", "endDatePickedByUser", "finalizedAt", "paidAt", "acceptedAt",
            "declinedAt", "voidedAt", "deletedAt", "currencyCode", "paperSizeRaw", "templateID", "taxRate", "taxLabel",
            "taxFromOriginal", "reissuedAs", "companySnapshotData", "subtotalAmount", "taxAmount", "totalAmount",
            "pdfData", "thumbnailData", "lines", "previousVersion", "versions", "sourceEstimate", "invoicesFromThis",
            "sourceEstimateNumberDisplay",
        ]
        let lineItem: Set<String> = [
            "id", "position", "itemDescription", "categoryRaw", "unitRaw", "quantity", "price", "isTaxable",
            "addedByVoice", "needsNumberCheck", "document",
        ]
        let profile: Set<String> = [
            "singletonKey", "name", "address", "phone", "email", "website", "idLabel1", "idNumber1", "idLabel2",
            "idNumber2", "paymentInstructions", "logoData", "logoShapeRaw", "templateID", "paperSizeRaw",
            "currencyCode", "invoiceTermsData", "estimateValidityData", "taxSettingsData", "estimatePrefix",
            "estimatePrefixIsDefault", "documentTermRaw", "invoicePrefix", "laborWordRaw", "remindMissingCustomer",
            "nextEstimateNumber", "nextInvoiceNumber", "nextEstimateNumberEditedAt", "nextInvoiceNumberEditedAt",
            "retiredNumbersData", "editedAt",
        ]
        #expect(try names("Document") == document)
        #expect(try names("LineItem") == lineItem)
        #expect(try names("CompanyProfile") == profile)
    }

    @Test("A value from a newer app version decodes to a safe fallback instead of crashing")
    func unknownRawValues() {
        let document = Document()
        document.stateRaw = "archived"
        document.kindRaw = "receipt"
        #expect(document.state == .draft && document.kind == .estimate)
        let item = LineItem()
        item.categoryRaw = "travel"
        item.unitRaw = "miles"
        #expect(item.category == .other && item.unit == .flat)
    }

    @Test("Decimals, lines and typed values survive a save to a file and a reopen")
    func fileRoundTrip() throws {
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString)/OutLoud.store")
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let id: UUID
        do {
            let context = ModelContext(try StoreFactory.make(mode: .deviceOnly, url: url))
            let draft = Document()
            draft.kind = .invoice
            draft.paymentTerms = .days(7)
            context.insert(draft)
            draft.setLines(sampleLines + [line("Odd cents", qty: "0.333", price: "62.505")], in: context)
            draft.refreshDerived(settings: .initial(label: "Sales tax"))
            try context.save()
            id = draft.id
        }
        let context = ModelContext(try StoreFactory.make(mode: .deviceOnly, url: url))
        let reopened = try #require(try context.fetch(DocumentQueries.byID(id)).first)
        #expect(reopened.kind == .invoice && reopened.paymentTerms == .days(7))
        #expect(reopened.lineValues == sampleLines + [line("Odd cents", qty: "0.333", price: "62.505")])
        #expect(reopened.totalAmount == dec("840.81"))
    }

    @Test("Use iCloud without a container name fails loudly, never as a silent local store")
    func iCloudNeedsContainer() {
        #expect(throws: StoreError.missingCloudContainer) { try StoreFactory.make(mode: .iCloud) }
    }
}
