import Testing
@testable import CalculatorCore

@Test func startsAtZero() {
    #expect(Calculator().display == "0")
}
