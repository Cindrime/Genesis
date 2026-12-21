// swift-tools-version: 5.10
import PackageDescription
let package = Package(name: "Genesis", targets: [
    .target(name: "GenesisCore", path: "Core"),
    .testTarget(name: "GenesisTests", dependencies: ["GenesisCore"], path: "Tests", resources: [.copy("Fixtures")])
])
