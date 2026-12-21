// snippet.hide
import QualiaKit

func failureLabel(_ error: Error, at stage: QualiaDiagnosticEvent.Stage) -> String {
// snippet.show
    let failure = QualiaDiagnosticFailure.redacted(error, stage: stage)
    switch failure.error {
    case .invalidModelOutput(reason: .modelOutput): return "Check the output mapping"
    case .inferenceFailed: return "Prediction failed"
    case .currentTextExceedsContextBounds: return "Shorten this passage"
    case .unsupportedLanguageIdentifier, .languageUndetermined: return "Choose a language"
    default: return failure.error.description
    }
// snippet.hide
}
// snippet.show
