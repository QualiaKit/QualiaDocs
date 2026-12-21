// snippet.hide
import QualiaKit

@MainActor
func silentReader() async throws -> QualiaSession {
    let window = try QualiaContextWindow(configuration: .init(maximumFragments: 0, maximumCharacters: 4000))
// snippet.show
    let dependencies = try QualiaSessionDependencies(
        analyzer: AppleSentimentAnalyzer(),
        languageResolver: QualiaLanguageResolver(policy: .requireExplicit, minimumConfidence: 0),
        contextWindow: window,
        stateReducer: QualiaSceneReducer(configuration: .sentimentPreview),
        reactionPolicy: NoReactionPolicy(),
        clock: QualiaContinuousClock()
    )
    let output = QualiaSessionRenderer(
        renderer: NoOpHapticRenderer(), arbitration: .independentOwners
    )
    let session = try await QualiaSession(dependencies: dependencies, renderer: output)
// snippet.hide
    return session
}
// snippet.show
