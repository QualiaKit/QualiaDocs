// snippet.hide
import QualiaKit

struct BorderlineDetector: QualiaLanguageDetecting {
    let candidate: QualiaLanguageDetection

    func detectLanguage(in text: String) -> QualiaLanguageDetection? {
        text.isEmpty ? nil : candidate
    }
}

func checkConfidence(sink: any QualiaDiagnosticsSink) throws -> QualiaLanguageResolution.Source {
    let input = try QualiaInput(id: QualiaInputID(rawValue: "d1"), text: "OK")
// snippet.show
    let english = try QualiaLanguage(rawValue: "en")
    let candidate = try QualiaLanguageDetection(language: english, confidence: 0.79)
    let resolver = try QualiaLanguageResolver(
        policy: .detect(allowed: [english]),
        minimumConfidence: 0.8,
        detector: BorderlineDetector(candidate: candidate)
    ) { event in
        if case .language(.detect, .detected, .belowThreshold, .undetermined) = event {
            sink.emit(.preparation(event))
        }
    }

    let resolution = try resolver.resolve(for: input)
// snippet.hide
    return resolution.source
}
// snippet.show
