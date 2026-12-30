//
//  KoineKitTests
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Apache License 2.0. See LICENSES/Apache-2.0.txt for details.
//
//  SPDX-License-Identifier: Apache-2.0

import Foundation
import KoineKit
import Testing

// MARK: - GlossaryTranslationTests

private final class GlossaryTranslationTests {

	/// 引擎收到的是換好詞的原文；詞都在就沒有缺漏。
	@Test
	private func `terms are substituted before translation`() async throws {
		let engine: StubEngine = .init { "已收到：\($0)" }
		let result: GlossaryTranslation = try await engine.translate(
			"Fix the cooldown",
			from: english,
			to: traditionalChinese,
			glossary: ["cooldown": "冷卻時間"]
		)
		#expect(result.text == "已收到：Fix the 冷卻時間")
		#expect(result.appliedTerms == [GlossaryTerm(source: "cooldown", target: "冷卻時間")])
		#expect(result.missingTerms.isEmpty)
	}

	/// 引擎把詞改掉時，譯文照給，並列出缺了哪個詞。
	@Test
	private func `terms rewritten by the engine are reported`() async throws {
		let engine: StubEngine = .init { _ in "修正了冷卻" }
		let result: GlossaryTranslation = try await engine.translate(
			"Fix the cooldown",
			from: english,
			to: traditionalChinese,
			glossary: ["cooldown": "冷卻時間"]
		)
		#expect(result.text == "修正了冷卻")
		#expect(result.missingTerms == [GlossaryTerm(source: "cooldown", target: "冷卻時間")])
	}

	/// 引擎的錯誤原樣拋出。
	@Test
	private func `engine errors pass through`() async {
		let engine: StubEngine = .init { _ in throw CancellationError() }
		await #expect(throws: CancellationError.self) {
			try await engine.translate("a", from: english, to: traditionalChinese, glossary: [:])
		}
	}
}

// MARK: - 測試輔助

/// 來源語言，樁不看它。
private let english: Locale.Language = .init(identifier: "en")

/// 目標語言，樁不看它。
private let traditionalChinese: Locale.Language = .init(identifier: "zh-Hant")

/// 以閉包決定譯文的引擎，不碰系統翻譯服務。
private struct StubEngine: TranslationEngine {

	/// 收到的文字對應的譯文。
	internal let respond: @Sendable (String) throws -> String

	internal func status(from _: Locale.Language, to _: Locale.Language) async -> LanguagePairStatus {
		.installed
	}

	internal func translate(_ text: String, from _: Locale.Language, to _: Locale.Language) async throws -> String {
		try respond(text)
	}
}
