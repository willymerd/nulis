// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Nulis",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .executable(name: "Nulis", targets: ["Nulis"]),
    ],
    dependencies: [
        .package(url: "https://github.com/qeude/SwiftDown", from: "0.3.0"),
    ],
    targets: [
        .executableTarget(
            name: "Nulis",
            dependencies: ["SwiftDown"],
            path: "Sources",
            exclude: [
                "Nulis/Resources",
            ],
            sources: ["Nulis"]
        ),
    ]
)
