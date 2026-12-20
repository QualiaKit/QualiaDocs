import QualiaKit

@MainActor
func reactToLatest(
    using executor: QualiaReactionExecutor,
    load: () async throws -> QualiaSceneTransition
) async throws -> QualiaReactionPlan? {
    let ticket: QualiaReactionExecutor.Request = executor.beginRequest()
    let change = try await load()
    return try executor.execute(
        for: change, policy: SentimentPulsePolicy(),
        analyzerCapabilities: AppleSentimentAnalyzer().capabilities,
        at: change.current.updatedAt, request: ticket
    )
}
