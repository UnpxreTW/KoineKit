//
//  KoineKitTests
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Apache License 2.0. See LICENSES/Apache-2.0.txt for details.
//
//  SPDX-License-Identifier: Apache-2.0

import KoineKit
import Testing

// MARK: - SourceAnnotationTests

private final class SourceAnnotationTests {

	/// 同一份文件只在第一次出現時附，同段與後面的段落都不重複。
	@Test
	private func `only the first use in a document is annotated`() {
		let result: [String] = annotate(["重置冷卻時間，冷卻時間歸零", "冷卻時間縮短"], with: [cooldown])
		#expect(result == ["重置冷卻時間（cooldown），冷卻時間歸零", "冷卻時間縮短"])
	}

	/// 每次呼叫各算一份文件。
	@Test
	private func `each call starts a new document`() {
		#expect(annotate(["冷卻時間"], with: [cooldown]) == ["冷卻時間（cooldown）"])
		#expect(annotate(["冷卻時間"], with: [cooldown]) == ["冷卻時間（cooldown）"])
	}

	/// 預設不附；譯詞與原文相同也不附。
	@Test
	private func `annotation is opt in`() {
		let plain: GlossaryTerm = .init(source: "cooldown", target: "冷卻時間")
		let kept: GlossaryTerm = .init(source: "Claude", target: "Claude", showsSource: true)
		#expect(annotate(["冷卻時間與 Claude"], with: [plain, kept]) == ["冷卻時間與 Claude"])
	}

	/// 引擎把詞改掉的段落沒有附，順延到下一次出現。
	@Test
	private func `a rewritten term is annotated at its next use`() {
		#expect(annotate(["修正了冷卻", "冷卻時間縮短"], with: [cooldown]) == ["修正了冷卻", "冷卻時間（cooldown）縮短"])
	}

	/// 只看這一段有換到的詞：碰巧寫出同樣的字不算。
	@Test
	private func `only applied terms are annotated`() {
		let paragraphs: [GlossaryTranslation] = [
			.init(text: "冷卻時間", appliedTerms: [], missingTerms: []),
			.init(text: "冷卻時間", appliedTerms: [cooldown], missingTerms: [])
		]
		#expect(paragraphs.annotatingFirstUses().map(\.text) == ["冷卻時間", "冷卻時間（cooldown）"])
	}

	/// 較長的詞裡包含的短詞不算出現，即使長的那個不附原文。
	@Test
	private func `a term inside a longer term is not a use`() {
		let absorb: GlossaryTerm = .init(source: "Absorb", target: "吸收", showsSource: true)
		let healAbsorb: GlossaryTerm = .init(source: "Heal Absorb", target: "治療吸收")
		#expect(annotate(["治療吸收與吸收"], with: [absorb, healAbsorb]) == ["治療吸收與吸收（Absorb）"])
		let cooling: GlossaryTerm = .init(source: "cooling", target: "冷卻", showsSource: true)
		let plain: GlossaryTerm = .init(source: "cooldown", target: "冷卻時間")
		#expect(annotate(["冷卻時間與冷卻"], with: [cooling, plain]) == ["冷卻時間與冷卻（cooling）"])
	}

	/// 兩個原文只差大小寫、譯詞相同時只附一次，用有開啟的那個。
	@Test
	private func `sources differing only in case are annotated once`() {
		let upper: GlossaryTerm = .init(source: "Hardcore", target: "極限模式")
		let lower: GlossaryTerm = .init(source: "hardcore", target: "極限模式", showsSource: true)
		#expect(annotate(["極限模式：極限模式"], with: [upper, lower]) == ["極限模式（hardcore）：極限模式"])
	}

	/// 不同的原文共用一個譯詞時分不出是哪一個，不附。
	@Test
	private func `ambiguous sources are not annotated`() {
		let shield: GlossaryTerm = .init(source: "shield", target: "護盾")
		let barrier: GlossaryTerm = .init(source: "barrier", target: "護盾", showsSource: true)
		#expect(annotate(["護盾與護盾"], with: [shield, barrier]) == ["護盾與護盾"])
		#expect(annotate(["護盾"], with: [barrier]) == ["護盾（barrier）"])
	}

	/// 英文譯詞用半形括號、空一格，放在整個字後面。
	@Test
	private func `spaced words are annotated after the whole word`() {
		let frame: GlossaryTerm = .init(source: "影格", target: "frame", showsSource: true)
		#expect(annotate(["Take six Frames, then a frame."], with: [frame]) == ["Take six Frames (影格), then a frame."])
		let box: GlossaryTerm = .init(source: "方塊", target: "box", showsSource: true)
		#expect(annotate(["two boxes"], with: [box]) == ["two boxes (方塊)"])
		let processor: GlossaryTerm = .init(source: "圖形處理器", target: "GPU", showsSource: true)
		#expect(annotate(["two GPUs"], with: [processor]) == ["two GPUs (圖形處理器)"])
	}

	/// 只是開頭相同的字、大小寫不同的縮寫不算出現，真正的第一次仍會附。
	@Test
	private func `look alikes are not uses`() {
		let frame: GlossaryTerm = .init(source: "影格", target: "frame", showsSource: true)
		let result: [String] = annotate(["The framework has a frame_id and a frame."], with: [frame])
		#expect(result == ["The framework has a frame_id and a frame (影格)."])
		let technology: GlossaryTerm = .init(source: "資訊科技", target: "IT", showsSource: true)
		#expect(annotate(["It depends on IT."], with: [technology]) == ["It depends on IT (資訊科技)."])
		let transfer: GlossaryTerm = .init(source: "傳輸協定", target: "HTTP", showsSource: true)
		#expect(annotate(["HTTPS replaces HTTP."], with: [transfer]) == ["HTTPS replaces HTTP (傳輸協定)."])
	}

	/// 韓文助詞接在名詞後面，括號放在助詞前。
	@Test
	private func `korean particles follow the annotation`() {
		let term: GlossaryTerm = .init(source: "cooldown", target: "쿨다운", showsSource: true)
		#expect(annotate(["쿨다운을 줄입니다"], with: [term]) == ["쿨다운 (cooldown)을 줄입니다"])
	}

	/// 程式碼與網址裡的不算出現。
	@Test
	private func `code and addresses are skipped`() {
		let frame: GlossaryTerm = .init(source: "影格", target: "frame", showsSource: true)
		let text: String = "Run  `frame` or https://example.com/frame per frame"
		#expect(annotate([text], with: [frame]) == [text + " (影格)"])
	}

	/// 詞後面已經附著同樣的原文就不再加，之後的段落也不補；括號裡是別的內容則照附。
	@Test
	private func `an existing annotation is kept`() {
		let result: [String] = annotate(["冷卻時間 (Cooldown) 縮短", "冷卻時間"], with: [cooldown])
		#expect(result == ["冷卻時間 (Cooldown) 縮短", "冷卻時間"])
		let frame: GlossaryTerm = .init(source: "影格", target: "frame", showsSource: true)
		#expect(annotate(["six frames (影格)"], with: [frame]) == ["six frames (影格)"])
		#expect(annotate(["冷卻時間（CD）"], with: [cooldown]) == ["冷卻時間（cooldown）（CD）"])
	}

	/// 只改文字，其他欄位照舊。
	@Test
	private func `other fields are preserved`() {
		let missing: GlossaryTerm = .init(source: "bar", target: "計時條")
		let translation: GlossaryTranslation = .init(text: "冷卻時間", appliedTerms: [cooldown, missing], missingTerms: [missing])
		let result: [GlossaryTranslation] = [translation].annotatingFirstUses()
		#expect(result.first?.appliedTerms == [cooldown, missing])
		#expect(result.first?.missingTerms == [missing])
	}

	/// 引擎拿掉詞裡的空白或改了全形半形，位置仍然對得上。
	@Test
	private func `positions survive folding`() {
		let core: GlossaryTerm = .init(source: "GPU core", target: "GPU 核心", showsSource: true)
		#expect(annotate(["調整  ＧＰＵ核心 頻率"], with: [core]) == ["調整  ＧＰＵ核心（GPU core） 頻率"])
	}

	/// 把各段文字當成一份文件，每段都帶同一組詞。
	private func annotate(_ texts: [String], with terms: [GlossaryTerm]) -> [String] {
		texts
			.map { GlossaryTranslation(text: $0, appliedTerms: terms, missingTerms: []) }
			.annotatingFirstUses()
			.map(\.text)
	}
}

// MARK: - 測試輔助

/// 開啟附原文的詞。
private let cooldown: GlossaryTerm = .init(source: "cooldown", target: "冷卻時間", showsSource: true)
