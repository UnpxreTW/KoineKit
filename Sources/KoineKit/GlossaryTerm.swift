//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

/// 用語表的一個詞：原文怎麼寫、要換成什麼。
public struct GlossaryTerm: Equatable, Sendable {

	/// 要找的詞；大小寫、全形半形都要相同才算。
	public let source: String

	/// 換成的詞；與 `source` 相同代表這個詞要原樣保留。空白的詞或譯詞，`Glossary` 會略過。
	public let target: String

	/// 逐欄建立。
	public init(source: String, target: String) {
		self.source = source
		self.target = target
	}
}
