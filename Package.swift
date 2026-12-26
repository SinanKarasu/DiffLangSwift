// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "DiffLangSwift",
    platforms: [
        .macOS(.v14),
        .iOS(.v17),
        .visionOS(.v1)
    ],
    products: [
        .library(
            name: "DiffLangSwiftCore",
            targets: ["DiffLangSwiftCore"]
        ),
        .library(
            name: "DiffLangAuthoringCore",
            targets: ["DiffLangAuthoringCore"]
        ),
        .library(
            name: "DiffLangAuthoringViews",
            targets: ["DiffLangAuthoringViews"]
        ),
        .library(
            name: "DiffLangExperimentalViews",
            targets: ["DiffLangExperimentalViews"]
        ),
        .library(
            name: "DiffLangWorkbenchPlugin",
            targets: ["DiffLangWorkbenchPlugin"]
        ),
        .library(
            name: "DiffLangReferenceAdapter",
            targets: ["DiffLangReferenceAdapter"]
        ),
        .library(
            name: "DiffLangSymEngineAdapter",
            targets: ["DiffLangSymEngineAdapter"]
        ),
        .library(
            name: "DiffLangJuliaAdapter",
            targets: ["DiffLangJuliaAdapter"]
        ),
        .executable(
            name: "difflangswift",
            targets: ["DiffLangSwiftCLI"]
        ),
        .executable(
            name: "DiffLangWorkbench",
            targets: ["DiffLangWorkbenchApp"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/antlr/antlr4.git",
            exact: "4.13.2"
        ),
        .package(
            url: "https://github.com/swiftlang/swift-markdown.git",
            exact: "0.8.0"
        ),
        .package(path: "../../Packages/ANTLRLanguageKit"),
        .package(path: "../../Packages/LanguageWorkbench"),
        .package(path: "../../Packages/JuliaCore"),
        .package(path: "../../Packages/CPPSymEngine")
    ],
    targets: [
        .target(
            name: "DiffLangSwiftCore",
            dependencies: [
                .product(name: "Antlr4Static", package: "antlr4"),
                .product(
                    name: "ANTLRLanguageCore",
                    package: "ANTLRLanguageKit"
                )
            ],
            path: "Sources/DiffLangSwiftCore"
        ),
        .target(
            name: "DiffLangAuthoringCore",
            dependencies: [
                .product(name: "Markdown", package: "swift-markdown")
            ],
            path: "Sources/DiffLangAuthoringCore"
        ),
        .target(
            name: "DiffLangAuthoringViews",
            dependencies: ["DiffLangAuthoringCore"],
            path: "Sources/DiffLangAuthoringViews",
            resources: [
                .copy("Resources/Web")
            ]
        ),
        .target(
            name: "DiffLangJuliaAdapter",
            dependencies: [
                "DiffLangAuthoringCore",
                "DiffLangSwiftCore",
                .product(name: "JuliaCore", package: "JuliaCore"),
                .product(name: "JuliaProcessRuntime", package: "JuliaCore")
            ],
            path: "Sources/DiffLangJuliaAdapter"
        ),
        .target(
            name: "DiffLangSymEngineAdapter",
            dependencies: [
                "DiffLangSwiftCore",
                .product(name: "CPPSymEngine", package: "CPPSymEngine")
            ],
            path: "Sources/DiffLangSymEngineAdapter"
        ),
        .target(
            name: "DiffLangReferenceAdapter",
            dependencies: [
                "DiffLangAuthoringCore",
                "DiffLangSwiftCore"
            ],
            path: "Sources/DiffLangReferenceAdapter"
        ),
        .target(
            name: "DiffLangExperimentalViews",
            dependencies: [
                "DiffLangSwiftCore",
                "DiffLangAuthoringCore",
                "DiffLangAuthoringViews",
                "DiffLangSymEngineAdapter",
                "DiffLangWorkbenchPlugin",
                .product(
                    name: "LanguageWorkbenchViews",
                    package: "LanguageWorkbench"
                )
            ],
            path: "Sources/DiffLangExperimentalViews"
        ),
        .target(
            name: "DiffLangWorkbenchPlugin",
            dependencies: [
                "DiffLangSwiftCore",
                .product(
                    name: "LanguageWorkbenchCore",
                    package: "LanguageWorkbench"
                )
            ],
            path: "Sources/DiffLangWorkbenchPlugin"
        ),
        .executableTarget(
            name: "DiffLangSwiftCLI",
            dependencies: ["DiffLangSwiftCore", "DiffLangSymEngineAdapter"],
            path: "Sources/DiffLangSwiftCLI"
        ),
        .executableTarget(
            name: "DiffLangWorkbenchApp",
            dependencies: [
                "DiffLangAuthoringViews",
                "DiffLangExperimentalViews",
                "DiffLangJuliaAdapter",
                "DiffLangReferenceAdapter",
                "DiffLangSymEngineAdapter"
            ],
            path: "Sources/DiffLangWorkbenchApp"
        ),
        .testTarget(
            name: "DiffLangSwiftCoreTests",
            dependencies: ["DiffLangSwiftCore"],
            path: "Tests/DiffLangSwiftCoreTests"
        ),
        .testTarget(
            name: "DiffLangAuthoringCoreTests",
            dependencies: ["DiffLangAuthoringCore"],
            path: "Tests/DiffLangAuthoringCoreTests"
        ),
        .testTarget(
            name: "DiffLangWorkbenchPluginTests",
            dependencies: [
                "DiffLangWorkbenchPlugin",
                .product(
                    name: "LanguageWorkbenchCore",
                    package: "LanguageWorkbench"
                )
            ],
            path: "Tests/DiffLangWorkbenchPluginTests"
        ),
        .testTarget(
            name: "DiffLangJuliaAdapterTests",
            dependencies: [
                "DiffLangAuthoringCore",
                "DiffLangJuliaAdapter",
                "DiffLangSwiftCore"
            ],
            path: "Tests/DiffLangJuliaAdapterTests"
        ),
        .testTarget(
            name: "DiffLangSymEngineAdapterTests",
            dependencies: ["DiffLangSwiftCore", "DiffLangSymEngineAdapter"],
            path: "Tests/DiffLangSymEngineAdapterTests"
        ),
        .testTarget(
            name: "DiffLangReferenceAdapterTests",
            dependencies: [
                "DiffLangAuthoringCore",
                "DiffLangReferenceAdapter"
            ],
            path: "Tests/DiffLangReferenceAdapterTests"
        )
    ],
    swiftLanguageModes: [.v6]
)
