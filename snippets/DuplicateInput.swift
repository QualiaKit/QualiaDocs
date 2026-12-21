// snippet.hide
import QualiaKit

func acceptPassage(_ input: QualiaInput, in session: QualiaSession) async throws -> QualiaResponse? {
// snippet.show
    do {
        return try await session.process(input)
    } catch QualiaSessionError.duplicateInput {
        return nil
    }
// snippet.hide
}
// snippet.show
