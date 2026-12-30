//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

import Foundation

/// BCP-47 語言標籤的比對。
public enum LanguageTag {

	/// 漢字書寫系統的子標籤。
	private static let hanScripts: Set<String> = ["Hans", "Hant", "Hani"]

	/// 來源語是否**已經滿足**目標語（滿足＝這段文字不必翻）。
	///
	/// 比對在補齊 likely subtags 之後做，故 `zh-TW` 與 `zh-Hant`、`zh-CN` 與 `zh-Hans` 各自
	/// 視為同一件事——兩種寫法都常見，逐字比字串會讓前者永遠判成「要翻」。
	///
	/// - Warning: 書寫系統不同即不滿足：`zh-Hans` 對 `zh-Hant` 回 `false`，簡體段因此會走到
	///   翻譯，簡體轉繁體靠的就是這一點。
	/// - Warning: 裸 `zh` 經補齊後落在簡體（CLDR 的 likely subtag 預設），對繁體目標判不滿足、
	///   原文已是繁體時會多翻一次。
	public static func satisfies(source: String, target: String) -> Bool {
		let resolvedSource: Locale.Language = .init(
			identifier: Locale.Language(identifier: source).maximalIdentifier
		)
		let resolvedTarget: Locale.Language = .init(
			identifier: Locale.Language(identifier: target).maximalIdentifier
		)
		guard
			let sourceCode: String = resolvedSource.languageCode?.identifier,
			let targetCode: String = resolvedTarget.languageCode?.identifier,
			sourceCode == targetCode
		else { return false }
		return resolvedSource.script?.identifier == resolvedTarget.script?.identifier
	}

	/// 這段文字看起來像不像 `tag` 所宣告的書寫系統。
	///
	/// 只對漢字書寫系統有意見，其餘一律回 `true`（不表態）：問題出在漢字這一側——`zh-Hant`
	/// 文件裡的 `Home`／`Menu` 這類短英文字串，標籤說它們已達目標語，但內容一個漢字都沒有。
	///
	/// 適合在標籤不是由內容偵測得來時使用；偵測得出語言時，直接採信偵測結果。
	///
	/// - Warning: 只看 Unicode 的 `Ideographic` 屬性，部首字元與 `々` 不算。整段只有這些字元時會回
	///   `false`，代價是多翻一次。
	public static func content(_ text: String, looksLike tag: String) -> Bool {
		let resolved: Locale.Language = .init(identifier: Locale.Language(identifier: tag).maximalIdentifier)
		guard
			let script: String = resolved.script?.identifier,
			hanScripts.contains(script)
		else { return true }
		return text.unicodeScalars.contains { $0.properties.isIdeographic }
	}
}
