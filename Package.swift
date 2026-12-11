// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "SwanUIKit",
    platforms: [
        .iOS(.v16),
        .tvOS(.v16)
    ],
    products: [
        .library(name: "SwanUIKit", targets: ["SwanUIKit"])
    ],
    dependencies: [
        .package(url: "https://github.com/SwanSuite/SwanCore", from: "1.1.0")
    ],
    targets: [
        .target(
            name: "SwanUIKit",
            dependencies: ["SwanCore"],
            path: "Sources"
        ),
        .testTarget(
            name: "SwanUIKitTests",
            dependencies: ["SwanUIKit"],
            path: "Tests"
        )
    ]
)
