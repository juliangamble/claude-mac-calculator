extension Key {
    /// Maps a typed character to a key, or returns nil if it has no meaning here.
    public init?(_ character: Character) {
        switch character {
        case "0"..."9":
            guard let digit = character.wholeNumberValue else { return nil }
            self = .digit(digit)
        case ".": self = .decimalPoint
        case "+": self = .operation(.add)
        case "-": self = .operation(.subtract)
        case "*": self = .operation(.multiply)
        case "/": self = .operation(.divide)
        case "=", "\r", "\u{3}": self = .equals  // Return, and Enter on a keypad
        case "\u{1B}": self = .clear  // Escape
        case "\u{8}", "\u{7F}": self = .backspace
        default: return nil
        }
    }
}
