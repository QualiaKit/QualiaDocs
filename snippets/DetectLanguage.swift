import QualiaKit

func draftLanguage(_ input: QualiaInput) throws -> QualiaLanguageResolution? {
    let english = try QualiaLanguage(rawValue: "en")
    let detector: any QualiaLanguageDetecting = AppleLanguageDetector()
    let resolver: any QualiaLanguageResolving = try QualiaLanguageResolver(
        policy: .preferExplicitThenDetect(allowed: [english]),
        minimumConfidence: 0.8,
        detector: detector
    )
    do {
        return try resolver.resolve(for: input)
    } catch QualiaError.languageUndetermined {
        return nil
    }
}
