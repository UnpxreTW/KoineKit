//
//  KoineKitTests
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Apache License 2.0. See LICENSES/Apache-2.0.txt for details.
//
//  SPDX-License-Identifier: Apache-2.0

import Foundation
import KoineKit
import Testing

// MARK: - TranslationInspectorTests

private final class TranslationInspectorTests {

	/// 沒有毛病的譯文一條都不報；語感不順、專有名詞保留英文都不算。
	@Test(
		arguments: [
			("Restart the player after changing the volume.", "改完音量之後重新啟動播放器。"),
			("Works in Safari, Chrome, Firefox, and Edge.", "可在 Safari, Chrome, Firefox, Edge 使用。"),
			("He saw The Lord of the Rings.", "他看了 The Lord of the Rings。"),
			("Uses end-to-end encryption by default.", "預設使用 end-to-end encryption 技術。"),
			("Tap the save a copy button.", "按下 save new copy 按鈕。"),
			("Open Data Center settings now.", "打開 Data Center Settings now 頁面。"),
			("Run `git push origin main now` first.", "先執行 `git push origin main now`。"),
			("Add the message to the queue.", "把訊息加入佇列。"),
			("They waited, then hosted together.", "佇足、佇候、佇留、佇望、佇聽、凝佇、延佇之後，聯袂當主持人。"),
			("They came and left together.", "他們連袂使場面熱鬧，又分袂當天就走。"),
			("The enzyme breaks down the peptide.", "這種酶會分解胜肽，綫條也一樣。"),
			("Play Daft Punk - One More Time - Live.", "播放 Daft Punk - One More Time - Live。"),
			("Taylor Swift - Fortnight", "Taylor Swift - Fortnight"),
			("Names and phrases.", "氣勢磅礴、叱咤風雲、亘古，恒生指數、水俣、坂本龍一、讚美祢、叁仟元。"),
			("Rio de Janeiro", "Rio de Janeiro"),
			("He is the youngest of 1,200 students.", "他是 1200 名學生裡的老么。"),
			("Meet behind the station.", "在車站后面見，她在那里佇立很久。")
		]
	)
	private func `clean translations have no defects`(source: String, translation: String) {
		#expect(defects(in: translation, of: source).isEmpty)
	}

	/// 數字換了寫法但沒有不見的譯文，一條都不報。
	@Test(
		arguments: [
			("Fixed 3 bugs in version 1.2.0.", "修正 1.2.0 版的三個錯誤。"),
			("It takes 2 people.", "需要兩個人。"),
			("It takes 12 months.", "需要十二個月。"),
			("She turned 20 in 2026.", "她在二〇二六年滿二十歲。"),
			("About 50,000 people paid $1.50.", "大約 5 萬人付了 1.5 美元。"),
			("Over 1,500,000 copies sold.", "賣出超過 150 萬份。"),
			("About 15,000 of 123,456,789.", "1 億 2345 萬 6789 人裡的 1 萬 5000 人。"),
			("5万人が参加。", "有 50,000 人參加。"),
			("5 萬人參加。", "有 50,000 人參加。"),
			("1億2,345万6789人", "123,456,789 人"),
			("Es kostet 3,50 Euro.", "要價 3.5 歐元。"),
			("1.500 euros", "1500 歐元"),
			("1 500 000 abonnés", "150 萬名訂閱者"),
			("20 millones de vistas", "2000 萬次觀看"),
			("20-30 people on 03/05", "3 月 5 日有二、三十人"),
			("Works 100% of the time.", "百分之百有效。"),
			("Starts at minute 30.", "10:30 開始。"),
			("The city has 12,340 residents.", "該市有 1.234 萬名居民。"),
			("Rated 4.5 out of 5 after 1.5 to 2 hours.", "用了 1.5-2 小時，評分 4.5/5。"),
			("Between 10,000 and 20,000 people came.", "有 10,000–20,000 人參加。"),
			("Between 100,000 and 200,000 people came.", "有 10-20 萬人參加。"),
			("Between 300,000 and 400,000 people came.", "有 30～40 萬人參加。"),
			("It opens at 9 on March 5, 2026.", "2026/03/05 09:00 開門。"),
			("Do steps 1, 2 and 3.", "做步驟 1,2,3。"),
			("The channel has 20 million subscribers.", "頻道有 2000 萬人訂閱。"),
			("Meet at 3 p.m. on day 05.", "第 5 天 15:00 見。"),
			("The show starts at 20:30.", "節目晚上八點半開始。"),
			("Set the volume to 80. After 150 seconds it stops.", "將音量設為 80，150 秒後停止。")
		]
	)
	private func `rewritten numbers are not missing`(source: String, translation: String) {
		#expect(defects(in: translation, of: source).isEmpty)
	}

	/// 簡體字逐字列出、不重複；「么」只在特定的詞裡算。
	@Test
	private func `simplified characters are reported`() {
		#expect(
			defects(in: "请重新启动，请稍候。", of: "Please restart and wait.")
				== [.simplifiedChinese(["请", "启", "动"])]
		)
		#expect(defects(in: "要么重試，要么放棄。", of: "Either retry or give up.") == [.simplifiedChinese(["要么"])])
		#expect(
			defects(in: "什么、怎么、那么、多么。", of: "What, how, then, so.")
				== [.simplifiedChinese(["什么", "怎么", "那么", "多么"])]
		)
	}

	/// 原文就是簡體中文時，留著的簡體字照樣列出。
	@Test
	private func `simplified source left as is is reported`() {
		#expect(defects(in: "请稍候。", of: "请稍候。") == [.simplifiedChinese(["请"])])
	}

	/// 台語漢字列出是哪些詞。
	@Test
	private func `taiwanese wording is reported`() {
		#expect(defects(in: "檔案毋是放佇這裡。", of: "The file is not here.") == [.taiwanese(["佇", "毋是"])])
		#expect(defects(in: "毋通按呢做。", of: "Do not do this.") == [.taiwanese(["毋通", "按呢"])])
		#expect(
			defects(in: "佮、毋過、毋知、毋但、袂當、袂使、袂曉、啥物、囡仔、遮爾、遐爾。", of: "Words.")
				== [.taiwanese(["佮", "毋過", "毋知", "毋但", "袂當", "袂使", "袂曉", "啥物", "囡仔", "遮爾", "遐爾"])]
		)
	}

	/// 沒翻的英文：夾在中文裡的一長串，或整段都沒翻。
	@Test
	private func `untranslated english is reported`() {
		#expect(
			defects(in: "按下按鈕，then press Enter Key。", of: "Press the button, then press Enter Key.")
				== [.untranslated(["then press Enter Key"])]
		)
		#expect(defects(in: "Restart the player", of: "Restart the player") == [.untranslated(["Restart the player"])])
	}

	/// 用語表指定保留英文的詞不算沒翻。
	@Test
	private func `glossary terms may stay in english`() {
		let glossary: Glossary = ["All you need is love": "All you need is love"]
		let source: String = "She sang All you need is love."
		let result: [TranslationDefect] = defects(
			in: "她唱了 All you need is love。",
			of: source,
			substitution: glossary.substitute(in: source)
		)
		#expect(result.isEmpty)
	}

	/// 不見的數字依原文順序列出；全形不同不算。
	@Test
	private func `missing numbers are reported`() {
		#expect(defects(in: "音量從１５調到最大。", of: "Raise the volume from 15 to 80.") == [.missingNumbers(["80"])])
		#expect(
			defects(in: "更新到新版。", of: "Update from 1.2.0 to 1.3.0, then 1.2.0.")
				== [.missingNumbers(["1.2.0", "1.3.0"])]
		)
		#expect(defects(in: "適用 18.2.1 版。", of: "Requires 18.2.") == [.missingNumbers(["18.2"])])
		#expect(defects(in: "跑很遠。", of: "Run 20 miles and 0.5 laps.") == [.missingNumbers(["20", "0.5"])])
	}

	/// 用語沒留住時列出是哪些。
	@Test
	private func `missing terms are reported`() {
		let glossary: Glossary = ["playhead": "播放頭"]
		let result: [TranslationDefect] = defects(
			in: "拖曳播放指針。",
			of: "Drag the playhead.",
			substitution: glossary.substitute(in: "Drag the playhead.")
		)
		#expect(result == [.missingTerms([GlossaryTerm(source: "playhead", target: "播放頭")])])
	}

	/// 外文原文裡引用的簡體字與台語不算。
	@Test
	private func `quoted source text is not a defect`() {
		#expect(defects(in: "招牌寫著「请」「什么」與「毋通」。", of: "The sign reads 请, 什么 and 毋通.").isEmpty)
	}

	/// 目標不是繁體中文時，只檢查用語。
	@Test
	private func `chinese checks need a traditional chinese target`() {
		let source: String = "Restart the player 2 times."
		#expect(defects(in: "请重新启动。", of: source, to: "zh-CN").isEmpty)
		#expect(defects(in: "请重新啟動兩次。", of: source, to: "zh-TW") == [.simplifiedChinese(["请"])])
	}

	/// 一段有好幾種毛病時都列出來。
	@Test
	private func `several defects are reported together`() {
		let result: [TranslationDefect] = defects(in: "这個檔案毋是空的。", of: "The file has 12 lines.")
		#expect(result == [.simplifiedChinese(["这"]), .taiwanese(["毋是"]), .missingNumbers(["12"])])
	}

	/// 檢查一段譯文，預設以繁體中文為目標、不帶用語表。
	private func defects(
		in translation: String,
		of source: String,
		to target: String = "zh-Hant",
		substitution: GlossarySubstitution? = nil
	) -> [TranslationDefect] {
		TranslationInspector.defects(
			in: translation,
			of: source,
			to: .init(identifier: target),
			substitution: substitution
		)
	}
}
