import QualiaKit
import QualiaTesting

func missingFixtureID() async throws -> QualiaInputID? {
    let source = try FixtureAnalyzer(
        capabilities: AppleSentimentAnalyzer().capabilities, observations: []
    )
    let input = try QualiaInput(
        id: QualiaInputID(rawValue: "next-line"), text: "Hello",
        language: QualiaLanguage(rawValue: "en")
    )
    do {
        _ = try await source.analyze(input)
        return nil
    } catch QualiaTestingError.missingFixture(let id) {
        return id
    }
}
