// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "SwanUIKit",
    platforms: [
        .iOS(.v15),
        .tvOS(.v15)
    ],
    products: [
        .library(name: "SwanUIKit", targets: ["SwanUIKit"])
    ],
    dependencies: [
        .package(url: "https://github.com/SwanSuite/SwanCore", from: "1.2.0")
    ],
    targets: [
        .target(
            name: "SwanUIKit",
            dependencies: [
                .product(
                    name: "SwanCore",
                    package: "SwanCore",
                    condition: .when(platforms: [.iOS, .tvOS])
                )
            ],
            path: "Sources"
        ),
        .testTarget(
            name: "SwanUIKitTests",
            dependencies: ["SwanUIKit"],
            path: "Tests"
        )
    ]
)
