import QualiaKit

func readPassage(_ input: QualiaInput, in session: QualiaSession) async throws -> QualiaResponse? {
    let snapshot: QualiaSessionSnapshot = await session.snapshot
    switch snapshot.lifecycle {
    case .suspended, .cleanupRequired: try await session.resume()
    case .transitioning: throw QualiaSessionError.lifecycleTransitionInProgress
    case .active: break
    }
    do {
        return try await session.process(input)
    } catch QualiaSessionError.duplicateInput {
        return nil
    }
}
