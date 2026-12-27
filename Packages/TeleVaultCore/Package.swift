// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TeleVaultCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "TeleVaultCore", targets: ["TeleVaultCore"])
    ],
    targets: [
        .target(name: "TeleVaultCore"),
        .testTarget(name: "TeleVaultCoreTests", dependencies: ["TeleVaultCore"])
    ]
)
