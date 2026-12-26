import AppKit
import SwiftUI

@main
struct CalculatorApp: App {
    init() {
        // Without an app bundle (`swift run`), macOS treats the process as a
        // background tool. This gives it a Dock icon and keyboard focus.
        NSApplication.shared.setActivationPolicy(.regular)
    }

    var body: some Scene {
        Window("Calculator", id: "main") {
            ContentView()
        }
        .windowResizability(.contentSize)
    }
}
