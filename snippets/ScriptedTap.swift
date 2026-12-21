// snippet.hide
import QualiaKit
import QualiaTesting

@MainActor
func recordedTaps(valence: Float = 0.9) async throws -> Int {
    let en = try QualiaLanguage(rawValue: "en")
    let id = try QualiaInputID(rawValue: "arrival")
    let input = try QualiaInput(id: id, text: "You made it!", language: en)
    let observation = try QualiaObservation(
        inputID: id, dimensions: .init(valence: QualiaScore(value: valence)),
        language: en, analyzer: QualiaAnalyzerIdentity(identifier: "test.reader", version: "1")
    )
    let settings = try QualiaSessionConfiguration(
        language: .init(policy: .requireExplicit, minimumConfidence: 0),
        context: .init(maximumFragments: 0, maximumCharacters: 100),
        sceneState: .sentimentPreview, reaction: .sentimentPreview(.default)
    )
// snippet.show
    let analyzer = try FixtureAnalyzer(
        capabilities: AppleSentimentAnalyzer().capabilities,
        observations: [observation]
    )
    let harness = try await QualiaSessionHarness(analyzer: analyzer, configuration: settings)
    let result = try await harness.process(input, advancingBy: .seconds(1))

    if let failure = result.execution.failure { throw failure }
    let taps = harness.renderer.history.filter { $0.result == .success }
// snippet.hide
    return taps.count
}
// snippet.show
