//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

import Foundation
import FoundationModels

/// 用裝置上的 Apple Intelligence 模型修譯文；內容不會離開裝置。
public struct AppleIntelligenceReviser: TranslationReviser {

	/// 給模型的指示。
	private static let instructions: String = """
	You are a translation post-editor. You receive a source text and a machine-translated draft in Traditional Chinese. \
	Correct the draft so it is accurate and reads naturally to readers in Taiwan.

	Rules:
	- Fix mistranslations, unnatural wording, Taiwanese Hokkien, and wording used in China but not in Taiwan. \
	Use Taiwan Mandarin vocabulary.
	- If a glossary is given, use each glossary translation exactly as written.
	- Keep person names, company names, user names, product names, code, file paths, URLs, numbers, version numbers \
	and Markdown marks exactly as in the source, unless the glossary says otherwise.
	- Do not add, omit or explain anything. Do not invent translations for names you do not know.
	- If the draft is already good, return it unchanged.
	- Output only the corrected Traditional Chinese translation.
	"""

	/// 建立；不會載入模型。
	public init() {}

	/// 裝置支援、使用者已開啟 Apple Intelligence、模型也下載好了才是 `true`。
	public var isAvailable: Bool {
		let model: SystemLanguageModel = .default
		return model.isAvailable && model.supportsLocale(.init(identifier: "zh_TW"))
	}

	/// 每一段都用新的 session，前一段的內容不會帶進來。
	public func revise(_ request: RevisionRequest) async throws -> String {
		let model: SystemLanguageModel = .init(guardrails: .permissiveContentTransformations)
		let session: LanguageModelSession = .init(model: model, instructions: Self.instructions)
		// 正常的譯文用不到兩倍長度，設上限免得模型停不下來。
		let options: GenerationOptions = .init(
			sampling: .greedy,
			maximumResponseTokens: request.draft.count * 2 + 64
		)
		return try await session.respond(to: Self.prompt(for: request), options: options).content
	}

	/// 只放這一段的原文、譯文與用語。
	private static func prompt(for request: RevisionRequest) -> String {
		let terms: String = request.terms.map { "\($0.source) => \($0.target)" }.joined(separator: "\n")
		var parts: [String] = ["Source:\n\(request.source)"]
		if !terms.isEmpty { parts.append("Glossary:\n\(terms)") }
		parts.append("Draft (Traditional Chinese):\n\(request.draft)")
		parts.append("Corrected translation:")
		return parts.joined(separator: "\n\n")
	}
}
