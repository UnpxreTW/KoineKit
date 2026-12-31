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

// MARK: - TranslationRepairerTests

private final class TranslationRepairerTests {

	/// 只把壞掉的段落送給模型，內容只有那一段；其他段落原樣傳回。
	@Test
	private func `only broken paragraphs are sent`() async {
		let reviser: StubReviser = .init(["檔案毋是放佇這裡。": "檔案不在這裡。"])
		let result: [String] = await repair(
			[
				("Restart the player.", "重新啟動播放器。"),
				("The file is not here.", "檔案毋是放佇這裡。"),
				("Wait 7 days.", "等一週。")
			],
			with: reviser
		)
		#expect(result == ["重新啟動播放器。", "檔案不在這裡。", "等一週。"])
		#expect(reviser.requests == [.init(source: "The file is not here.", draft: "檔案毋是放佇這裡。", terms: [])])
	}

	/// 修完沒有變好就用原本的譯文。
	@Test
	private func `rejected revisions leave drafts alone`() async {
		let reviser: StubReviser = .init(["毋通關掉，共 12 個。": "不要關掉，共 13 個。"])
		#expect(await repair([("Do not quit; 12 left.", "毋通關掉，共 12 個。")], with: reviser) == ["毋通關掉，共 12 個。"])
		#expect(reviser.requests.count == 1)
	}

	/// 補回不見的用語就採用，並更新 `missingTerms`；相關用語會一起送給模型。
	@Test
	private func `missing terms are repaired`() async {
		let term: GlossaryTerm = .init(source: "playhead", target: "播放頭")
		let draft: TranslationDraft = .init(
			source: "Drag the playhead.",
			translation: .init(text: "拖曳播放指針。", appliedTerms: [term], missingTerms: [term])
		)
		let reviser: StubReviser = .init(["拖曳播放指針。": "拖曳播放頭。"])
		let result: [GlossaryTranslation] = await TranslationRepairer(reviser: reviser).repair([draft], to: traditional)
		#expect(result == [.init(text: "拖曳播放頭。", appliedTerms: [term], missingTerms: [])])
		#expect(reviser.requests.map(\.terms) == [[term]])
	}

	/// 模型不能用時不送，全部用原本的譯文。
	@Test
	private func `unavailable models leave drafts alone`() async {
		let reviser: StubReviser = .init(["毋通關掉。": "不要關掉。"], isAvailable: false)
		#expect(await repair([("Do not quit.", "毋通關掉。")], with: reviser) == ["毋通關掉。"])
		#expect(reviser.requests.isEmpty)
	}

	/// 目標不是繁體中文時不修，用語不見也一樣。
	@Test
	private func `other targets are never sent`() async {
		let term: GlossaryTerm = .init(source: "播放頭", target: "playhead")
		let draft: TranslationDraft = .init(
			source: "拖曳播放頭。",
			translation: .init(text: "Drag the pointer.", appliedTerms: [term], missingTerms: [term])
		)
		let reviser: StubReviser = .init(["Drag the pointer.": "Drag the playhead."])
		let result: [GlossaryTranslation] = await TranslationRepairer(reviser: reviser)
			.repair([draft], to: .init(identifier: "en"))
		#expect(result == [draft.translation])
		#expect(reviser.requests.isEmpty)
	}

	/// 模型對一段拋錯，下一段照修。
	@Test
	private func `one failure does not stop the rest`() async {
		let result: [String] = await repair(
			[("Do not move.", "毋通振動。"), ("Do not quit.", "毋通關掉。")],
			with: StubReviser(["毋通關掉。": "不要關掉。"])
		)
		#expect(result == ["毋通振動。", "不要關掉。"])
	}

	/// 超過段數上限的不送。
	@Test
	private func `repairs are capped`() async {
		let reviser: StubReviser = .init(["毋通關掉。": "不要關掉。"])
		let drafts: [(String, String)] = .init(repeating: ("Do not quit.", "毋通關掉。"), count: 3)
		#expect(await repair(drafts, with: reviser, maximumRepairs: 2) == ["不要關掉。", "不要關掉。", "毋通關掉。"])
		#expect(reviser.requests.count == 2)
	}

	/// 有一段逾時就用原本的譯文，剩下的不再送；模型不理會取消也不會卡住。
	@Test(.timeLimit(.minutes(1)))
	private func `a timeout stops further repairs`() async {
		let gate: HangGate = .init()
		defer { gate.release() }
		let reviser: StubReviser = .init(["毋通關掉。": "不要關掉。"], gate: gate)
		let drafts: [(String, String)] = .init(repeating: ("Do not quit.", "毋通關掉。"), count: 2)
		#expect(await repair(drafts, with: reviser, timeout: .milliseconds(50)) == ["毋通關掉。", "毋通關掉。"])
		#expect(reviser.requests.count == 1)
	}

	/// 呼叫端取消時不等模型，也不再送下一段。
	@Test(.timeLimit(.minutes(1)))
	private func `cancellation returns drafts`() async throws {
		let gate: HangGate = .init()
		defer { gate.release() }
		let reviser: StubReviser = .init(["毋通關掉。": "不要關掉。"], gate: gate)
		let draft: TranslationDraft = .init(
			source: "Do not quit.",
			translation: .init(text: "毋通關掉。", appliedTerms: [], missingTerms: [])
		)
		let target: Locale.Language = traditional
		let task: Task<[GlossaryTranslation], Never> = Task {
			await TranslationRepairer(reviser: reviser, timeout: .seconds(600)).repair([draft, draft], to: target)
		}
		while reviser.requests.isEmpty { await Task.yield() }
		task.cancel()
		#expect(await task.value == [draft.translation, draft.translation])
		// 多送的請求會晚一點才記下，等一下再數。
		try await Task.sleep(for: .milliseconds(100))
		#expect(reviser.requests.count == 1)
	}

	/// 逾時後會取消模型的工作，不讓它在背景跑完。
	@Test(.timeLimit(.minutes(1)))
	private func `timeouts cancel the model`() async throws {
		let reviser: StubReviser = .init(waitsForCancellation: true)
		#expect(await repair([("Do not quit.", "毋通關掉。")], with: reviser, timeout: .milliseconds(50)) == ["毋通關掉。"])
		while !reviser.isCancelled { try await Task.sleep(for: .milliseconds(5)) }
	}

	/// 頭尾的空白照原本的譯文。
	@Test
	private func `surrounding spaces are kept`() async {
		let reviser: StubReviser = .init([" 毋通關掉。\n": "不要關掉。\n\n"])
		#expect(await repair([("Do not quit.", " 毋通關掉。\n")], with: reviser) == [" 不要關掉。\n"])
	}

	/// 目標語言。
	private var traditional: Locale.Language { .init(identifier: "zh-Hant") }

	/// 以繁體中文為目標修一批沒有用語的譯文，只看文字。
	private func repair(
		_ drafts: [(String, String)],
		with reviser: StubReviser,
		maximumRepairs: Int = 5,
		timeout: Duration = .seconds(60)
	) async -> [String] {
		let repairer: TranslationRepairer = .init(reviser: reviser, maximumRepairs: maximumRepairs, timeout: timeout)
		let drafts: [TranslationDraft] = drafts.map { source, text in
			.init(source: source, translation: .init(text: text, appliedTerms: [], missingTerms: []))
		}
		return await repairer.repair(drafts, to: traditional).map(\.text)
	}
}

// MARK: - 測試輔助

/// 假的模型：照原本的譯文查表回傳修好的譯文，並記下收到的請求。
private final class StubReviser: TranslationReviser, @unchecked Sendable {

	/// 查不到原本的譯文時拋的錯。
	internal struct Refusal: Error {}

	/// 能不能用。
	internal let isAvailable: Bool

	/// 收到的請求，依序。
	internal var requests: [RevisionRequest] { lock.withLock { received } }

	/// 等待途中有沒有收到取消。
	internal var isCancelled: Bool { lock.withLock { cancelled } }

	/// 原本的譯文對修好的譯文。
	private let revisions: [String: String]

	/// 有給的話，每次都先等它放行。
	private let gate: HangGate?

	/// 一直等到被取消；和 `gate` 不同，會理會取消。
	private let waitsForCancellation: Bool

	/// 保護下面兩個值。
	private let lock: NSLock = .init()

	/// 收到的請求。
	private var received: [RevisionRequest] = []

	/// 收到取消。
	private var cancelled: Bool = false

	/// 逐項設定。
	internal init(
		_ revisions: [String: String] = [:],
		isAvailable: Bool = true,
		gate: HangGate? = nil,
		waitsForCancellation: Bool = false
	) {
		self.revisions = revisions
		self.isAvailable = isAvailable
		self.gate = gate
		self.waitsForCancellation = waitsForCancellation
	}

	/// 記下請求，再回傳查到的譯文。
	internal func revise(_ request: RevisionRequest) async throws -> String {
		lock.withLock { received.append(request) }
		await gate?.wait()
		if waitsForCancellation {
			do {
				try await Task.sleep(for: .seconds(600))
			} catch {
				lock.withLock { cancelled = true }
				throw error
			}
		}
		guard let revision: String = revisions[request.draft] else { throw Refusal() }
		return revision
	}
}
