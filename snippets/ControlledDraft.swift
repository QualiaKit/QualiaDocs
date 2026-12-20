import QualiaKit
import QualiaTesting

func lateAnswer() async throws -> QualiaObservation {
    let analyzer = try ControlledAnalyzer(
        capabilities: AppleSentimentAnalyzer().capabilities,
        identity: QualiaAnalyzerIdentity(identifier: "test.draft", version: "1"),
        cancellationBehavior: .ignore
    )
    let input = try QualiaInput(
        id: QualiaInputID(rawValue: "old"), text: "Old draft", language: QualiaLanguage(rawValue: "en")
    )
    let work = Task { try await analyzer.analyze(input) }
    let request = try await analyzer.waitForRequest(number: 1)
    work.cancel()
    try await analyzer.complete(request.number, dimensions: .init(valence: QualiaScore(value: 0.8)))
    return try await work.value
}
