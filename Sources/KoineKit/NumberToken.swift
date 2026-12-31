//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

import Foundation

/// 文字裡的一個數字，連同緊接在後面的單位。
internal struct NumberToken {

	/// 中文與日文接在數字後面的倍數。
	private static let multipliers: [Character: Decimal] = [
		"百": 100, "千": 1_000, "萬": 10_000, "万": 10_000, "億": 100_000_000, "亿": 100_000_000
	]

	/// 去掉千分位逗號與頭尾多餘的零；寫法有歧義時照原樣。
	internal let value: String

	/// 緊接在後面的字，小寫、去掉句點；沒有就是空的。`10 多萬` 的「多」略過，單位是「萬」。
	internal let unit: String

	/// 寫法有沒有歧義：時刻、日期、範圍，或 `3,50`、`1.500`、`1 500` 這類各國讀法不同的寫法。
	internal let isAmbiguous: Bool

	/// 單位是不是「萬」「億」這類倍數。
	internal var hasMultiplier: Bool {
		unit.first.map { Self.multipliers.keys.contains($0) } ?? false
	}

	/// 把「5 萬」乘開成 50000；版本號（`1.2.0`）這類不是單一數值的算 0。
	internal var amount: Decimal {
		guard
			["", "."].contains(value.filter { !$0.isNumber }),
			let number: Decimal = .init(string: value)
		else { return 0 }
		// 只看開頭連續的倍數，`3 家百貨公司` 的「百」不算。
		return unit
			.prefix { Self.multipliers[$0] != nil }
			.reduce(number) { $0 * (Self.multipliers[$1] ?? 1) }
	}

	/// 拆開範圍、時刻與日期裡相連的數字，單位算在每一個上；`10-20 萬` 是 10 萬與 20 萬。
	internal var parts: [NumberToken] {
		guard isAmbiguous else { return [self] }
		return value
			.split { ":/ ~–-".contains($0) }
			.map { .init(digits: String($0), unit: unit) }
	}

	/// 整理一個數字的寫法。
	private init(digits: String, unit: String) {
		self.unit = unit.filter { $0 != "." }.lowercased()
		let isGrouped: Bool = digits.wholeMatch(of: /[0-9]{1,3}(,[0-9]{3})+(\.[0-9]+)?/) != nil
		let isPlain: Bool = digits.wholeMatch(of: /[0-9]+(\.[0-9]+)*/) != nil
		let mayBeGrouped: Bool = digits.wholeMatch(of: /[0-9]{1,3}\.[0-9]{3}/) != nil
		self.isAmbiguous = !isGrouped && !isPlain || mayBeGrouped
		if isAmbiguous {
			self.value = digits
			return
		}
		var value: String = digits.replacingOccurrences(of: ",", with: "")
		// 只有一個小數點才去尾端的零；`1.2.0` 是版本號，照原樣比。
		if value.filter({ $0 == "." }).count == 1 {
			while value.last == "0" { value.removeLast() }
			if value.last == "." { value.removeLast() }
		}
		while value.count > 1, value.first == "0", value.dropFirst().first != "." { value.removeFirst() }
		self.value = value
	}

	/// 依序切出一段文字裡的數字。
	internal static func tokens(in text: String) -> [NumberToken] {
		// 先換掉全形的標點，免得折成半形之後把前後兩個數字連在一起；「10 多萬」的「多」略過，才看得到倍數。
		text
			.replacing(/[，：．－／\u{3000}]/, with: "\n")
			.folding(options: .widthInsensitive, locale: nil)
			.matches(of: /([0-9]+(?:[.,:\/ ~–\-][0-9]+)*) *[多幾几餘余來来]?([百千萬万億亿]+|[\p{L}.]*)/)
			.map { .init(digits: String($0.1), unit: String($0.2)) }
	}
}
