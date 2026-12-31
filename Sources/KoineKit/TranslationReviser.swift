//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

/// 能修一段繁體中文譯文的模型。
///
/// 套件內的實作是 `AppleIntelligenceReviser`；測試時可以換成自己的實作。
public protocol TranslationReviser: Sendable {

	/// 現在能不能用；不能用時 `TranslationRepairer` 直接保留原本的譯文。
	var isAvailable: Bool { get }

	/// 修一段譯文，只回傳修好的譯文；要不要採用由 `TranslationRepairer` 檢查後決定。
	///
	/// - Throws: 模型拒絕或失敗時拋錯，那一段會保留原本的譯文。
	func revise(_ request: RevisionRequest) async throws -> String
}
