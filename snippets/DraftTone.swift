import QualiaKit

func draftTone(_ text: String) async throws -> Float? {
    let analyzer: any QualiaAnalyzing = AppleSentimentAnalyzer()
    let language = try QualiaLanguage(rawValue: "en")
    guard analyzer.capabilities.languages.contains(language),
          analyzer.capabilities.dimensions.contains(.valence) else { return nil }

    let input = try QualiaInput(
        id: QualiaInputID(rawValue: "draft-1"),
        text: text,
        language: language
    )
    let result: QualiaObservation = try await analyzer.analyze(input)
    let dimensions: QualiaDimensions = result.dimensions
    let score: QualiaScore? = dimensions.valence
    return score?.value
}
