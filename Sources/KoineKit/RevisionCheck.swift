//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

import Foundation

/// 判斷一段譯文要不要修，以及修完的能不能採用。
internal struct RevisionCheck {

	/// 譯文超過這個字數不修：在 Mac 上實測大約每秒 60 字，較慢的裝置會等到逾時。
	private static let maximumLength: Int = 300

	/// 只會出現在給模型的內容裡的字，譯文裡多出來就是模型照抄了。
	private static let promptMarks: [String] = ["Glossary:", "Draft (", "Corrected translation", "=>"]

	/// 原文與原本的譯文。
	private let draft: TranslationDraft

	/// 目標語言。
	private let target: Locale.Language

	/// 原本的譯文的毛病。
	private let findings: Set<String>

	/// 檢查一段原本的譯文。
	///
	/// - Parameters:
	///   - draft: 原文與原本的譯文。
	///   - target: 目標語言。
	internal init(_ draft: TranslationDraft, to target: Locale.Language) {
		self.draft = draft
		self.target = target
		self.findings = Self.findings(in: draft.translation.text, of: draft, to: target)
	}

	/// 要不要修；只有數字不見時不修，數字換一種說法也會被列出來。
	internal var needsRevision: Bool {
		draft.translation.text.count <= Self.maximumLength
			&& findings.contains { !$0.hasPrefix("number:") }
	}

	/// 修完的譯文能不能採用：毛病變少、沒有多出新的，而且沒有動到不該動的。
	internal func accepts(_ text: String) -> Bool {
		let original: String = draft.translation.text
		let remaining: Set<String> = Self.findings(in: text, of: draft, to: target)
		let known: String = draft.source + "\n" + original
		let width: Int = Self.width(of: original)
		// 整段沒翻的英文譯成中文會短很多。
		let minimumWidth: Int = original.contains(where: ChineseVariant.isIdeograph) ? width / 2 : width / 4
		let hasSameLines: Bool = text.filter(\.isNewline).count == original.filter(\.isNewline).count
		let hasSimilarLength: Bool = (minimumWidth ... width * 2).contains(Self.width(of: text))
		let leaksPrompt: Bool = Self.promptMarks.contains { text.contains($0) && !known.contains($0) }
		let keepsLiterals: Bool = Self.literals(in: original).allSatisfy { text.contains($0) }
		return remaining.isStrictSubset(of: findings)
			&& hasSameLines
			&& hasSimilarLength
			&& !leaksPrompt
			&& keepsLiterals
			&& keepsNumbers(text)
	}

	/// 原本的譯文的數字都還在，也沒有多出原文與原本的譯文都沒有的。
	///
	/// 寧可退回修對的（`December 5` 寫成 12 月 5 日會多出 12），也不收下改錯的。
	private func keepsNumbers(_ text: String) -> Bool {
		let original: String = draft.translation.text
		let numbers: Set<String> = NumberScanner.amounts(in: text)
		let expected: Set<String> = NumberScanner.amounts(in: original)
		return expected.isSubset(of: numbers)
			&& numbers.isSubset(of: expected.union(NumberScanner.amounts(in: draft.source)))
	}

	/// 逐項列出毛病，方便比較修改前後。
	private static func findings(
		in text: String,
		of draft: TranslationDraft,
		to target: Locale.Language
	) -> Set<String> {
		let substitution: GlossarySubstitution = .init(
			text: draft.source,
			appliedTerms: draft.translation.appliedTerms
		)
		let defects: [TranslationDefect] = TranslationInspector.defects(
			in: text,
			of: draft.source,
			to: target,
			substitution: substitution
		)
		return .init(
			defects.flatMap { (defect: TranslationDefect) -> [String] in
				switch defect {
				case let .simplifiedChinese(characters): characters.map { "simplified:" + $0 }
				case let .taiwanese(words): words.map { "taiwanese:" + $0 }
				case let .untranslated(runs): runs.map { "untranslated:" + $0 }
				case let .missingNumbers(numbers): numbers.map { "number:" + $0 }
				case let .missingTerms(terms): terms.map { "term:" + $0.target }
				}
			}
		)
	}

	/// 程式碼與網址。
	private static func literals(in text: String) -> [String] {
		let characters: [Character] = .init(text)
		return LiteralSpan.ends(in: characters).map { String(characters[$0.key ..< $0.value]) }
	}

	/// 大約的寬度，漢字算兩格；英文翻成中文字數會少很多，只比字數會誤判。
	private static func width(of text: String) -> Int {
		text.reduce(0) { $0 + (ChineseVariant.isIdeograph($1) ? 2 : 1) }
	}
}
