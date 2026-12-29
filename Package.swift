// swift-tools-version:6.2

import PackageDescription

let version = "26.11.0"
let root = "https://rbsc.repositories.cloud.sap/nexus3/repository/maven73554900100900010451/ios"

let sapCommonChecksum = "c5f7a96f9be5b60dc92f001bf2a8a47476d2e42711f938040aae09d7c692035b"
let sapFioriChecksum = "59cc16d3f27154c5f359169bff13fc67c056780092c483532441fce1051b2b58"
let sapFioriFlowsChecksum = "2499c247d1df98e7d2ba498b788830ef865adb36aa6ada1dcc715f6ae0de0170"
let sapFoundationChecksum = "ba6bc4e3b9ec0ac943b371194552088aaf2976a1357cac4ee3cbaeb08c92efc7"
let sapODataChecksum = "665d6e85d24b3ecb83d350ee795fb5fb7ee238a8dde1b8fd93210940ce931063"
let sapOfflineODataChecksum = "cc60608119bd84b3c3b149f29bcf07099dd17527ebd2c77c1f417ca71851610b"
let sapMLChecksum = "f9c627ef9f654945ddf5c8cfaf5e0ac4a5818be652e9187a597ca1878b6a5f0f"

let package = Package(
    name: "cloud-sdk-ios",
    platforms: [.iOS(.v26)],
    products: [
        // Products define the executables and libraries produced by a package, and make them visible to other packages.
        .library(
            name: "SAPCommon",
            targets: ["SAPCommon"]),
        .library(
            name: "SAPFiori",
            targets: ["SAPFiori"]),
        .library(
            name: "SAPFioriFlows",
            targets: ["SAPFioriFlows"]),
        .library(
            name: "SAPFoundation",
            targets: ["SAPFoundation"]),
        .library(
            name: "SAPOData",
            targets: ["SAPOData"]),
        .library(
            name: "SAPOfflineOData",
            targets: ["SAPOfflineOData"]),
        .library(
            name: "SAPML",
            targets: ["SAPML"]),
    ],
    dependencies: [
        // Dependencies declare other packages that this package depends on.
        // .package(url: /* package url */, from: "1.0.0"),
    ],
    targets: [
        .binaryTarget(name: "SAPCommon", url: "\(root)/SAPCommon/\(version)/SAPCommon-\(version)-Release.xcframework.zip",
                      checksum: sapCommonChecksum),
        .binaryTarget(name: "SAPFiori", url: "\(root)/SAPFiori/\(version)/SAPFiori-\(version)-Release.xcframework.zip",
                      checksum: sapFioriChecksum),
        .binaryTarget(name: "SAPFioriFlows", url: "\(root)/SAPFioriFlows/\(version)/SAPFioriFlows-\(version)-Release.xcframework.zip",
                      checksum: sapFioriFlowsChecksum),
        .binaryTarget(name: "SAPFoundation", url: "\(root)/SAPFoundation/\(version)/SAPFoundation-\(version)-Release.xcframework.zip",
                      checksum: sapFoundationChecksum),
        .binaryTarget(name: "SAPOData", url: "\(root)/SAPOData/\(version)/SAPOData-\(version)-Release.xcframework.zip",
                      checksum: sapODataChecksum),
        .binaryTarget(name: "SAPOfflineOData", url: "\(root)/SAPOfflineOData/\(version)/SAPOfflineOData-\(version)-Release.xcframework.zip",
                      checksum: sapOfflineODataChecksum),
        .binaryTarget(name: "SAPML", url: "\(root)/SAPML/\(version)/SAPML-\(version)-Release.xcframework.zip",
                      checksum: sapMLChecksum)
    ]
)
