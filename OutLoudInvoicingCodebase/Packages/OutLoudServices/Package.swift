// swift-tools-version: 6.2
import PackageDescription

// Warnings fail the build in every configuration, so the zero-warnings rule (ENG-01) cannot drift.
let settings: [SwiftSetting] = [.treatAllWarnings(as: .error)]

let package = Package(
    name: "OutLoudServices",
    defaultLocalization: "en",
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
            // The String Catalog for the words printed on documents (PDF-08) and the document
            // font files (PDF-01).
            resources: [.process("Resources")],
            swiftSettings: settings
        ),
        .testTarget(
            name: "OutLoudServicesTests",
            dependencies: ["OutLoudServices"],
            swiftSettings: settings
        ),
    ]
)
