## 25. Data model

The model below summarizes the SwiftData schema. The schema in Technical Design section 5.3 is the current one and wins where the two differ. Every attribute is optional or has a default, as CloudKit requires.

#### Document

| Attribute | Type | Notes |
| --- | --- | --- |
| id | UUID | Stable identity |
| type | enum: estimate, invoice |  |
| state | enum (see 9.1) | Overdue and Expired are calculated, not stored |
| number | Int, optional | Assigned at finalize |
| prefix | String, optional | Captured at finalize |
| version | Int, default 1 | v2 and later; version 1 shows no label |
| previousVersion | Document, optional | The replaced original |
| sourceEstimate | Document, optional | For invoices created from an estimate |
| customerName, jobName, address, customerPhone, customerEmail | String | All optional |
| notes | String | Printed when not blank |
| issueDay, dueDay, validUntilDay | Calendar day, optional | One year-month-day number each; never moves with the time zone (DATE-05). Date values until 1.84 |
| endDatePickedByUser | Bool, default false | True once the user picks a due or valid-until date or the special choice; Reset sets it back to false. When false, finalize works the date out again from the issue date (DATE-02, DATE-04) |
| createdAt, modifiedAt, finalizedAt, voidedAt, deletedAt | Date, optional | Moments |
| paidDay, acceptedDay, declinedDay | Calendar day, optional | The day each status was set; the paid day can be changed with Paid On… (LIFE-11, DATE-05). paidAt, acceptedAt and declinedAt until 1.84 |
| currencyCode | String | Set when the document is created and never changed (MONEY-03) |
| paperSize, templateID | String | Captured at finalize |
| taxRate, taxLabel | Decimal and String, optional | Captured per document |
| companySnapshot | Encoded data, optional | Profile values at finalize |
| pdfData, thumbnailData | Data, external storage | Finalized only; drafts cache thumbnails locally |
| subtotalAmount, taxAmount, totalAmount | Decimal, default 0 | Written at finalize and kept current on drafts, so lists, Owed to you and export never load lines |
| lastActivityAt | Date | List order (LIST-09) |
| searchText, primarySearchText | String | Folded text for search (LIST-08) |
| issuedTerm | enum: estimate, quote, optional | The word the document was finalized with (TERM-05) |
| taxFromOriginal | Bool, default false | A new version keeps its original's tax (LIFE-04), and an invoice draft holds the tax it took from its estimate (NEW-05) |
| sourceTaxSettled | Bool, default false | The line about the estimate's tax was answered on this invoice draft (NEW-05) |
| reissuedAs | UUID, optional | The copy made by Reissue with a new number (NUM-05) |
| lines | to-many LineItem, cascade delete | Ordered by position |

#### LineItem

| Attribute | Type | Notes |
| --- | --- | --- |
| id | UUID | Stable while editing; new on copy |
| position | Int | Zero-based order |
| itemDescription | String |  |
| category | enum: labor, materials, other | Shown as Labor or Time by the setting (TERM-10, TERM-13) |
| unit | enum: hours, days, each, feet, squareFeet, flat | Allowed values depend on category (LINE-11) |
| quantity | Decimal, optional | Ignored when unit is flat |
| price | Decimal, optional |  |
| isTaxable | Bool, default false |  |
| addedByVoice | Bool, default false | Cleared when checked |
| needsNumberCheck | Bool, default false | Check this number, until confirmed (VOICE-62) |
| document | Document, optional | Inverse of lines |

#### CompanyProfile (single record, fixed id)

| Attribute | Type | Notes |
| --- | --- | --- |
| name, address, phone, email, website, paymentInstructions | String | All optional |
| idLabel1, idNumber1, idLabel2, idNumber2 | String | Labels default to Lic. and Tax ID; a row prints only when its number is filled (PROF-02) |
| logoData, logoShape | Data (external), enum: square, wide | From the cropper |
| templateID, paperSize, currencyCode | String | Defaults for new documents |
| invoiceTermsDays, estimateValidDays | Int, optional | Nil means Due on receipt or no expiry |
| taxEnabled, taxRate, taxLabel, taxableCategories | Bool, Decimal, String, set of categories |  |
| estimatePrefix, invoicePrefix, nextEstimateNumber, nextInvoiceNumber | String, Int |  |
| nextEstimateNumberEditedAt, nextInvoiceNumberEditedAt | Date, optional | When each Next Number last changed, by the user or by a finalize; in a merge the later change wins (NUM-06) |
| retiredNumbers | Set of type, prefix and number; empty by default | Numbers whose last document was removed for good by Delete Now or the 30-day removal; merged by union (NUM-06). The highest-number fields were removed in 1.83 |
| documentTerm, estimatePrefixIsDefault | enum: estimate, quote; Bool | Estimate or Quote and whether the prefix follows it (TERM-02, TERM-04) |
| laborWord | enum: labor, time | Labor or Time (TERM-10) |
| remindMissingCustomer | Bool, default true | Remind If No Customer (SET-03) |
| editedAt | Date | Used to merge duplicates |

---

