// snippet.hide
import QualiaKit
// snippet.show
struct FixedDetector: QualiaLanguageDetecting {
    let candidate: QualiaLanguageDetection

    func detectLanguage(in text: String) -> QualiaLanguageDetection? {
        text.isEmpty ? nil : candidate
    }
}
