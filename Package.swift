// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "HopcastKit",
    platforms: [.iOS(.v14)],
    products: [
        .library(name: "HopcastKit", targets: ["HopcastKit"])
    ],
    targets: [
        .binaryTarget(
            name: "HopcastKit",
            url: "https://github.com/Hopcast/hopcast-sdk-ios/releases/download/0.7.2/HopcastKit.xcframework.zip",
            checksum: "c05db4f9444cc107160d25db6ebe40613898dc094d1f469e9a6c2b276b0ac6f7"
        )
    ]
)
