// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "JotJot",
    defaultLocalization: "zh-Hans",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "JotJotCore", targets: ["JotJotCore"]),
        .library(name: "JotJotIntents", targets: ["JotJotIntents"]),
        .executable(name: "JotJotApp", targets: ["JotJotApp"])
    ],
    targets: [
        .target(name: "JotJotCore"),
        .target(
            name: "JotJotIntents",
            dependencies: ["JotJotCore"]
        ),
        .executableTarget(
            name: "JotJotApp",
            dependencies: ["JotJotCore", "JotJotIntents"],
            linkerSettings: [
                .unsafeFlags([
                    "-Xlinker", "-sectcreate",
                    "-Xlinker", "__TEXT",
                    "-Xlinker", "__info_plist",
                    "-Xlinker", "Sources/JotJotApp/Info.plist"
                ])
            ]
        ),
        .testTarget(
            name: "JotJotCoreTests",
            dependencies: ["JotJotCore"]
        )
    ]
)
