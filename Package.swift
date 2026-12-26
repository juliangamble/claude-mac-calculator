// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Calculator",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "CalculatorCore"),
        .executableTarget(name: "CalculatorApp", dependencies: ["CalculatorCore"]),
        .testTarget(name: "CalculatorCoreTests", dependencies: ["CalculatorCore"]),
    ]
)
