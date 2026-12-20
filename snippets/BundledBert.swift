import Foundation
import QualiaCoreML
import QualiaKit

func classifyGreeting(bundle: Bundle) async throws -> QualiaObservation {
    let source = try BundledQualiaModelSource(bundle: bundle, subdirectory: "Bert/cased-single")
    let analyzer = try await BertQualiaAnalyzer(source: source)
    let greeting = try QualiaInput(
        id: QualiaInputID(rawValue: "basic"), text: "Hello world!",
        language: QualiaLanguage(rawValue: "en")
    )
    return try await analyzer.analyze(greeting)
}
