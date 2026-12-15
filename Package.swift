// swift-tools-version:5.9
// Foldspace iOS SDK 0.1.3: prebuilt XCFrameworks, attached to the release of the same version.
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
            url: "https://github.com/foldspace-ai/foldspace-mobile-sdk/releases/download/0.1.3/Foldspace.xcframework.zip",
            checksum: "e5737b4187dbb64eb7ff75b1bf1ce3adb5e13d5e531b207fcf26780e3f799fd7"
        ),
        .binaryTarget(
            name: "FoldspaceSiriTool",
            url: "https://github.com/foldspace-ai/foldspace-mobile-sdk/releases/download/0.1.3/FoldspaceSiriTool.xcframework.zip",
            checksum: "d4d93e6f8360664376c81dab7dfe954bba25b78fe036026bb3d4c18b5d665487"
        ),
    ]
)
