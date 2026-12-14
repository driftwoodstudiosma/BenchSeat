// swift-tools-version: 6.2
import PackageDescription

// Warnings fail the build in every configuration, so the zero-warnings rule (ENG-01) cannot drift.
let settings: [SwiftSetting] = [.treatAllWarnings(as: .error)]

let package = Package(
    name: "OutLoudDomain",
    platforms: [.iOS(.v26), .macOS(.v26)],
    products: [
        .library(name: "OutLoudDomain", targets: ["OutLoudDomain"])
    ],
    targets: [
        .target(
            name: "OutLoudDomain",
            swiftSettings: settings
        ),
        .testTarget(
            name: "OutLoudDomainTests",
            dependencies: ["OutLoudDomain"],
            swiftSettings: settings
        ),
    ]
)
