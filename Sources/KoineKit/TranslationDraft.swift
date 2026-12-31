//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

/// 一段原文與它的譯文，交給 `TranslationRepairer` 檢查。
public struct TranslationDraft: Equatable, Sendable {

	/// 原文；有用語表的話是換詞之前的。
	public let source: String

	/// 譯文；沒用用語表的話，`appliedTerms` 與 `missingTerms` 給空的。
	public let translation: GlossaryTranslation

	/// 逐欄建立。
	public init(source: String, translation: GlossaryTranslation) {
		self.source = source
		self.translation = translation
	}
}
