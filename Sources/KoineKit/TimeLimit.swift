//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

/// 替不一定能取消的工作加上等待上限。
internal enum TimeLimit {

	/// 執行 `operation`，超過上限就不再等。
	///
	/// 用非結構化的 `Task` 賽跑：task group 會等所有子任務結束，遇到不理會取消的工作就等於沒有上限。
	/// 放棄後仍會要求取消，但不等它真的停下來。
	///
	/// - Parameters:
	///   - limit: 最多等多久。
	///   - operation: 要執行的工作。
	/// - Throws: 逾時拋 `TranslationTimeoutError`，呼叫端取消拋 `CancellationError`，其餘是 `operation` 的錯誤。
	internal static func run(
		_ limit: Duration,
		operation: @escaping @Sendable () async throws -> String
	) async throws -> String {
		let outcomes: AsyncStream<Result<String, any Error>>
		let continuation: AsyncStream<Result<String, any Error>>.Continuation
		(outcomes, continuation) = AsyncStream<Result<String, any Error>>.makeStream()
		let work: Task<Void, Never> = Task {
			do {
				continuation.yield(.success(try await operation()))
			} catch {
				continuation.yield(.failure(error))
			}
		}
		let timer: Task<Void, Never> = Task {
			// 提早被取消就不算逾時，所以不看是什麼錯。
			guard (try? await Task.sleep(for: limit)) != nil else { return }
			continuation.yield(.failure(TranslationTimeoutError(limit: limit)))
		}
		defer {
			work.cancel()
			timer.cancel()
		}
		var iterator: AsyncStream<Result<String, any Error>>.Iterator = outcomes.makeAsyncIterator()
		// 呼叫端取消時串流直接結束，回 `nil`。
		guard let outcome: Result<String, any Error> = await iterator.next() else { throw CancellationError() }
		return try outcome.get()
	}
}
