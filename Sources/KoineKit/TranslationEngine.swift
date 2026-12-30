//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

import Foundation

/// 翻譯引擎的基礎抽象層。
///
/// 套件內的實作是 `AppleTranslationEngine`。一次翻一段文字，不提供批次介面。
public protocol TranslationEngine {

	/// 預查語言組合可用性（讓呼叫端 fail fast、把失敗轉成可行動提示、不洩漏 framework error）。
	func status(
		from source: Locale.Language,
		to target: Locale.Language
	) async -> LanguagePairStatus

	/// 翻譯一段純文字並回傳譯文。
	///
	/// - Throws: 這組語言還不能翻、逾時、暫停送出或系統翻譯失敗時拋錯，具體型別由實作決定。
	func translate(
		_ text: String,
		from source: Locale.Language,
		to target: Locale.Language
	) async throws -> String

	/// 帶用語表翻譯；沒有自己實作時，用套件提供的「先換詞、翻完檢查」。
	///
	/// - Throws: 與 `translate(_:from:to:)` 相同。
	func translate(
		_ text: String,
		from source: Locale.Language,
		to target: Locale.Language,
		glossary: Glossary
	) async throws -> GlossaryTranslation
}
