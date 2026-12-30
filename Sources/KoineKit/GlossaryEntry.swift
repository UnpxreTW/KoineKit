//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

/// 換詞時的比對單位：一個詞，與它拆成字元的樣子。
internal struct GlossaryEntry: Equatable, Sendable {

	/// 對應的詞。
	internal let term: GlossaryTerm

	/// 要找的字元；`Glossary` 不收空白的詞，所以不會是空的。
	internal let pattern: [Character]

	/// 拆成字元，供逐字比對。
	internal init(_ term: GlossaryTerm) {
		self.term = term
		pattern = .init(term.source)
	}

	/// `characters` 從 `position` 起是不是這個詞，含詞界。
	internal func matches(_ characters: [Character], at position: Int) -> Bool {
		let end: Int = position + pattern.count
		guard
			end <= characters.count,
			characters[position ..< end].elementsEqual(pattern)
		else { return false }
		if position > 0, pattern[0].isSpacedWord, characters[position - 1].isSpacedWord { return false }
		guard
			end < characters.count,
			pattern[pattern.count - 1].isSpacedWord
		else { return true }
		return !characters[end].isSpacedWord || characters[end].isHangul
	}

	/// 寫出的文字；中日文換成英文等以空格分詞的文字時，和前後的字黏住就補一個空格。
	internal func replacement(after previous: Character?, before next: Character?) -> String {
		var result: String = term.target
		if !pattern[0].isSpacedWord, term.target.first?.isSpacedWord == true, previous?.isWord == true {
			result = " " + result
		}
		if !pattern[pattern.count - 1].isSpacedWord, term.target.last?.isSpacedWord == true, next?.isWord == true {
			result += " "
		}
		return result
	}
}
