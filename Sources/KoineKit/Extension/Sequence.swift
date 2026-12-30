//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

extension Sequence<GlossaryTranslation> {

	/// 把一份文件的各段譯文依閱讀順序傳入，替開啟 `showsSource` 的詞在第一次出現時附上原文。
	///
	/// ```swift
	/// let glossary: Glossary = .init([.init(source: "cooldown", target: "冷卻時間", showsSource: true)])
	/// // 各段翻完、依順序放進 paragraphs 之後：
	/// let annotated: [GlossaryTranslation] = paragraphs.annotatingFirstUses()
	/// let text: String = annotated.map(\.text).joined(separator: "\n")
	/// ```
	///
	/// - Important: 一次呼叫算一份文件；同一個譯詞只附一次，後面的段落不再重複。
	///
	/// - 括號在翻完後才加，翻譯引擎看不到，裡面的原文不會被改寫。
	/// - 引擎把詞改掉的段落沒有地方可附，順延到下一次出現。
	/// - 只看這一段有換到的詞，譯文碰巧出現同樣的字不算。
	/// - 同一段有不同的原文共用一個譯詞時不附：看譯文分不出是哪一個。
	///
	/// - Returns: 只有 `text` 可能不同，順序與數量不變。
	public func annotatingFirstUses() -> [GlossaryTranslation] {
		var annotator: SourceAnnotator = .init()
		return map { translation in
			.init(
				text: annotator.annotate(translation),
				appliedTerms: translation.appliedTerms,
				missingTerms: translation.missingTerms
			)
		}
	}
}
