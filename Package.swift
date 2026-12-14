// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "StorageMenuBar",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "StorageMenuBar", targets: ["StorageMenuBar"])
    ],
    targets: [
        .executableTarget(name: "StorageMenuBar", path: "Sources/StorageMenuBar")
    ]
)
