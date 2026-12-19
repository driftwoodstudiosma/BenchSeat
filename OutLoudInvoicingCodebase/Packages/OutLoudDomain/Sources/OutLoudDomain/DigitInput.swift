import Foundation

/// One reading of digits for every number field (quantity, price, tax rate, custom days, Next
/// Number): a digit in any script counts as its value, so a keyboard that types ٤٣ or ４３ gives 43.
public enum DigitInput {
    /// The text with every digit written as 0 to 9. Everything else is left as it was.
    public static func western(_ text: String) -> String {
        String(
            text.map { character -> Character in
                guard !character.isASCII, character.unicodeScalars.count == 1,
                    character.unicodeScalars.allSatisfy({ $0.properties.generalCategory == .decimalNumber }),
                    let value = character.wholeNumberValue, (0...9).contains(value)
                else { return character }
                return Character(String(value))
            })
    }

    /// Only the digits of the text, as 0 to 9: what a digits-only field keeps of a paste.
    public static func digitsOnly(_ text: String) -> String {
        western(text).filter { $0.isASCII && $0.isNumber }
    }
}
