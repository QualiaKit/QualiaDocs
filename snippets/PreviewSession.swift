// snippet.hide
import QualiaKit

@MainActor
func previewSession(renderer: any HapticRendering) async throws -> QualiaSession {
// snippet.show
    let analyzer = AppleSentimentAnalyzer()
    let settings = try QualiaSessionConfiguration(
        language: .init(
            policy: .preferExplicitThenDetect(allowed: analyzer.capabilities.languages),
            minimumConfidence: 0.7
        ),
        context: .init(maximumFragments: 0, maximumCharacters: 4000),
        sceneState: .sentimentPreview,
        reaction: .sentimentPreview(.default)
    )

    let session = try await QualiaSession.configured(
        analyzer: analyzer, renderer: renderer, configuration: settings
    )
// snippet.hide
    return session
}
// snippet.show
