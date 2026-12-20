import QualiaKit

@MainActor
func previewSession() async throws -> QualiaSession {
    let analyzer = AppleSentimentAnalyzer()
    let device = CoreHapticRenderer()
    let renderer: any HapticRendering = device.capabilities.supportsHaptics ? device : NoOpHapticRenderer()
    let language = try QualiaLanguageConfiguration(
        policy: .preferExplicitThenDetect(allowed: analyzer.capabilities.languages),
        minimumConfidence: 0.7
    )
    let reaction: QualiaReactionConfiguration = renderer.capabilities.supportsHaptics
        ? .sentimentPreview(.default) : .noReaction
    let settings = try QualiaSessionConfiguration(
        language: language,
        context: .init(maximumFragments: 0, maximumCharacters: 4000),
        sceneState: .sentimentPreview,
        reaction: reaction
    )
    return try await QualiaSession.configured(
        analyzer: analyzer, renderer: renderer, configuration: settings
    )
}
