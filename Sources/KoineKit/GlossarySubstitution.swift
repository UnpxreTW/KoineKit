//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

/// 換詞的結果，翻完後用它檢查詞有沒有留在譯文裡。
public struct GlossarySubstitution: Equatable, Sendable {

	/// 換好的文字。
	public let text: String

	/// 實際換到的詞，依第一次出現的順序，不重複。
	public let appliedTerms: [GlossaryTerm]

	/// 逐欄建立。
	public init(text: String, appliedTerms: [GlossaryTerm]) {
		self.text = text
		self.appliedTerms = appliedTerms
	}

	/// 有換到、但譯文裡找不到的詞。
	///
	/// - 每個詞至少出現一次就算有留住；忽略大小寫與全形半形的差別。
	/// - 英文等以空格分詞的詞，左邊要是詞界，右邊可以接字尾：`frame` 找得到 `frames`，找不到 `subframe`。
	/// - 含中日文的詞忽略空白的差別。
	///
	/// - Note: 只看詞在不在，不看數量；一個詞包含另一個詞時（「治療吸收」與「吸收」），只留住長的也算兩個都在。
	public func missingTerms(in translation: String) -> [GlossaryTerm] {
		if appliedTerms.isEmpty { return [] }
		let text: FoldedText = .init(translation)
		return appliedTerms.filter { !text.contains(.init($0.target)) }
	}
}
