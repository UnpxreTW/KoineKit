// swift-tools-version: 6.2

import PackageDescription

let package: Package = .init(
	name: "KoineKit",
	platforms: [
		.iOS(.v26),
		.macOS(.v26),
	],
	products: [
		.library(name: "KoineKit", targets: ["KoineKit"]),
	],
	dependencies: [
		.package(url: "https://github.com/UnpxreTW/SwiftStyleKit.git", from: "2.0.1"),
		// 只有測試用：比對使用者看得到的錯誤訊息。
		.package(
			url: "https://github.com/UnpxreTW/SwiftCharacterizationKit.git",
			revision: "f4adc42bad5e7de9cb129346d1b2d29991ad3af5"
		),
	],
	targets: [
		.target(
			name: "KoineKit",
			plugins: [
				.plugin(name: "SwiftStyleLint", package: "SwiftStyleKit"),
			]
		),
		.testTarget(
			name: "KoineKitTests",
			dependencies: [
				"KoineKit",
				.product(name: "CharacterizationSupport", package: "SwiftCharacterizationKit"),
			],
			exclude: ["__Golden__"],
			plugins: [
				.plugin(name: "SwiftStyleLint", package: "SwiftStyleKit"),
			]
		),
	],
	swiftLanguageModes: [.v6]
)
