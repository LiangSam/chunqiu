// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Chunqiu",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "Chunqiu", targets: ["Chunqiu"])
    ],
    targets: [
        .executableTarget(
            name: "Chunqiu",
            path: "Sources/Chunqiu"
        )
    ]
)
