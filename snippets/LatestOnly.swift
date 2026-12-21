// snippet.hide
import QualiaKit

@MainActor
func reactToLatest(
    using executor: QualiaReactionExecutor,
    load: () async throws -> QualiaSceneTransition
) async throws -> QualiaReactionPlan? {
// snippet.show
    let ticket = executor.beginRequest()
    let change = try await load()
    let plan = try executor.execute(
        for: change, policy: SentimentPulsePolicy(),
        analyzerCapabilities: AppleSentimentAnalyzer().capabilities,
        at: change.current.updatedAt, request: ticket
    )
// snippet.hide
    return plan
}
// snippet.show
