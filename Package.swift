// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Mandor",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Mandor", path: "Sources/Mandor")
    ]
)
