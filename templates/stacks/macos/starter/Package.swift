// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "__PASCAL__",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "__PASCAL__", targets: ["__PASCAL__"])
    ],
    targets: [
        .executableTarget(name: "__PASCAL__"),
        .testTarget(name: "__PASCAL__Tests", dependencies: ["__PASCAL__"])
    ]
)
