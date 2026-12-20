import Foundation
import QualiaKit
import QualiaCoreML

func quietScore(in folder: URL) async throws -> Float {
    let source = FileQualiaModelSource(directory: folder)
    let analyzer = try await CoreMLQualiaAnalyzer(source: source)
    let input = try QualiaInput(
        id: QualiaInputID(rawValue: "single"),
        text: "quiet", language: QualiaLanguage(rawValue: "en")
    )
    let result = try await analyzer.analyze(input)
    let key: QualiaSignal = "com.qualiakit.fixture.component0"
    guard let score = result.signals[key] else { throw CoreMLRuntimeError.missingOutput }
    return score.value
}
