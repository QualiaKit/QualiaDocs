// snippet.hide
import QualiaKit

func readPassage(_ input: QualiaInput, in session: QualiaSession) async throws -> QualiaResponse {
// snippet.show
    let snapshot = await session.snapshot
    switch snapshot.lifecycle {
    case .suspended, .cleanupRequired:
        try await session.resume()
    case .transitioning:
        throw QualiaSessionError.lifecycleTransitionInProgress
    case .active:
        break
    }

    let response = try await session.process(input)
// snippet.hide
    return response
}
// snippet.show
