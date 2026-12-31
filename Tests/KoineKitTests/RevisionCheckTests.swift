//
//  KoineKitTests
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Apache License 2.0. See LICENSES/Apache-2.0.txt for details.
//
//  SPDX-License-Identifier: Apache-2.0

import Foundation
@testable import KoineKit
import Testing

// MARK: - RevisionCheckTests

private final class RevisionCheckTests {

	/// 看得出毛病才要修；沒毛病，或只有數字不見的不修。
	@Test(
		arguments: [
			("Restart the player.", "重新啟動播放器。", false),
			("Wait 7 days.", "等一週。", false),
			("Please restart.", "请重新啟動。", true),
			("Please wait 7 days.", "请等一週。", true),
			("Do not quit.", "毋通關掉。", true),
			("Restart the player", "Restart the player", true)
		]
	)
	private func `only visible defects need revision`(source: String, draft: String, expected: Bool) {
		#expect(check(draft, of: source).needsRevision == expected)
	}

	/// 300 字以內才修。
	@Test
	private func `long drafts are left alone`() {
		let longest: String = .init(repeating: "毋通關掉。", count: 60)
		#expect(check(longest, of: "Do not quit.").needsRevision)
		#expect(!check(longest + "。", of: "Do not quit.").needsRevision)
	}

	/// 簡體字、台語漢字與沒翻的英文修好就採用。
	@Test(
		arguments: [
			("Please restart.", "请重新啟動。", "請重新啟動。"),
			("Do not quit.", "毋通關掉。", "不要關掉。"),
			("Restart the player", "Restart the player", "重新啟動播放器"),
			("Press the button, then press Enter Key.", "按下按鈕，then press Enter Key。", "按下按鈕，再按 Enter 鍵。"),
			("The application could not be opened.", "The application could not be opened.", "無法開啟程式。"),
			("The meeting starts at 3:30.", "The meeting starts at 3:30.", "會議 3:30 開始。"),
			("Do not visit 3 department stores.", "毋通去 3 家百貨公司。", "不要去 3 家百貨公司。"),
			("Visit 3 department stores.", "Visit 3 department stores.", "造訪 3 家百貨公司。"),
			("Over 100,000 people attended.", "Over 100,000 people attended.", "有 10 多萬人參加。"),
			("Over 100,000 people came.", "有 10 余万人参加。", "有 10 餘萬人參加。"),
			("Nearly 100,000 people came.", "有 10 几万人参加。", "有 10 幾萬人參加。"),
			("About 100,000 people came.", "有 10 來萬人参加。", "有 10 萬人參加。"),
			("About 100,000 people came.", "有 10 来万人参加。", "有 10 來萬人參加。"),
			("Renews at 8:00 unless cancelled.", "毋通忘記，8:00 續訂。", "別忘記，8 點續訂。")
		]
	)
	private func `repaired defects are accepted`(source: String, draft: String, revision: String) {
		#expect(check(draft, of: source).accepts(revision))
	}

	/// 修完沒有變好，或動到不該動的，都不採用。
	@Test(
		arguments: [
			"檔案毋是放佇這裡，共 12 個。",
			"檔案不在這裡，共有幾個。",
			"檔案不在這裡，共 12 个。",
			"檔案不在這裡，\n共 12 個。",
			"Glossary: 檔案不在這裡，共 12 個。",
			"檔案不在這裡，共 12 個，佔 35 MB。",
			"不在，12。",
			"檔案不在這裡，共 12 個。你可以到其他資料夾裡找找看，也可以請別人幫忙一起找。"
		]
	)
	private func `worse revisions are rejected`(revision: String) {
		let subject: RevisionCheck = check("檔案毋是放佇這裡，共 12 個。", of: "The file is not here; 12 in total.")
		#expect(!subject.accepts(revision))
	}

	/// 時刻、範圍與「萬」裡的數字不能動，換行也不能少；整段沒翻的也要守住原文的數字。
	@Test(
		arguments: [
			("毋通遲到，下午 3:30 開始。", "不要遲到，下午 4:30 開始。"),
			("毋通急，要 10-20 分鐘。", "不要急，要 10-30 分鐘。"),
			("毋通急，要 10-20 分鐘。", "不要急，要幾十分鐘。"),
			("毋通急，賣了 1000 萬份。", "不要急，賣了 100 萬份。"),
			("毋通急，賣了 1000 萬份。", "不要急，賣了 1000 份。"),
			("毋通急，有 10 多萬人。", "不要急，有 10 多人。"),
			("有 10 余万人参加。", "有 10 餘人參加。"),
			("毋通急，\n先存檔。", "不要急，先存檔。"),
			("毋通急。\n\n先存檔。", "不要急。\n先存檔。"),
			("The meeting starts at 3:30.", "會議 4:30 開始。"),
			("It sold 3 million copies.", "賣出 500 萬份。"),
			("Restart the player now.", "現在重新啟動 3 個播放器。")
		]
	)
	private func `rewritten figures are rejected`(draft: String, revision: String) {
		#expect(!check(draft, of: "Take it easy.").accepts(revision))
	}

	/// 程式碼與網址要原樣留著。
	@Test
	private func `code and links must survive`() {
		let subject: RevisionCheck = check(
			"先執行 `npm install`，毋通開 https://example.com/a 。",
			of: "Run `npm install` first; do not open https://example.com/a yet."
		)
		#expect(subject.accepts("先執行 `npm install`，先不要開 https://example.com/a 。"))
		#expect(!subject.accepts("先執行 `npm update`，先不要開 https://example.com/a 。"))
		#expect(!subject.accepts("先執行 `npm install`，先不要開 https://example.com/b 。"))
	}

	/// 補回不見的用語就採用；修好別的毛病、卻弄丟原本留著的用語，不採用。
	@Test
	private func `glossary terms must survive`() {
		let term: GlossaryTerm = .init(source: "playhead", target: "播放頭")
		let missing: RevisionCheck = check("拖曳播放指針。", of: "Drag the playhead.", terms: [term])
		#expect(missing.needsRevision)
		#expect(missing.accepts("拖曳播放頭。"))
		let kept: RevisionCheck = check("毋通拖曳播放頭。", of: "Do not drag the playhead.", terms: [term])
		#expect(kept.accepts("不要拖曳播放頭。"))
		#expect(!kept.accepts("不要拖曳播放指針。"))
	}

	/// 以繁體中文為目標檢查一段譯文。
	private func check(_ draft: String, of source: String, terms: [GlossaryTerm] = []) -> RevisionCheck {
		.init(
			.init(source: source, translation: .init(text: draft, appliedTerms: terms, missingTerms: [])),
			to: .init(identifier: "zh-Hant")
		)
	}
}
