//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

import Foundation

/// 檢查譯文有沒有看得出來的毛病；不呼叫任何模型。
public enum TranslationInspector {

	/// 列出一段譯文的毛病；空的代表沒看到。
	///
	/// 目標不是繁體中文時只檢查用語。簡體字與台語以台灣的用字為準；外文原文裡引用的不算。
	/// 刻意保留的英文歌名、名稱或指令可能被當成沒翻，要保留就放進用語表或加反引號。
	/// 數字換一種說法（`7 days` 譯成「一週」）也會列出來，只能當成提示。
	///
	/// - Parameters:
	///   - translation: 譯文。
	///   - source: 原文；有用語表的話是換詞之前的。
	///   - target: 目標語言。
	///   - substitution: 換詞的結果；沒用用語表就不必給。
	public static func defects(
		in translation: String,
		of source: String,
		to target: Locale.Language,
		substitution: GlossarySubstitution? = nil
	) -> [TranslationDefect] {
		var defects: [TranslationDefect] = []
		if Locale.Language(identifier: target.maximalIdentifier).script?.identifier == "Hant" {
			let simplified: [String] = ChineseVariant.simplified(in: translation, of: source)
			if !simplified.isEmpty { defects.append(.simplifiedChinese(simplified)) }
			let taiwanese: [String] = ChineseVariant.taiwanese(in: translation, of: source)
			if !taiwanese.isEmpty { defects.append(.taiwanese(taiwanese)) }
			let kept: [String] = substitution?.appliedTerms.map(\.target) ?? []
			let untranslated: [String] = EnglishRun.untranslated(in: translation, except: kept)
			if !untranslated.isEmpty { defects.append(.untranslated(untranslated)) }
			let numbers: [String] = NumberScanner.missing(in: translation, of: source)
			if !numbers.isEmpty { defects.append(.missingNumbers(numbers)) }
		}
		let terms: [GlossaryTerm] = substitution?.missingTerms(in: translation) ?? []
		if !terms.isEmpty { defects.append(.missingTerms(terms)) }
		return defects
	}
}
