import Foundation

public enum Operation: Sendable {
    case add, subtract, multiply, divide

    /// Returns nil if the result is undefined or too large to represent.
    func apply(_ left: Decimal, _ right: Decimal) -> Decimal? {
        var left = left, right = right, result = Decimal()
        let status = switch self {
        case .add: NSDecimalAdd(&result, &left, &right, .plain)
        case .subtract: NSDecimalSubtract(&result, &left, &right, .plain)
        case .multiply: NSDecimalMultiply(&result, &left, &right, .plain)
        case .divide: NSDecimalDivide(&result, &left, &right, .plain)
        }
        switch status {
        case .noError, .lossOfPrecision: return result
        case .underflow: return 0
        default: return nil
        }
    }
}

public enum Key: Hashable, Sendable {
    case digit(Int)
    case decimalPoint
    case operation(Operation)
    case equals
    case clear
    case backspace
}

/// The calculator's state, independent of any UI.
///
/// Evaluates left to right, with no operator precedence.
public struct Calculator {
    static let maxDigits = 12

    /// The number being typed, or nil when the display shows a result.
    private var entry: String?
    /// The running result, kept at full precision.
    private var result: Decimal = 0
    private var pending: Operation?
    private var isError = false

    public init() {}

    public var display: String {
        isError ? "Error" : entry ?? Self.format(result)
    }

    public mutating func press(_ key: Key) {
        if isError {
            switch key {
            case .digit, .decimalPoint, .clear: self = Calculator()
            case .operation, .equals, .backspace: return
            }
        }

        switch key {
        case .digit(let digit):
            append(digit)
        case .decimalPoint:
            let current = entry ?? "0"
            if !current.contains(".") { entry = current + "." }
        case .operation(let operation):
            evaluate()
            pending = operation
        case .equals:
            evaluate()
            pending = nil
        case .clear:
            self = Calculator()
        case .backspace:
            guard let current = entry else { return }
            entry = current.count > 1 ? String(current.dropLast()) : "0"
        }
    }

    private mutating func append(_ digit: Int) {
        let current = entry ?? "0"
        if current == "0" {
            entry = String(digit)
        } else if current.filter(\.isNumber).count < Self.maxDigits {
            entry = current + String(digit)
        }
    }

    /// Folds the typed number, if there is one, into the running result.
    private mutating func evaluate() {
        guard let text = entry, let value = Decimal(string: text, locale: Locale(identifier: "en_US_POSIX"))
        else { return }
        entry = nil
        if let pending {
            guard let newResult = pending.apply(result, value) else {
                isError = true
                return
            }
            result = newResult
        } else {
            result = value
        }
    }

    // MARK: - Formatting

    /// Rounds to fit the display, using scientific notation for extreme values.
    static func format(_ value: Decimal) -> String {
        if value.isZero { return "0" }

        let power = powerOfTen(value)
        if power >= -6 {
            // Cap the decimal places so small numbers still fit.
            let rounded = round(value, places: min(maxDigits, maxDigits - 1 - power))
            if powerOfTen(rounded) < maxDigits { return rounded.description }
        }

        let rounded = round(value, places: 7 - power)
        // Built from the digits because huge values keep trailing zeros that
        // NSDecimalCompact does not remove.
        var digits = rounded.significand.description
        while digits.count > 1, digits.last == "0" { digits.removeLast() }
        if digits.count > 1 { digits.insert(".", at: digits.index(after: digits.startIndex)) }
        let sign = rounded.sign == .minus ? "-" : ""
        return "\(sign)\(digits)e\(powerOfTen(rounded))"
    }

    /// The exponent the value would have in scientific notation.
    private static func powerOfTen(_ value: Decimal) -> Int {
        value.significand.description.count - 1 + value.exponent
    }

    private static func round(_ value: Decimal, places: Int) -> Decimal {
        var value = value, rounded = Decimal()
        NSDecimalRound(&rounded, &value, places, .plain)
        NSDecimalCompact(&rounded)
        return rounded
    }
}
