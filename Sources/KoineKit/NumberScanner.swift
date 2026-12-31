//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

import Foundation

/// 找出原文有、繁體中文譯文裡不見的數字。
internal enum NumberScanner {

	/// 數字後面接著這些字時，換成中文常會改寫（`20k` 是 2 萬、`3 PM` 是 15 點），不檢查。
	private static let rewrittenUnits: Set<String> = ["k", "m", "b", "bn", "mil", "am", "pm"]

	/// 同上，比對開頭，涵蓋單複數與幾種語言的寫法。
	private static let rewrittenPrefixes: [String] = [
		"thousand", "million", "billion", "trillion", "milliard", "millon", "millón", "tausend", "만", "억"
	]

	/// 單個數字的國字；年份會逐字寫（二〇二六）。
	private static let numerals: [Character] = .init("〇一二三四五六七八九")

	/// 比對之前先統一的國字寫法。
	private static let variants: [String: String] = [
		"零": "〇", "兩": "二", "两": "二", "雙": "二", "双": "二", "百分之百": "百分之一百"
	]

	/// 譯文裡找不到的數字，依原文順序，不重複。
	///
	/// 全形半形、千分位逗號、頭尾多餘的零、國字與「萬」「億」的寫法不同都算有留住。
	/// 原文的寫法有歧義、或帶著「萬」與 `million` 這類倍數時不檢查。
	internal static func missing(in translation: String, of source: String) -> [String] {
		let present: Set<String> = values(in: translation)
		let chinese: String = variants.reduce(translation) { $0.replacingOccurrences(of: $1.key, with: $1.value) }
		var seen: Set<String> = []
		var followsMultiplier: Bool = false
		return NumberToken.tokens(in: source).compactMap { token in
			// 「25 萬 5000」是一個數字，後半段也不檢查。
			let isPartial: Bool = followsMultiplier || token.hasMultiplier
			followsMultiplier = token.hasMultiplier
			guard
				!isPartial,
				!token.isAmbiguous,
				!isRewritten(token.unit),
				!present.contains(token.value),
				!spellings(of: token.value).contains(where: { chinese.contains($0) }),
				seen.insert(token.value).inserted
			else { return nil }
			return token.value
		}
	}

	/// 一段文字裡用阿拉伯數字寫的每個數值，時刻與範圍拆開、「萬」乘開；零不算，`8:00` 常寫成 8 點。
	internal static func amounts(in text: String) -> Set<String> {
		let amounts: [String] = NumberToken.tokens(in: text)
			.flatMap(\.parts)
			.map { $0.amount == 0 ? $0.value : $0.amount.description }
		return Set(amounts).subtracting(["0"])
	}

	/// 譯文裡有的數字；「1 萬 5000」分成兩個，加起來的也算。
	private static func values(in translation: String) -> Set<String> {
		var values: Set<String> = []
		var total: Decimal = 0
		for token in NumberToken.tokens(in: translation).flatMap(\.parts) {
			values.formUnion([token.value, token.amount.description, (total + token.amount).description])
			// 還是有歧義就連逗號與小數點都拆開，`1,2,3` 裡有 1、2 與 3。
			if token.isAmbiguous { values.formUnion(token.value.split { !$0.isNumber }.map { String($0) }) }
			total = token.hasMultiplier ? total + token.amount : 0
		}
		return values
	}

	/// 單位會不會讓數字在中文裡換一種寫法。
	private static func isRewritten(_ unit: String) -> Bool {
		rewrittenUnits.contains(unit) || rewrittenPrefixes.contains { unit.hasPrefix($0) }
	}

	/// 整數的國字寫法：「二千〇二十六」與「二〇二六」。
	private static func spellings(of value: String) -> [String] {
		guard let integer: Int = .init(value) else { return [] }
		let formatter: NumberFormatter = .init()
		formatter.numberStyle = .spellOut
		formatter.locale = .init(identifier: "zh-Hant")
		let spelled: String? = formatter.string(from: .init(value: integer))?.replacingOccurrences(of: "零", with: "〇")
		let digits: String = .init(value.compactMap(\.wholeNumberValue).map { numerals[$0] })
		return [spelled ?? digits, digits]
	}
}
