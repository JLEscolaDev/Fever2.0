// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "FeverAPI",
    platforms: [
        .iOS(.v18)
    ],
    products: [
        .library(name: "FeverAPI", targets: ["FeverAPI"])
    ],
    targets: [
        .target(
            name: "FeverAPI",
            dependencies: []
        ),
//        .testTarget(
//            name: "FeverAPITests",
//            dependencies: ["FeverAPI"]
//        )
    ]
)

