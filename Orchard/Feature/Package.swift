// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(name: "Feature",
                      platforms: [.macOS(.v26)],
                      products: [.library(name: "Splash",
                                          targets: ["Splash"]),
                                 .library(name: "World",
                                          targets: ["World"])],
                      dependencies: [.package(path: "../Core"),
                                     .package(path: "../../../Harvest"),
                                     .package(path: "../../../Proscenium")],
                      targets: [.target(name: "Splash",
                                        dependencies: [.product(name: "Container",
                                                                package: "Core")]),
                                .target(name: "World",
                                        dependencies: [.product(name: "Container",
                                                                package: "Core"),
                                                       .product(name: "Design",
                                                                package: "Core"),
                                                       .product(name: "Silhouette",
                                                                package: "Core"),
                                                       "Harvest",
                                                       "Proscenium"])])
