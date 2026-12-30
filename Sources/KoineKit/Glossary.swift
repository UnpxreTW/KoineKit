//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

/// 用語表：哪些詞要固定換成什麼。
///
/// 內容由 App 決定。同一個詞在不同領域意思不同，所以套件不內建各領域的詞，由 App 依使用的地方帶進來。
public struct Glossary: Equatable, Sendable {

	/// 表內的詞；同一個 `source` 只留一筆。
	public let terms: [GlossaryTerm]

	/// 依第一個字元分組、長的在前；建表時備好，翻很多短句時不必每句重排。
	private let entries: [Character: [GlossaryEntry]]

	/// 以一組詞建立；`source` 重複時後面的蓋過前面的，`source` 或 `target` 空白的略過。
	public init(_ terms: [GlossaryTerm]) {
		var positions: [String: Int] = [:]
		var merged: [GlossaryTerm] = []
		for term in terms where ![term.source, term.target].contains(where: { $0.allSatisfy(\.isWhitespace) }) {
			if let position: Int = positions[term.source] {
				merged[position] = term
			} else {
				positions[term.source] = merged.count
				merged.append(term)
			}
		}
		self.terms = merged
		entries = Dictionary(grouping: merged.map(GlossaryEntry.init)) { $0.pattern[0] }
			.mapValues { group in
				group.sorted { $0.pattern.count > $1.pattern.count }
			}
	}

	/// 把好幾份疊成一份，後面的蓋過前面的（例如先放整個領域共用的，再放單一作品自己的）。
	public init(stacking glossaries: [Glossary]) {
		self.init(glossaries.flatMap(\.terms))
	}

	/// 把文字裡的詞換掉。
	///
	/// - 同一個位置有好幾個詞符合時取最長的；換上去的文字不會再被換一次。
	/// - 英文等以空格分詞的文字要整個詞相符，`bar` 不會動到 `toolbar`；中日文沒有詞界，直接比對；
	///   韓文名詞後面可以直接接助詞。
	/// - `http://`、`https://` 開頭的網址，與反引號包住的程式碼不換；網址遇到空白、引號、方括號這類符號
	///   或中文這類非 ASCII 字元就算結束，成對的圓括號除外。
	public func substitute(in text: String) -> GlossarySubstitution {
		let characters: [Character] = .init(text)
		let literals: [Int: Int] = LiteralSpan.ends(in: characters)
		var output: String = ""
		var applied: [GlossaryTerm] = []
		var position: Int = 0
		while position < characters.count {
			if let end: Int = literals[position] {
				output.append(contentsOf: characters[position ..< end])
				position = end
				continue
			}
			let candidates: [GlossaryEntry] = entries[characters[position]] ?? []
			guard let entry: GlossaryEntry = candidates.first(where: { $0.matches(characters, at: position) }) else {
				output.append(characters[position])
				position += 1
				continue
			}
			let end: Int = position + entry.pattern.count
			output.append(entry.replacement(after: output.last, before: end < characters.count ? characters[end] : nil))
			if !applied.contains(entry.term) { applied.append(entry.term) }
			position = end
		}
		return .init(text: output, appliedTerms: applied)
	}
}

extension Glossary: ExpressibleByDictionaryLiteral {

	/// 以字典字面值建立，例如 `["cooldown": "冷卻時間"]`。
	public init(dictionaryLiteral elements: (String, String)...) {
		self.init(elements.map { GlossaryTerm(source: $0.0, target: $0.1) })
	}
}
