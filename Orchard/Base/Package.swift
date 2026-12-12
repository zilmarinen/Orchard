// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(name: "Base",
                      platforms: [.macOS(.v27)],
                      products: [.library(name: "Base",
                                          targets: ["Base"])],
                      dependencies: [.package(path: "../../../Alluvium"),
                                     .package(path: "../../../Deltille"),
                                     .package(path: "../../../Harvest")],
                      targets: [.target(name: "Base",
                                        dependencies: ["Alluvium",
                                                       "Deltille",
                                                       "Harvest"])])
