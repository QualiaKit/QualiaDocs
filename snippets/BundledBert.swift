// snippet.hide
import Foundation
import QualiaCoreML
import QualiaKit

func classifyGreeting(bundle: Bundle) async throws -> QualiaObservation {
// snippet.show
    let source = try BundledQualiaModelSource(bundle: bundle, subdirectory: "Bert/cased-single")
    let analyzer = try await BertQualiaAnalyzer(source: source)
    let greeting = try QualiaInput(
        id: QualiaInputID(rawValue: "basic"), text: "Hello world!",
        language: QualiaLanguage(rawValue: "en")
    )
    let observation = try await analyzer.analyze(greeting)
// snippet.hide
    return observation
}
// snippet.show
