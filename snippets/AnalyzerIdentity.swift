// snippet.hide
import QualiaKit

func reviewIdentity(input: QualiaInput, score: QualiaScore) throws -> QualiaObservation {
// snippet.show
    let identity = try QualiaAnalyzerIdentity(identifier: "reviews.local", version: "2")
    let observation = try QualiaObservation(
        inputID: input.id,
        dimensions: .init(valence: score),
        language: QualiaLanguage(rawValue: "en"),
        analyzer: identity
    )
// snippet.hide
    return observation
}
// snippet.show
