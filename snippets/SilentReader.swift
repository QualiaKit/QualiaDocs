import QualiaKit

@MainActor
func silentReader(clock: any QualiaClock = QualiaContinuousClock()) async throws -> QualiaSession {
    let dependencies = try QualiaSessionDependencies(
        analyzer: AppleSentimentAnalyzer(),
        languageResolver: QualiaLanguageResolver(policy: .requireExplicit, minimumConfidence: 0),
        contextWindow: QualiaContextWindow(configuration: .init(
            maximumFragments: 0, maximumCharacters: 4000
        )),
        stateReducer: QualiaSceneReducer(configuration: .sentimentPreview),
        reactionPolicy: NoReactionPolicy(),
        clock: clock
    )
    let output = QualiaSessionRenderer(renderer: NoOpHapticRenderer(), arbitration: .independentOwners)
    return try await QualiaSession(dependencies: dependencies, renderer: output)
}
