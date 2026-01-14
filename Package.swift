// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SystemVibe",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "SystemVibe", targets: ["SystemVibe"])
    ],
    targets: [
        .executableTarget(
            name: "SystemVibe",
            path: "SystemVibe",
            resources: [
                .process("Resources/Assets.xcassets")
            ]
        )
    ]
)
