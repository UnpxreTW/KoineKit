//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

import Foundation

/// 找出中文譯文裡留著沒翻的英文。
internal enum EnglishRun {

	/// 夾在中文裡時，連續幾個英文單字才算沒翻。
	private static let minimumWords: Int = 4

	/// 其中至少幾個是小寫的實詞；專有名詞連在一起、`The Lord of the Rings` 這類名稱不算。
	private static let minimumContentWords: Int = 2

	/// 名稱裡也會小寫的虛詞。
	private static let functionWords: Set<String> = [
		"a", "an", "and", "at", "by", "for", "from", "in", "of", "on", "or", "the", "to", "with",
		"de", "del", "feat", "la", "van", "von", "vs"
	]

	/// 沒翻的英文；整段沒有漢字時，有兩個以上的單字、其中一個是小寫的實詞就算。
	///
	/// - Parameters:
	///   - translation: 譯文。
	///   - kept: 用語表指定的譯詞，含英文也不算沒翻。
	internal static func untranslated(in translation: String, except kept: [String]) -> [String] {
		let hasIdeographs: Bool = translation.contains(where: ChineseVariant.isIdeograph)
		return runs(in: .init(kept.reduce(translation) { $0.replacing($1, with: "\n") })).filter { run in
			let words: [String] = run
				.split { " ,".contains($0) }
				.map { String($0) }
				.filter { $0.contains(where: \.isLetter) }
			let contentWords: [String] = words.filter { $0 == $0.lowercased() && !functionWords.contains($0) }
			return words.count >= (hasIdeographs ? minimumWords : 2)
				&& contentWords.count >= (hasIdeographs ? minimumContentWords : 1)
		}
	}

	/// 切出只有英文字母、空格、逗號、撇號與連字號的片段；程式碼與網址跳過。
	private static func runs(in characters: [Character]) -> [String] {
		let literals: [Int: Int] = LiteralSpan.ends(in: characters)
		var runs: [String] = []
		var current: String = ""
		var position: Int = 0
		while position < characters.count {
			let character: Character = characters[position]
			let isEnglish: Bool = character.isASCII && character.isLetter || " ,'’-".contains(character)
			if literals[position] == nil, isEnglish {
				current.append(character)
				position += 1
				continue
			}
			runs.append(current)
			current = ""
			position = literals[position] ?? position + 1
		}
		runs.append(current)
		return runs.map { $0.trimmingCharacters(in: .letters.inverted) }
	}
}
