//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

/// 譯文裡看得出來的毛病；只看字面，不判斷通不通順、意思對不對。
///
/// - Note: 以後可能增加種類，用 `switch` 時請留 `default`。
public enum TranslationDefect: Equatable, Sendable {

	/// 繁體中文譯文混進簡體字；列出是哪些字，不重複。
	case simplifiedChinese([String])

	/// 繁體中文譯文混進台語漢字；列出是哪些詞，不重複。
	case taiwanese([String])

	/// 繁體中文譯文留著沒翻的英文；列出各段英文。
	case untranslated([String])

	/// 原文有、繁體中文譯文裡找不到的數字，不重複。
	case missingNumbers([String])

	/// 有換到、譯文裡找不到的用語；見 `GlossarySubstitution.missingTerms(in:)`。
	case missingTerms([GlossaryTerm])
}
