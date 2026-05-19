// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ImageTextSearch",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "ImageTextSearch",
            targets: ["ImageTextSearch"]
        )
    ],
    targets: [
        .executableTarget(
            name: "ImageTextSearch",
            path: "."
        )
    ]
)