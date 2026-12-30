//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

import Foundation

extension TranslationEngine {

	/// 帶用語表翻譯：先把原文的詞換掉再翻，翻完檢查詞有沒有留住。
	///
	/// - Parameters:
	///   - text: 原文。
	///   - source: 來源語言。
	///   - target: 目標語言。
	///   - glossary: 把原文的詞換成目標語言的詞；要疊好幾份就先用 `Glossary(stacking:)` 合成一份。
	/// - Throws: 與 `translate(_:from:to:)` 相同。
	public func translate(
		_ text: String,
		from source: Locale.Language,
		to target: Locale.Language,
		glossary: Glossary
	) async throws -> GlossaryTranslation {
		let substitution: GlossarySubstitution = glossary.substitute(in: text)
		let translated: String = try await translate(substitution.text, from: source, to: target)
		return .init(
			text: translated,
			appliedTerms: substitution.appliedTerms,
			missingTerms: substitution.missingTerms(in: translated)
		)
	}
}
