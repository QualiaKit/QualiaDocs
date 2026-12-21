// snippet.hide
import QualiaKit

func draftTone() async throws -> Float? {
// snippet.show
    let analyzer = AppleSentimentAnalyzer()
    let input = try QualiaInput(
        id: QualiaInputID(rawValue: "draft-1"),
        text: "I’m glad you made it!",
        language: QualiaLanguage(rawValue: "en")
    )

    let observation = try await analyzer.analyze(input)
    let valence = observation.dimensions.valence?.value
// snippet.hide
    return valence
}
// snippet.show
