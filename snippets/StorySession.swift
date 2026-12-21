// snippet.hide
import QualiaKit

@MainActor
func storySession(
    analyzer: any QualiaAnalyzing, renderer: any HapticRendering
) async throws -> QualiaSession {
// snippet.show
    let context = try QualiaContextConfiguration(
        maximumFragments: analyzer.capabilities.acceptsContext ? 3 : 0,
        maximumCharacters: 4000
    )
    let session = try await QualiaSession.horrorNarrative(
        analyzer: analyzer, renderer: renderer,
        language: .init(policy: .requireExplicit, minimumConfidence: 0),
        context: context
    )
// snippet.hide
    return session
}
// snippet.show
