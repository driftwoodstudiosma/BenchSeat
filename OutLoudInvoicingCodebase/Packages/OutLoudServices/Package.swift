// swift-tools-version: 6.2
import PackageDescription

// Warnings fail the build in every configuration, so the zero-warnings rule (ENG-01) cannot drift.
let settings: [SwiftSetting] = [.treatAllWarnings(as: .error)]

let package = Package(
    name: "OutLoudServices",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "OutLoudServices", targets: ["OutLoudServices"])
    ],
    dependencies: [
        .package(path: "../OutLoudDomain"),
        .package(path: "../OutLoudPersistence"),
    ],
    targets: [
        .target(
            name: "OutLoudServices",
            dependencies: [
                .product(name: "OutLoudDomain", package: "OutLoudDomain"),
                .product(name: "OutLoudPersistence", package: "OutLoudPersistence"),
            ],
            swiftSettings: settings
        ),
        .testTarget(
            name: "OutLoudServicesTests",
            dependencies: ["OutLoudServices"],
            swiftSettings: settings
        ),
    ]
)
