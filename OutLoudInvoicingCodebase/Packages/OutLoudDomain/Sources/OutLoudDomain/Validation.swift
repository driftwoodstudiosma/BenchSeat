import Foundation

public enum ValidationIssue: Hashable, Sendable {
    case missingDescription
    case missingPrice
    case invalidPrice
    case quantityNotPositive
    case amountTooLarge

    /// Only these stop Preview and Finalize (VAL-01). The rest leave a line unfinished: noted in
    /// ochre, asked about once at Finalize, never required (VAL-04, SEND-10).
    public var blocks: Bool { self == .invalidPrice || self == .amountTooLarge }
}

/// What a document's lines need before Preview (VAL-01). A missing customer or job detail is
/// never here (VAL-03).
public struct DocumentIssues: Equatable, Sendable {
    public var hasNoLines: Bool
    /// Lines with a blocking problem, by position, each with its blocking issues in a fixed order.
    public var lines: [Int: [ValidationIssue]]
    public var totalTooLarge: Bool
    /// Positions of lines with no description, price or quantity. They never block.
    public var unfinishedLines: [Int] = []

    /// Nothing blocks Preview or Finalize.
    public var isEmpty: Bool { !hasNoLines && lines.isEmpty && !totalTooLarge }
    /// The line Preview scrolls to and opens (VAL-02).
    public var firstProblemLine: Int? { lines.keys.min() }
}

public enum LineValidator {
    public static func issues(for line: LineValues, currency: CurrencyCode) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []
        if line.description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            issues.append(.missingDescription)
        }
        if let price = line.price {
            let allowedFraction = currency.minorUnits == 0 ? 0 : DecimalInput.maxFractionDigits
            if price < 0 || price.fractionDigitCount > allowedFraction { issues.append(.invalidPrice) }
        } else {
            issues.append(.missingPrice)
        }
        if line.unit.usesQuantity, (line.quantity ?? 0) <= 0 {
            issues.append(.quantityNotPositive)
        }
        if line.amount(in: currency).exceedsMaximum {
            issues.append(.amountTooLarge)
        }
        return issues
    }

    public static func documentIssues(
        _ lines: [LineValues], currency: CurrencyCode, taxRate: Decimal?
    ) -> DocumentIssues {
        var problems: [Int: [ValidationIssue]] = [:]
        var unfinished: [Int] = []
        for (index, line) in lines.enumerated() {
            let issues = issues(for: line, currency: currency)
            let blocking = issues.filter(\.blocks)
            if !blocking.isEmpty { problems[index] = blocking }
            if issues.contains(where: { !$0.blocks }) { unfinished.append(index) }
        }
        let total = Totals.compute(lines, currency: currency, taxRate: taxRate).total
        return DocumentIssues(
            hasNoLines: lines.isEmpty, lines: problems, totalTooLarge: total.exceedsMaximum, unfinishedLines: unfinished
        )
    }
}
