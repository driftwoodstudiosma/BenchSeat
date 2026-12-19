// swift-tools-version: 6.2
import PackageDescription

// Warnings fail the build in every configuration, so the zero-warnings rule (ENG-01) cannot drift.
let settings: [SwiftSetting] = [.treatAllWarnings(as: .error)]

let package = Package(
    name: "OutLoudPersistence",
    platforms: [.iOS(.v26), .macOS(.v26)],
    products: [
        .library(name: "OutLoudPersistence", targets: ["OutLoudPersistence"])
    ],
    dependencies: [
        .package(path: "../OutLoudDomain")
    ],
    targets: [
        .target(
            name: "OutLoudPersistence",
            dependencies: [
                .product(name: "OutLoudDomain", package: "OutLoudDomain")
            ],
            swiftSettings: settings
        ),
        .testTarget(
            name: "OutLoudPersistenceTests",
            dependencies: ["OutLoudPersistence"],
            // A store file written by the schema as it stood before its last change (Technical Design 5.5).
            resources: [.copy("Fixtures")],
            swiftSettings: settings
        ),
    ]
)
