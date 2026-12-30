//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

/// 找出文字裡要逐字保留的片段：`http://`、`https://` 開頭的網址，與反引號包住的程式碼。
internal enum LiteralSpan {

	/// 網址的開頭。
	private static let schemes: [[Character]] = [.init("https://"), .init("http://")]

	/// 各片段的起點對終點（不含）。沒有成對的反引號當成一般文字。
	internal static func ends(in characters: [Character]) -> [Int: Int] {
		var result: [Int: Int] = [:]
		var position: Int = 0
		while position < characters.count {
			let end: Int? = characters[position] == "`"
				? codeEnd(in: characters, from: position)
				: addressEnd(in: characters, from: position)
			if let end {
				result[position] = end
				position = end
			} else {
				// 沒有成對的一整串反引號一次跳過，否則會從中間再開始找。
				repeat { position += 1 } while position < characters.count
					&& characters[position] == "`" && characters[position - 1] == "`"
			}
		}
		return result
	}

	/// 反引號片段的終點；開頭用幾個反引號，結尾就要同樣幾個。
	private static func codeEnd(in characters: [Character], from start: Int) -> Int? {
		let fence: Int = runLength(in: characters, from: start)
		var position: Int = start + fence
		while position < characters.count {
			guard characters[position] == "`" else {
				position += 1
				continue
			}
			let length: Int = runLength(in: characters, from: position)
			position += length
			if length == fence { return position }
		}
		return nil
	}

	/// 從 `start` 起連續幾個反引號。
	private static func runLength(in characters: [Character], from start: Int) -> Int {
		characters[start...].prefix { $0 == "`" }.count
	}

	/// 網址的終點：到空白、非 ASCII 字元、雙引號、反引號、`<>[]`，或沒有成對的 `)` 為止。
	///
	/// 非 ASCII 字元也算結尾，中文緊接在網址後面時才分得開；網址裡沒有轉碼的中文因此不受保護。
	private static func addressEnd(in characters: [Character], from start: Int) -> Int? {
		guard schemes.contains(where: { characters[start...].starts(with: $0) }) else { return nil }
		var depth: Int = 0
		for position in start ..< characters.count {
			let character: Character = characters[position]
			if !character.isASCII || character.isWhitespace || "\"<>[]`".contains(character) { return position }
			if character == "(" { depth += 1 }
			if character == ")" {
				if depth == 0 { return position }
				depth -= 1
			}
		}
		return characters.count
	}
}
