import QualiaKit

struct ReviewAnalyzer: QualiaAnalyzing {
    let predict: @Sendable (String) async throws -> Float
    let capabilities: QualiaAnalyzerCapabilities
    let identity: QualiaAnalyzerIdentity

    init(predict: @escaping @Sendable (String) async throws -> Float) throws {
        self.predict = predict
        identity = try QualiaAnalyzerIdentity(identifier: "reviews.local", version: "1")
        capabilities = try QualiaAnalyzerCapabilities(
            languages: [QualiaLanguage(rawValue: "en")],
            dimensions: [.valence], signals: [], acceptsContext: false, execution: .onDevice
        )
    }

    var diagnosticIdentity: QualiaDiagnosticIdentity? {
        .init(identifier: identity.identifier, version: identity.version)
    }

    func analyze(_ input: QualiaInput) async throws -> QualiaObservation {
        guard let language = input.language else { throw QualiaError.languageUndetermined }
        guard capabilities.languages.contains(language) else { throw QualiaError.unsupportedLanguage(language) }
        guard input.context.isEmpty else { throw QualiaError.unsupportedContext }
        try Task.checkCancellation()
        let probability = try await predict(input.text)
        try Task.checkCancellation()
        return try QualiaObservation(
            inputID: input.id, dimensions: .init(valence: QualiaScore(value: probability)),
            language: language, analyzer: identity
        )
    }
}
