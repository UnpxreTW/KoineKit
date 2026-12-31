//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

import Foundation

/// 用模型修看得出壞掉的譯文，其他段落保持原樣。
///
/// ```swift
/// let drafts: [TranslationDraft] = [.init(source: source, translation: translation)]
/// let repaired: [GlossaryTranslation] = await TranslationRepairer().repair(drafts, to: .init(identifier: "zh-Hant"))
/// ```
///
/// - 只修譯成繁體中文、而且 `TranslationInspector` 看得出毛病的段落；只有數字不見、
///   或譯文超過 300 字的不修。
/// - 修完再檢查一次，毛病沒有變少、多出新的毛病，用語、程式碼、網址、阿拉伯數字被改掉，行數不同，或長度差太多，
///   都用原本的譯文。
/// - 模型不能用、失敗或逾時也用原本的譯文，不會拋錯。
///
/// - Important: 在 Mac 上實測，修一段大約要一秒。先顯示原本的譯文，修好再換上，畫面才不必等。
public struct TranslationRepairer: Sendable {

	/// 修譯文的模型。
	private let reviser: any TranslationReviser

	/// 一次呼叫最多送幾段給模型。
	private let maximumRepairs: Int

	/// 每一段最多等多久。
	private let timeout: Duration

	/// 設定用哪個模型，以及最多花多少時間。
	///
	/// - Parameters:
	///   - reviser: 修譯文的模型。
	///   - maximumRepairs: 一次呼叫最多送幾段給模型，依順序取；修了沒採用的也算。
	///   - timeout: 每一段最多等多久；有一段逾時，這次呼叫剩下的就不再送，下一次呼叫會重新嘗試。
	///
	/// - Important: `maximumRepairs` 不能小於零，`timeout` 必須大於零，否則觸發 precondition。
	public init(
		reviser: any TranslationReviser = AppleIntelligenceReviser(),
		maximumRepairs: Int = 5,
		timeout: Duration = .seconds(8)
	) {
		precondition(maximumRepairs >= 0, "maximumRepairs 不能小於零")
		precondition(timeout > .zero, "timeout 需大於零")
		self.reviser = reviser
		self.maximumRepairs = maximumRepairs
		self.timeout = timeout
	}

	/// 修一批譯文；要替用語附上原文的話，先修再呼叫 `annotatingFirstUses()`。
	///
	/// 呼叫端取消時立刻返回，還沒修的用原本的譯文。
	///
	/// - Parameters:
	///   - drafts: 各段的原文與譯文，依閱讀順序。
	///   - target: 目標語言；不是繁體中文就原樣傳回。
	/// - Returns: 與 `drafts` 的順序、數量相同；修過的段落會更新 `missingTerms`。
	public func repair(_ drafts: [TranslationDraft], to target: Locale.Language) async -> [GlossaryTranslation] {
		var results: [GlossaryTranslation] = drafts.map(\.translation)
		guard Locale.Language(identifier: target.maximalIdentifier).script?.identifier == "Hant" else { return results }
		let checks: [RevisionCheck] = drafts.map { .init($0, to: target) }
		let broken: [Int] = checks.indices.filter { checks[$0].needsRevision }
		guard
			!broken.isEmpty,
			reviser.isAvailable
		else { return results }
		for index in broken.prefix(maximumRepairs) {
			if Task.isCancelled { break }
			do {
				if let repaired: GlossaryTranslation = try await repair(drafts[index], with: checks[index]) {
					results[index] = repaired
				}
			} catch is TranslationTimeoutError {
				break
			} catch {
				// 模型不肯修這一段，下一段照試；呼叫端取消的話，迴圈開頭會停下。
				continue
			}
		}
		return results
	}

	/// 修一段；修完的不能採用就回 `nil`。
	private func repair(_ draft: TranslationDraft, with check: RevisionCheck) async throws -> GlossaryTranslation? {
		let original: String = draft.translation.text
		let request: RevisionRequest = .init(
			source: draft.source,
			draft: original,
			terms: draft.translation.appliedTerms
		)
		let revised: String = try await TimeLimit.run(timeout) { try await reviser.revise(request) }
		// 模型常會吃掉或多給頭尾的空白，照原本的譯文補回去。
		let leading: String = .init(original.prefix(while: \.isWhitespace))
		let trailing: String = .init(original.reversed().prefix(while: \.isWhitespace).reversed())
		let text: String = leading + revised.trimmingCharacters(in: .whitespacesAndNewlines) + trailing
		guard check.accepts(text) else { return nil }
		let substitution: GlossarySubstitution = .init(
			text: draft.source,
			appliedTerms: draft.translation.appliedTerms
		)
		return .init(
			text: text,
			appliedTerms: draft.translation.appliedTerms,
			missingTerms: substitution.missingTerms(in: text)
		)
	}
}
