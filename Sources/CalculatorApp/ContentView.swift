import CalculatorCore
import SwiftUI

struct ContentView: View {
    @State private var calculator = Calculator()
    @FocusState private var isFocused: Bool

    private static let spacing: CGFloat = 8

    var body: some View {
        VStack(spacing: 12) {
            Text(calculator.display)
                .font(.system(size: 44, weight: .light))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .trailing)
                .accessibilityLabel("Display")
                .accessibilityValue(calculator.display)

            Grid(horizontalSpacing: Self.spacing, verticalSpacing: Self.spacing) {
                GridRow {
                    button("C", .clear, name: "Clear", columns: 2)
                    button("⌫", .backspace, name: "Delete")
                    button("÷", .operation(.divide), name: "Divide")
                }
                GridRow {
                    digits(7...9)
                    button("×", .operation(.multiply), name: "Multiply")
                }
                GridRow {
                    digits(4...6)
                    button("−", .operation(.subtract), name: "Subtract")
                }
                GridRow {
                    digits(1...3)
                    button("+", .operation(.add), name: "Add")
                }
                GridRow {
                    button("0", .digit(0), name: "0", columns: 2)
                    button(".", .decimalPoint, name: "Decimal point")
                    button("=", .equals, name: "Equals")
                }
            }
        }
        .frame(width: CalculatorButtonStyle.width(columns: 4, spacing: Self.spacing))
        .padding(16)
        .fixedSize()
        .focusable()
        .focusEffectDisabled()
        .focused($isFocused)
        .onAppear { isFocused = true }
        .onCopyCommand { [NSItemProvider(object: calculator.display as NSString)] }
        .onKeyPress(phases: [.down, .repeat]) { press in
            // Leave shortcuts such as Command-W to the system.
            guard press.modifiers.isDisjoint(with: [.command, .control, .option]),
                let key = Key(press.key.character) ?? press.characters.first.flatMap(Key.init)
            else { return .ignored }
            calculator.press(key)
            return .handled
        }
    }

    private func digits(_ range: ClosedRange<Int>) -> some View {
        ForEach(range, id: \.self) { button("\($0)", .digit($0), name: "\($0)") }
    }

    private func button(_ title: String, _ key: Key, name: String, columns: Int = 1) -> some View {
        Button {
            calculator.press(key)
        } label: {
            Text(title)
        }
        .buttonStyle(CalculatorButtonStyle(key: key, columns: columns, spacing: Self.spacing))
        .accessibilityLabel(name)
        .gridCellColumns(columns)
    }
}

private struct CalculatorButtonStyle: ButtonStyle {
    let key: Key
    let columns: Int
    let spacing: CGFloat

    private static let size: CGFloat = 52

    static func width(columns: Int, spacing: CGFloat) -> CGFloat {
        size * CGFloat(columns) + spacing * CGFloat(columns - 1)
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 22))
            .foregroundStyle(isAccented ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
            .frame(width: Self.width(columns: columns, spacing: spacing), height: Self.size)
            .background(background, in: .rect(cornerRadius: 10))
            .contentShape(.rect(cornerRadius: 10))
            .opacity(configuration.isPressed ? 0.6 : 1)
    }

    private var isAccented: Bool {
        switch key {
        case .operation, .equals: true
        default: false
        }
    }

    private var background: AnyShapeStyle {
        switch key {
        case .operation, .equals: AnyShapeStyle(.orange)
        case .clear, .backspace: AnyShapeStyle(.primary.opacity(0.16))
        case .digit, .decimalPoint: AnyShapeStyle(.primary.opacity(0.08))
        }
    }
}
