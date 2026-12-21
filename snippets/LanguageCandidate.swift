// snippet.hide
import QualiaKit

func languageCandidate() -> QualiaLanguageDetection? {
// snippet.show
    let detector = AppleLanguageDetector()
    let candidate = detector.detectLanguage(in: "The next train leaves at noon.")

    if let candidate {
        print(candidate.language, candidate.confidence)
    }
// snippet.hide
    return candidate
}
// snippet.show
