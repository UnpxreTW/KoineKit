//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

import Foundation

/// 去掉大小寫、全形半形與連續空白差別的文字，供在譯文裡找詞；記得每個字元在原文字的位置。
internal struct FoldedText {

	/// 折疊後的字元；連續空白縮成一個空格。
	internal let characters: [Character]

	/// 每個折疊後的字元來自原文字的第幾個字元。
	internal let origins: [Int]

	/// 當成要找的詞時實際比對的字元：去掉頭尾空白，含中日文的詞去掉全部空白。
	internal let pattern: [Character]

	/// 當成要找的詞時，要不要略過對方的空白；含中日文的詞才略過。
	private let ignoresSpaces: Bool

	/// 逐字元折疊。
	internal init(_ text: String) {
		var characters: [Character] = []
		var origins: [Int] = []
		for (offset, character) in text.enumerated() {
			if character.isWhitespace {
				if characters.last == " " { continue }
				characters.append(" ")
				origins.append(offset)
				continue
			}
			// ASCII 只需要轉小寫，不必呼叫 Foundation。
			let folded: String = character.isASCII
				? character.lowercased()
				: String(character).folding(options: [.caseInsensitive, .widthInsensitive], locale: nil)
			for piece in folded {
				characters.append(piece)
				origins.append(offset)
			}
		}
		self.characters = characters
		self.origins = origins
		let ignoresSpaces: Bool = characters.contains { $0.isWord && !$0.isSpacedWord }
		self.ignoresSpaces = ignoresSpaces
		var pattern: [Character] = characters
		if ignoresSpaces { pattern.removeAll { $0 == " " } }
		if pattern.first == " " { pattern.removeFirst() }
		if pattern.last == " " { pattern.removeLast() }
		self.pattern = pattern
	}

	/// 裡面有沒有 `term`。
	internal func contains(_ term: FoldedText) -> Bool {
		characters.indices.contains { end(of: term, at: $0) != nil }
	}

	/// `term` 從 `start` 開始出現時的終點（不含）；不是就回 `nil`。以空格分詞的詞左邊要是詞界。
	internal func end(of term: FoldedText, at start: Int) -> Int? {
		guard
			let first: Character = term.pattern.first,
			characters[start] == first
		else { return nil }
		if start > 0, first.isSpacedWord, characters[start - 1].isSpacedWord { return nil }
		var position: Int = start
		for character in term.pattern {
			if term.ignoresSpaces, position < characters.count, characters[position] == " " { position += 1 }
			guard
				position < characters.count,
				characters[position] == character
			else { return nil }
			position += 1
		}
		return position
	}
}
