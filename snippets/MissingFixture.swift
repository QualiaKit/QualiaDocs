// snippet.hide
import QualiaKit
import QualiaTesting

func missingFixtureID() async throws -> QualiaInputID? {
    let input = try QualiaInput(
        id: QualiaInputID(rawValue: "next-line"), text: "Hello",
        language: QualiaLanguage(rawValue: "en")
    )
// snippet.show
    let analyzer = try FixtureAnalyzer(
        capabilities: AppleSentimentAnalyzer().capabilities,
        observations: []
    )
    do {
        _ = try await analyzer.analyze(input)
        return nil
    } catch QualiaTestingError.missingFixture(let id) {
        return id
    }
// snippet.hide
}
// snippet.show
