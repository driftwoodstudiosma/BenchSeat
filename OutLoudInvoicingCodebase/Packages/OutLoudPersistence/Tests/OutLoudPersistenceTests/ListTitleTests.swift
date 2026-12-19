import Testing

@testable import OutLoudPersistence

@Suite("The Documents bar's title (LIST-07)")
struct ListTitleTests {
    @Test("Each filter names itself")
    func eachFilter() {
        #expect(ListFilter.all.title(owedOnly: false) == .allDocuments)
        #expect(ListFilter.estimates.title(owedOnly: false) == .estimates)
        #expect(ListFilter.invoices.title(owedOnly: false) == .invoices)
        #expect(ListFilter.drafts.title(owedOnly: false) == .drafts)
    }

    @Test("The owed view is Unpaid Invoices, and the menu checks Invoices")
    func owedView() {
        #expect(ListFilter.invoices.title(owedOnly: true) == .unpaidInvoices)
        #expect(ListFilter.invoices.checked(owedOnly: true) == .invoices)
        #expect(ListFilter.drafts.checked(owedOnly: false) == .drafts)
    }
}
