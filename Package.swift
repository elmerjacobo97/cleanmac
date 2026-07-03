// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CleanMac",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.3.0")
    ],
    targets: [
        .target(
            name: "CleanMacCore"
        ),
        .executableTarget(
            name: "CleanMacCLI",
            dependencies: [
                "CleanMacCore",
                .product(name: "ArgumentParser", package: "swift-argument-parser")
            ]
        ),
        // ponytail: sin Xcode.app completo no hay XCTest/Testing disponible (solo CLT).
        // Self-checks assert-based en vez de test target, correr con `swift run CleanMacSelfCheck`.
        .executableTarget(
            name: "CleanMacSelfCheck",
            dependencies: ["CleanMacCore"]
        )
    ]
)
