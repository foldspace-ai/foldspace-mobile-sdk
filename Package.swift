// swift-tools-version:5.9
// Foldspace iOS SDK 0.1.4: prebuilt XCFrameworks, attached to the release of the same version.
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
            url: "https://github.com/foldspace-ai/foldspace-mobile-sdk/releases/download/0.1.4/Foldspace.xcframework.zip",
            checksum: "702a504ec6bfdf75d6283e22f1cbaee2c020c7347e4fdd18f586146683cb9e26"
        ),
        .binaryTarget(
            name: "FoldspaceSiriTool",
            url: "https://github.com/foldspace-ai/foldspace-mobile-sdk/releases/download/0.1.4/FoldspaceSiriTool.xcframework.zip",
            checksum: "72beb5f11220e7f240be5087cf688699f5247b9d30726660c23a2a90d62e1e35"
        ),
    ]
)
