//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

/// 帶用語表翻譯的結果。
public struct GlossaryTranslation: Equatable, Sendable {

	/// 譯文。
	public let text: String

	/// 實際換到的詞，依在原文第一次出現的順序，不重複。
	public let appliedTerms: [GlossaryTerm]

	/// 有換到、但譯文裡找不到的詞；判斷方式見 `GlossarySubstitution.missingTerms(in:)`。
	///
	/// - Note: 換好的詞送進翻譯引擎後仍可能被改寫，所以要在翻完後檢查。
	public let missingTerms: [GlossaryTerm]

	/// 逐欄建立。
	public init(text: String, appliedTerms: [GlossaryTerm], missingTerms: [GlossaryTerm]) {
		self.text = text
		self.appliedTerms = appliedTerms
		self.missingTerms = missingTerms
	}
}
