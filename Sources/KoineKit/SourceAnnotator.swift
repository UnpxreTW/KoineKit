//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

/// 在譯文裡替詞附上原文；記得哪些詞附過，同一份文件只附一次。
internal struct SourceAnnotator {

	/// 已經出現過、不必再附的譯詞。
	private var seen: Set<[Character]> = []

	/// 一個詞與折疊好的原文、譯詞。
	private struct Candidate {

		/// 英文譯詞後面可以接的字尾；接其他字母就是別的字，`framework` 不是 `frame`。
		private static let suffixes: [String] = ["", "s", "es"]

		/// 對應的詞。
		internal let term: GlossaryTerm

		/// 折疊後的原文。
		internal let source: FoldedText

		/// 折疊後的譯詞。
		internal let target: FoldedText

		/// 譯詞整個大寫，例如 `IT`；譯文也要是大寫才算，否則會和 `it` 混在一起。
		private let isUppercase: Bool

		/// 折疊好備用。
		internal init(_ term: GlossaryTerm) {
			self.term = term
			source = .init(term.source)
			target = .init(term.target)
			isUppercase = term.target.contains(where: \.isUppercase) && !term.target.contains(where: \.isLowercase)
		}

		/// 這個詞從 `start` 開始出現時的終點（不含），連同字尾；不是就回 `nil`。
		///
		/// 比 `missingTerms(in:)` 嚴：那邊誤中只是少報，這裡誤中會把括號附到別的字上。
		///
		/// - Parameters:
		///   - text: 折疊後的譯文。
		///   - original: `text` 折疊前的同一段文字，用來看原本的大小寫。
		///   - start: 從 `text` 的第幾個字元開始比對。
		internal func end(in text: FoldedText, of original: [Character], at start: Int) -> Int? {
			guard let end: Int = text.end(of: target, at: start) else { return nil }
			let matched: ArraySlice<Character> = original[text.origins[start] ... text.origins[end - 1]]
			if isUppercase, matched.contains(where: \.isLowercase) { return nil }
			guard text.characters[end - 1].isSpacedWord else { return end }
			// 韓文助詞直接接在名詞後面，不算字尾，括號放在助詞前。
			let suffix: ArraySlice<Character> = text.characters[end...].prefix { $0.isSpacedWord && !$0.isHangul }
			guard Self.suffixes.contains(String(suffix)) else { return nil }
			// 縮寫的複數是小寫的 s（`GPUs`）；大寫就是另一個縮寫，`HTTPS` 不是 `HTTP`。
			if isUppercase, !suffix.isEmpty {
				let written: ArraySlice<Character> = original[text.origins[end] ... text.origins[suffix.endIndex - 1]]
				if written.contains(where: \.isUppercase) { return nil }
			}
			return suffix.endIndex
		}
	}

	/// 一個要插進譯文的括號。
	private struct Insertion {

		/// 插在原文字第幾個字元之前。
		internal let offset: Int

		/// 插入的文字。
		internal let text: String
	}

	/// 替一段譯文附上原文。
	///
	/// 由左到右找，同一個位置取最長的詞，「治療吸收」裡的「吸收」因此不算出現；程式碼與網址跳過。
	internal mutating func annotate(_ translation: GlossaryTranslation) -> String {
		guard translation.appliedTerms.contains(where: \.showsSource) else { return translation.text }
		let original: [Character] = .init(translation.text)
		let text: FoldedText = .init(translation.text)
		let literals: [Int: Int] = LiteralSpan.ends(in: original)
		let candidates: [Candidate] = translation.appliedTerms
			.map(Candidate.init)
			.sorted { $0.target.pattern.count > $1.target.pattern.count }
		var insertions: [Insertion] = []
		var position: Int = 0
		while position < text.characters.count {
			if let end: Int = literals[text.origins[position]] {
				while position < text.characters.count, text.origins[position] < end { position += 1 }
				continue
			}
			let matches: [Candidate] = candidates.filter { $0.end(in: text, of: original, at: position) != nil }
			guard
				let longest: Candidate = matches.first,
				let end: Int = longest.end(in: text, of: original, at: position)
			else {
				position += 1
				continue
			}
			position = end
			guard
				let term: GlossaryTerm = Self.annotated(among: matches.filter { $0.target.pattern == longest.target.pattern }),
				seen.insert(longest.target.pattern).inserted
			else { continue }
			if !Self.isAnnotated(text, at: end, with: term) {
				insertions.append(.init(offset: text.origins[end - 1] + 1, text: Self.annotation(for: term)))
			}
		}
		return Self.inserting(insertions, into: original)
	}

	/// 譯詞相同的幾個詞裡要附哪一個；都沒開啟就回 `nil`。
	///
	/// 原文除了大小寫、全形半形與空白之外還有差別時也回 `nil`：看譯文分不出是哪一個，附了可能是錯的。
	private static func annotated(among candidates: [Candidate]) -> GlossaryTerm? {
		guard Set(candidates.map(\.source.pattern)).count == 1 else { return nil }
		return candidates.first { $0.term.showsSource && $0.source.pattern != $0.target.pattern }?.term
	}

	/// 後面是不是已經有括號附著同樣的原文。
	private static func isAnnotated(_ text: FoldedText, at end: Int, with term: GlossaryTerm) -> Bool {
		let expected: [Character] = ["("] + FoldedText(term.source).pattern + [")"]
		let rest: [Character] = text.characters[end...].filter { $0 != " " }
		return rest.starts(with: expected.filter { $0 != " " })
	}

	/// 括號的樣子：譯詞含中日文、泰文等不以空格分詞的文字用全形，其他用半形並空一格。
	private static func annotation(for term: GlossaryTerm) -> String {
		term.target.contains { $0.isWord && !$0.isSpacedWord } ? "（\(term.source)）" : " (\(term.source))"
	}

	/// 把括號插進文字；`insertions` 已依位置排好。
	private static func inserting(_ insertions: [Insertion], into original: [Character]) -> String {
		var result: String = ""
		var start: Int = 0
		for insertion in insertions {
			result.append(contentsOf: original[start ..< insertion.offset])
			result.append(insertion.text)
			start = insertion.offset
		}
		result.append(contentsOf: original[start...])
		return result
	}
}
