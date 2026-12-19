import Foundation
import Testing

@testable import OutLoudDomain

@Suite("An invoice's tax against its estimate's (C1)")
struct SourceTaxTests {
    private func estimate(rate: String?, label: String? = "Sales tax") -> SourceEstimateFacts {
        SourceEstimateFacts(
            number: "EST-0019", total: Money(amount: 820, currency: usd), taxRate: rate.map(dec),
            taxLabel: rate == nil ? nil : label, lines: sampleJob)
    }

    private func offer(was: String?, now: String?, nowLabel: String? = "Sales tax", lines: [LineValues] = sampleJob)
        -> SourceTaxOffer?
    {
        SourceTaxOffer(
            estimate: estimate(rate: was), draftLines: lines, currentRate: now.map(dec),
            currentLabel: now == nil ? nil : nowLabel)
    }

    @Test("The same tax, or none on both, asks nothing")
    func agrees() {
        #expect(offer(was: "6", now: "6") == nil)
        #expect(offer(was: nil, now: nil) == nil)
    }

    @Test("A changed rate offers the estimate's rate; the three forms mirror a version draft's")
    func differs() {
        #expect(offer(was: "6", now: "7")?.action == .useRate(6))
        #expect(offer(was: nil, now: "7")?.action == .removeTax)
        #expect(offer(was: "6", now: nil)?.action == .addTax(label: "Sales tax", rate: 6))
        #expect(offer(was: "6", now: "6", nowLabel: "VAT")?.action == .useRate(6))
    }

    @Test("Once the lines are edited the totals no longer correspond, so nothing is offered")
    func editedLines() {
        var lines = sampleJob
        lines[0].quantity = 7
        #expect(offer(was: "6", now: "7", lines: lines) == nil)
        #expect(offer(was: "6", now: "7", lines: Array(sampleJob.reversed())) == nil)
    }
}
