// swift-tools-version:5.9
// Foldspace iOS SDK 0.1.0-beta.1: prebuilt XCFrameworks, attached to the release of the same version.
import PackageDescription

let package = Package(
    name: "Foldspace",
    platforms: [.iOS(.v15)],
    products: [
        // The SDK with the Siri AI tool (RunAgentTaskIntent, iOS 27.3+). Most apps use this one.
        .library(name: "Foldspace", targets: ["Foldspace", "FoldspaceSiriTool"]),
        // The SDK without the Siri AI tool, for apps with their own Siri App Shortcuts. Same `import Foldspace`.
        .library(name: "FoldspaceCore", targets: ["Foldspace"]),
    ],
    targets: [
        .binaryTarget(
            name: "Foldspace",
            url: "https://github.com/foldspace-ai/foldspace-mobile-sdk/releases/download/0.1.0-beta.1/Foldspace.xcframework.zip",
            checksum: "b934ff777e18b3bb8ce1dcddf08cd1f1242d3e88fd304badf1dc5d2e70132e36"
        ),
        .binaryTarget(
            name: "FoldspaceSiriTool",
            url: "https://github.com/foldspace-ai/foldspace-mobile-sdk/releases/download/0.1.0-beta.1/FoldspaceSiriTool.xcframework.zip",
            checksum: "2564bb3ea634a08ea7c462a89cf2193fdc38ee6234cd920c0675443ebc263a09"
        ),
    ]
)
