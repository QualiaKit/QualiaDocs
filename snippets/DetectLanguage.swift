// snippet.hide
import QualiaKit

func draftLanguage(_ input: QualiaInput) throws -> QualiaLanguageResolution {
// snippet.show
    let english = try QualiaLanguage(rawValue: "en")
    let resolver = try QualiaLanguageResolver(
        policy: .preferExplicitThenDetect(allowed: [english]),
        minimumConfidence: 0.8,
        detector: AppleLanguageDetector()
    )

    let resolution = try resolver.resolve(for: input)
    print(resolution.language, resolution.source)
// snippet.hide
    return resolution
}
// snippet.show
