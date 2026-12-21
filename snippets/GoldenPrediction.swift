// snippet.hide
import Foundation
import QualiaKit
import QualiaCoreML

func quietScore(in folder: URL) async throws -> Float {
// snippet.show
    let source = FileQualiaModelSource(directory: folder)
    let analyzer = try await CoreMLQualiaAnalyzer(source: source)
    let input = try QualiaInput(
        id: QualiaInputID(rawValue: "single"),
        text: "quiet",
        language: QualiaLanguage(rawValue: "en")
    )

    let observation = try await analyzer.analyze(input)
    let score = observation.signals["com.qualiakit.fixture.component0"]
// snippet.hide
    guard let score else { throw CoreMLRuntimeError.missingOutput }
    return score.value
}
// snippet.show
