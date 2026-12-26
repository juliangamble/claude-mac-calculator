import Testing
@testable import CalculatorCore

/// Presses each character in turn and returns the final display.
/// `C` is clear, `<` is backspace, and spaces are ignored.
private func display(after keys: String) throws -> String {
    var calculator = Calculator()
    for character in keys where character != " " {
        let key: Key
        switch character {
        case "+": key = .operation(.add)
        case "-": key = .operation(.subtract)
        case "×": key = .operation(.multiply)
        case "÷": key = .operation(.divide)
        case ".": key = .decimalPoint
        case "=": key = .equals
        case "C": key = .clear
        case "<": key = .backspace
        default: key = .digit(try #require(character.wholeNumberValue))
        }
        calculator.press(key)
    }
    return calculator.display
}

@Test func startsAtZero() {
    #expect(Calculator().display == "0")
}

@Test("Four operations", arguments: [
    ("12 + 30 =", "42"),
    ("12 - 30 =", "-18"),
    ("12 × 30 =", "360"),
    ("30 ÷ 12 =", "2.5"),
])
func operations(keys: String, expected: String) throws {
    #expect(try display(after: keys) == expected)
}

@Test("Behaviour table in plan.md", arguments: [
    ("2 + 3 × 4 =", "20"),
    ("2 + 3 ×", "5"),
    ("0.1 + 0.2 =", "0.3"),
    ("5 + × 3 =", "15"),
    ("1.2.3", "1.23"),
    ("8 ÷ 0 =", "Error"),
    ("8 ÷ 0 +", "Error"),
    ("8 ÷ 0 = 7", "7"),
    ("8 ÷ 0 = 7 + 1 =", "8"),
    ("8 ÷ 0 = C", "0"),
    ("2 + 3 = 7", "7"),
    ("2 + 3 = 7 + 1 =", "8"),
    ("2 + 3 = × 4 =", "20"),
    ("2 + 3 = = =", "5"),
])
func behaviourTable(keys: String, expected: String) throws {
    #expect(try display(after: keys) == expected)
}

@Test("Entering numbers", arguments: [
    ("007", "7"),
    (".5", "0.5"),
    ("5.", "5."),
    ("1.50", "1.50"),
    ("5 + .5 =", "5.5"),
    ("123<", "12"),
    ("1.<", "1"),
    ("1<", "0"),
    ("<", "0"),
    ("12 + 3 = <", "15"),
    ("12 + <", "12"),
    ("12 + 3 C", "0"),
    ("12 + 3 C 4 =", "4"),
    ("5 + =", "5"),
    ("1234567890123", "123456789012"),
])
func entry(keys: String, expected: String) throws {
    #expect(try display(after: keys) == expected)
}

@Test("Results that need rounding", arguments: [
    ("1 ÷ 3 =", "0.333333333333"),
    ("2 ÷ 3 =", "0.666666666667"),
    ("1 ÷ 3 × 3 =", "1"),
    ("100 ÷ 3 =", "33.3333333333"),
    ("999999999999 + 1 =", "1e12"),
    ("999999999999 × 999999999999 =", "1e24"),
    ("1 ÷ 800000000000 =", "1.25e-12"),
    ("0 - 5 ÷ 400000000000 =", "-1.25e-11"),
    ("999999999999 × 123 =", "1.23e14"),
    ("2 - 5 = × 0 =", "0"),
])
func rounding(keys: String, expected: String) throws {
    #expect(try display(after: keys) == expected)
}

/// `Decimal` tops out near 1e165, so the 14th factor is the one that overflows.
@Test("Overflow is an error, not a crash", arguments: [
    (12, "1e156"),
    (13, "Error"),
])
func overflow(multiplications: Int, expected: String) throws {
    let keys = "999999999999" + String(repeating: "× 999999999999", count: multiplications) + "="
    #expect(try display(after: keys) == expected)
}

@Test("Keyboard characters", arguments: [
    ("7", Key.digit(7)),
    (".", .decimalPoint),
    ("+", .operation(.add)),
    ("-", .operation(.subtract)),
    ("*", .operation(.multiply)),
    ("/", .operation(.divide)),
    ("=", .equals),
    ("\r", .equals),
    ("\u{3}", .equals),
    ("\u{1B}", .clear),
    ("\u{7F}", .backspace),
    ("a", nil),
    ("٣", nil),
] as [(Character, Key?)])
func keyboard(character: Character, expected: Key?) {
    #expect(Key(character) == expected)
}
