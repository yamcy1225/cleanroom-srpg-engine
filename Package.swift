// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CleanroomSRPGEngine",
    platforms: [
        .macOS(.v14),
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "SRPGCore",
            targets: ["SRPGCore"]
        ),
        .library(
            name: "SRPGGameShell",
            targets: ["SRPGGameShell"]
        ),
        .executable(
            name: "ContentValidatorCLI",
            targets: ["ContentValidatorCLI"]
        ),
        .executable(
            name: "SRPGMacApp",
            targets: ["SRPGMacApp"]
        )
    ],
    targets: [
        .target(
            name: "SRPGCore",
            path: "core/Sources/SRPGCore"
        ),
        .target(
            name: "SRPGGameShell",
            dependencies: ["SRPGCore"],
            path: "game/apple/Sources/SRPGGameShell"
        ),
        .executableTarget(
            name: "SRPGMacApp",
            dependencies: ["SRPGGameShell"],
            path: "game/apple/Sources/SRPGMacApp"
        ),
        .executableTarget(
            name: "ContentValidatorCLI",
            dependencies: ["SRPGCore"],
            path: "tools/validator-cli/Sources/ContentValidatorCLI"
        ),
        .testTarget(
            name: "SRPGCoreTests",
            dependencies: ["SRPGCore"],
            path: "core/Tests/SRPGCoreTests"
        )
    ]
)

