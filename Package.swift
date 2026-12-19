// swift-tools-version:5.0

import PackageDescription

let package = Package(
    name: "TSMarkdownParser",
    platforms: [
        .iOS(.v9),
        .macOS(.v10_10),
        .tvOS(.v9)
    ],
    products: [
        .library(
            name: "TSMarkdownParser",
            targets: ["TSMarkdownParser"]),
    ],
    dependencies: [
    ],
    targets: [
        .target(
            name: "TSMarkdownParser",
            dependencies: [],
            path: "TSMarkdownParser",
            publicHeadersPath: "."
        ),
        .testTarget(
            name: "TSMarkdownParserMacTests",
            dependencies: ["TSMarkdownParser"],
            path: "Tests/TSMarkdownParserMacTests"
        )
    ]
)
