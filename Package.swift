// swift-tools-version: 6.2
import PackageDescription

// The API contract shared by the Attic server and the Apple apps.
// Foundation only: it must build on Linux inside the server's Docker image.
let package = Package(
    name: "AtticAPI",
    platforms: [.iOS(.v26), .macOS(.v26)],
    products: [
        .library(name: "AtticAPI", targets: ["AtticAPI"]),
    ],
    targets: [
        .target(name: "AtticAPI", swiftSettings: [.swiftLanguageMode(.v6)]),
        .testTarget(name: "AtticAPITests", dependencies: ["AtticAPI"], swiftSettings: [.swiftLanguageMode(.v6)]),
    ],
)
