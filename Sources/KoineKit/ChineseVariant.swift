//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

import CoreFoundation
import Foundation

/// 找出繁體中文譯文裡不該有的簡體字與台語漢字；以台灣的用字為準。
internal enum ChineseVariant {

	/// 收了台灣大多數用字的編碼。
	private static let big5: String.Encoding = .init(
		rawValue: CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.big5.rawValue))
	)

	/// 「么」在台灣是正字（老么），只有這些詞裡是「麼」的簡體。
	private static let simplifiedWords: [String] = ["要么", "什么", "怎么", "那么", "多么"]

	/// Big5 沒有、轉換時會變，但台灣也這樣寫的字（磅礴、坂本、讚美祢）。
	private static let traditionalExceptions: Set<String> = ["礴", "坂", "祢", "恒", "咤", "俣", "亘", "叁"]

	/// 只在台語漢字裡這樣寫的詞；「伊」「咱」「毋」單獨出現在中文裡也通，不列。
	private static let taiwaneseWords: [String] = [
		"佇", "佮", "毋是", "毋過", "毋通", "毋知", "毋但", "袂當", "袂使", "袂曉", "啥物", "按呢", "囡仔", "遮爾", "遐爾"
	]

	/// 含有上面的字、但在中文裡通用的詞。
	private static let commonWords: [String] = [
		"佇列", "佇立", "佇足", "佇候", "佇留", "佇望", "佇聽", "凝佇", "延佇", "聯袂", "連袂", "分袂"
	]

	/// 簡體字，不重複；「后」「里」這類繁體也有的字分不出來，不算。
	internal static func simplified(in translation: String, of source: String) -> [String] {
		let quoted: String = quotable(in: source)
		var seen: Set<String> = []
		let characters: [String] = translation
			.filter { isIdeograph($0) && !quoted.contains($0) }
			.map { String($0) }
			.filter { isSimplified($0) && seen.insert($0).inserted }
		return characters + simplifiedWords.filter { translation.contains($0) && !quoted.contains($0) }
	}

	/// 台語漢字的詞。
	internal static func taiwanese(in translation: String, of source: String) -> [String] {
		let quoted: String = quotable(in: source)
		let text: String = commonWords.reduce(translation) { $0.replacingOccurrences(of: $1, with: " ") }
		return taiwaneseWords.filter { text.contains($0) && !quoted.contains($0) }
	}

	/// 是不是漢字。
	internal static func isIdeograph(_ character: Character) -> Bool {
		character.unicodeScalars.first?.properties.isIdeographic == true
	}

	/// 譯文可以照樣引用的原文；原文本身就以漢字為主時沒有引用可言，字留著就是沒翻。
	private static func quotable(in source: String) -> String {
		let letters: String = source.filter(\.isLetter)
		return letters.filter(isIdeograph).count * 2 > letters.count ? "" : source
	}

	/// Big5 沒有、轉成繁體又會變的字；只看 Big5 會把「酶」「肽」這類繁簡同形的字也算進來。
	private static func isSimplified(_ character: String) -> Bool {
		guard
			!traditionalExceptions.contains(character),
			!character.canBeConverted(to: big5),
			let converted: String = character.applyingTransform(.init("Hans-Hant"), reverse: false)
		else { return false }
		return converted != character
	}
}
