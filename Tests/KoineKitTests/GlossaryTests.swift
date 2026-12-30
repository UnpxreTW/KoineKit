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

// MARK: - GlossaryTests

private final class GlossaryTests {

	/// 疊表時後面的蓋過前面的，沒重複的都留著。
	@Test
	private func `later glossaries override earlier ones`() {
		let shared: Glossary = ["interrupt": "斷法", "cooldown": "冷卻時間"]
		let own: Glossary = ["interrupt": "打斷"]
		let stacked: Glossary = .init(stacking: [shared, own])
		#expect(stacked.substitute(in: "interrupt cooldown").text == "打斷 冷卻時間")
		#expect(stacked.terms.count == 2)
	}

	/// 同一個位置取最長的詞，不受表內順序影響。
	@Test
	private func `the longest term wins`() {
		let glossary: Glossary = ["raid": "團隊", "raid frames": "團隊框架"]
		#expect(glossary.substitute(in: "raid frames of a raid").text == "團隊框架 of a 團隊")
	}

	/// 換上去的文字不再被別的詞換一次。
	@Test
	private func `replaced text is not replaced again`() {
		let glossary: Glossary = ["cat": "dog", "dog": "bird"]
		#expect(glossary.substitute(in: "cat dog").text == "dog bird")
	}

	/// 英文要整個詞相符，大小寫要相同；緊鄰中文、標點時算詞界。
	@Test
	private func `spaced words match on word boundaries`() {
		let glossary: Glossary = ["bar": "計時條"]
		#expect(glossary.substitute(in: "toolbar bars bar_1 Bar").text == "toolbar bars bar_1 Bar")
		#expect(glossary.substitute(in: "(bar), bar's 看bar嗎 ①bar²").text == "(計時條), 計時條's 看計時條嗎 ①計時條²")
	}

	/// 日文與泰文沒有詞界；韓文名詞後面可以直接接助詞，前面仍要是詞界。
	@Test
	private func `other scripts follow their own word boundaries`() {
		let glossary: Glossary = ["バー": "計時條", "แถบ": "計時條", "쿨다운": "冷卻時間"]
		#expect(glossary.substitute(in: "このバーを").text == "この計時條を")
		#expect(glossary.substitute(in: "ดูแถบนี้").text == "ดู計時條นี้")
		#expect(glossary.substitute(in: "쿨다운을 재쿨다운").text == "冷卻時間을 재쿨다운")
		#expect(glossary.substitute(in: "쿨다운을".decomposedStringWithCanonicalMapping).text == "冷卻時間을")
	}

	/// 詞首尾是符號時，那一側不看詞界。
	@Test
	private func `terms may contain punctuation`() {
		let glossary: Glossary = ["Power Word: Shield": "真言術：盾", "Mythic+": "傳奇鑰石"]
		#expect(glossary.substitute(in: "Power Word: Shield in Mythic+runs").text == "真言術：盾 in 傳奇鑰石runs")
	}

	/// 譯詞與原文相同代表原樣保留，並擋住較短的詞。
	@Test
	private func `a term mapped to itself is kept`() {
		let glossary: Glossary = ["Claude": "Claude", "Claude Monet": "Claude Monet", "Monet": "莫內"]
		#expect(glossary.substitute(in: "Claude Monet, Monet").text == "Claude Monet, 莫內")
	}

	/// 中文換英文時和前後的字之間補空格；已有空格或標點就不補。
	@Test
	private func `spaces separate spaced words from surrounding text`() {
		let glossary: Glossary = ["影格": "frame"]
		#expect(glossary.substitute(in: "每秒取影格，再縮小影格寬度").text == "每秒取 frame，再縮小 frame 寬度")
		#expect(glossary.substitute(in: "取 影格 數").text == "取 frame 數")
		let names: Glossary = ["bar": "timer bar"]
		#expect(names.substitute(in: "看bar嗎").text == "看timer bar嗎")
	}

	/// 程式碼與網址不換；沒有成對的反引號當成一般文字。
	@Test
	private func `code and addresses are kept`() {
		let glossary: Glossary = ["bar": "計時條"]
		#expect(glossary.substitute(in: "`bar` bar ``a ` bar`` bar").text == "`bar` 計時條 ``a ` bar`` 計時條")
		#expect(glossary.substitute(in: "https://example.com/bar bar").text == "https://example.com/bar 計時條")
		#expect(glossary.substitute(in: "http://example.com/bar，bar").text == "http://example.com/bar，計時條")
		#expect(glossary.substitute(in: "(https://example.com/a)bar").text == "(https://example.com/a)計時條")
		#expect(glossary.substitute(in: "https://example.com/a_(b)/bar bar").text == "https://example.com/a_(b)/bar 計時條")
		#expect(glossary.substitute(in: "` bar").text == "` 計時條")
		#expect(glossary.substitute(in: "``` bar `bar`").text == "``` 計時條 `bar`")
	}

	/// 記下用到的詞，不重複，依出現順序。
	@Test
	private func `applied terms are recorded once in order`() {
		let glossary: Glossary = ["a": "甲", "b": "乙", "c": "丙"]
		#expect(glossary.substitute(in: "b a b").appliedTerms.map(\.source) == ["b", "a"])
	}

	/// 空白的詞略過，空表與空字串原樣返回。
	@Test
	private func `blank terms and empty input are harmless`() {
		let glossary: Glossary = ["": "錯", " ": "錯", "a": " "]
		#expect(glossary.terms.isEmpty)
		#expect(glossary.substitute(in: "a b").text == "a b")
		#expect(glossary.substitute(in: "").text.isEmpty)
	}

	/// 檢查只列真的不見的詞；大小寫、全形半形不同不算不見，中文裡多出的空白也不算。
	@Test
	private func `missing terms ignore case spacing and width`() {
		let glossary: Glossary = ["shield": "真言術：盾", "model": "GPU Model", "bar": "計時條"]
		let result: GlossarySubstitution = glossary.substitute(in: "shield model bar")
		#expect(result.missingTerms(in: "真言術: 盾與gpu  model的長條").map(\.source) == ["bar"])
		#expect(result.missingTerms(in: "真言術：盾、GPU Models、計時條").isEmpty)
	}

	/// 英文譯詞左邊要是詞界，藏在別的字裡或跨字拼出來的不算。
	@Test
	private func `missing terms respect the leading word boundary`() {
		let result: GlossarySubstitution = .init(text: "", appliedTerms: [.init(source: "影格", target: "frame")])
		#expect(result.missingTerms(in: "Take six frames").isEmpty)
		#expect(result.missingTerms(in: "取frame數").isEmpty)
		#expect(result.missingTerms(in: "①ｆｒａｍｅ").isEmpty)
		#expect(result.missingTerms(in: "subframe").count == 1)
		#expect(result.missingTerms(in: "surf rame").count == 1)
		#expect(result.missingTerms(in: "").count == 1)
		let mixed: GlossarySubstitution = .init(text: "", appliedTerms: [.init(source: "GPU core", target: "GPU 核心")])
		#expect(mixed.missingTerms(in: "調整 NVIDIA GPU核心").isEmpty)
		#expect(mixed.missingTerms(in: "調整 XGPU 核心").count == 1)
	}
}
