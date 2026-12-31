//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

/// 請模型修一段譯文時交給它的全部內容。
public struct RevisionRequest: Equatable, Sendable {

	/// 這一段的原文。
	public let source: String

	/// 這一段要修的譯文。
	public let draft: String

	/// 這一段實際換到的用語；沒有就是空的。
	public let terms: [GlossaryTerm]

	/// 逐欄建立。
	public init(source: String, draft: String, terms: [GlossaryTerm]) {
		self.source = source
		self.draft = draft
		self.terms = terms
	}
}
