import CalculatorCore
import SwiftUI

struct ContentView: View {
    @State private var calculator = Calculator()

    var body: some View {
        Text(calculator.display)
            .font(.system(size: 48, weight: .light))
            .frame(width: 240, height: 320)
    }
}
