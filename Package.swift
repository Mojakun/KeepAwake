// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "KeepAwake",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "KeepAwakeCore"),
        .target(name: "KeepAwakeSystem", dependencies: ["KeepAwakeCore"]),
        .target(name: "KeepAwakeUI", dependencies: ["KeepAwakeCore", "KeepAwakeSystem"]),
        .executableTarget(name: "KeepAwake", dependencies: ["KeepAwakeCore", "KeepAwakeSystem", "KeepAwakeUI"]),

        .testTarget(name: "KeepAwakeCoreTests", dependencies: ["KeepAwakeCore"]),
        .testTarget(name: "KeepAwakeSystemTests", dependencies: ["KeepAwakeSystem"]),
        .testTarget(name: "KeepAwakeUITests", dependencies: ["KeepAwakeUI"]),
        // Checks the README translations and their links, and the install steps in the release notes
        .testTarget(name: "DocumentationTests"),
    ]
)
