import QualiaKit

struct BorderlineDetector: QualiaLanguageDetecting {
    let candidate: QualiaLanguageDetection

    func detectLanguage(in text: String) -> QualiaLanguageDetection? {
        text.isEmpty ? nil : candidate
    }
}

func checkConfidence(sink: any QualiaDiagnosticsSink) throws -> QualiaLanguageResolution.Source {
    let en = try QualiaLanguage(rawValue: "en")
    let resolver = try QualiaLanguageResolver(
        policy: .detect(allowed: [en]), minimumConfidence: 0.8,
        detector: BorderlineDetector(candidate: .init(language: en, confidence: 0.79))
    ) { event in
        if case .language(.detect, .detected, .belowThreshold, .undetermined) = event {
            sink.emit(.preparation(event))
        }
    }
    let draft = try QualiaInput(id: QualiaInputID(rawValue: "d1"), text: "OK")
    return try resolver.resolve(for: draft).source
}
