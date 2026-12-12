// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Lyrificator",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "LyricsCore"),
        .executableTarget(name: "Lyrificator", dependencies: ["LyricsCore"]),
        .testTarget(name: "LyricsCoreTests", dependencies: ["LyricsCore"]),
    ]
)
