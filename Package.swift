// swift-tools-version: 5.9
import PackageDescription

// The configuration adapter can be tested without installing Xcode.
let package = Package(
    name: "EditroomCodexSupport",
    platforms: [.macOS(.v14)],
    products: [.library(name: "CodexSupport", targets: ["CodexSupport"])],
    dependencies: [.package(url: "https://github.com/LebJe/TOMLKit.git", exact: "0.6.0")],
    targets: [
        .target(name: "CodexSupport", dependencies: [.product(name: "TOMLKit", package: "TOMLKit")],
                path: "Editroom/CodexSupport"),
        .testTarget(name: "CodexSupportTests", dependencies: ["CodexSupport", .product(name: "TOMLKit", package: "TOMLKit")],
                    path: "Tests/CodexSupportTests"),
    ]
)
