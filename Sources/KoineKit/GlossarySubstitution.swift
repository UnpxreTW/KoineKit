//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

import Foundation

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
		let text: [Character] = Self.folded(translation)
		return appliedTerms.filter { !Self.contains(Self.folded($0.target), in: text) }
	}

	/// `text` 裡有沒有 `pattern`；以空格分詞的詞左邊要是詞界，含中日文的詞略過空白比對。
	private static func contains(_ pattern: [Character], in text: [Character]) -> Bool {
		let ignoresSpaces: Bool = pattern.contains { $0.isWord && !$0.isSpacedWord }
		let wanted: [Character] = ignoresSpaces ? pattern.filter { $0 != " " } : pattern
		return text.indices.contains { start in
			guard text[start] == wanted.first else { return false }
			if start > 0, text[start].isSpacedWord, text[start - 1].isSpacedWord { return false }
			let rest: ArraySlice<Character> = text[start...]
			if ignoresSpaces { return rest.lazy.filter { $0 != " " }.starts(with: wanted) }
			return rest.starts(with: wanted)
		}
	}

	/// 去掉大小寫與全形半形的差別，連續空白縮成一個空格。
	private static func folded(_ text: String) -> [Character] {
		let folded: String = text.folding(options: [.caseInsensitive, .widthInsensitive], locale: nil)
		let words: [Substring] = folded.split(whereSeparator: \.isWhitespace)
		return .init(words.joined(separator: " "))
	}
}
