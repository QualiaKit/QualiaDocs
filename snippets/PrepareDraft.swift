// snippet.hide
import QualiaKit

func prepareDraft(_ input: QualiaInput, sink: any QualiaDiagnosticsSink) async throws -> QualiaInput {
    let analyzer = AppleSentimentAnalyzer()
    let record: @Sendable (QualiaPreparationDiagnostic) -> Void = { event in
        sink.emit(.preparation(event))
    }
// snippet.show
    let resolver = try QualiaLanguageResolver(
        policy: .detect(allowed: analyzer.capabilities.languages),
        minimumConfidence: 0.7,
        diagnostics: record
    )
    let window = try QualiaContextWindow(
        configuration: .init(maximumFragments: 0, maximumCharacters: 4000),
        diagnostics: record
    )
    let preparer = QualiaInputPreparer(
        languageResolver: resolver, contextWindow: window, diagnostics: record
    )
    let prepared = try await preparer.prepare(input, for: analyzer.capabilities)
// snippet.hide
    return prepared
}
// snippet.show
