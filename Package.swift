// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "PublicLink",
    platforms: [
        .macOS(.v14)
    ],
    dependencies: [
        .package(url: "https://github.com/soto-project/soto.git", from: "7.0.0"),
    ],
    targets: [
        .executableTarget(
            name: "PublicLink",
            dependencies: [
                .product(name: "SotoS3", package: "soto"),
            ],
            path: "Sources/PublicLink",
            resources: [
                .copy("../../Resources/Info.plist"),
            ]
        ),
    ]
)
