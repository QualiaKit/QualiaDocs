// snippet.hide
import QualiaKit
// snippet.show
struct ReviewAnalyzer: QualiaAnalyzing {
    let capabilities: QualiaAnalyzerCapabilities
    let identity: QualiaAnalyzerIdentity
    let predict: @Sendable (String) async throws -> Float

    func analyze(_ input: QualiaInput) async throws -> QualiaObservation {
        guard let language = input.language else { throw QualiaError.languageUndetermined }
        guard capabilities.languages.contains(language) else { throw QualiaError.unsupportedLanguage(language) }
        guard input.context.isEmpty else { throw QualiaError.unsupportedContext }
        let score = try await predict(input.text)
        return try QualiaObservation(
            inputID: input.id, dimensions: .init(valence: QualiaScore(value: score)),
            language: language, analyzer: identity
        )
    }
}
