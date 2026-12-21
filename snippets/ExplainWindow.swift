// snippet.hide
import QualiaKit

func historyHint(for event: QualiaPreparationDiagnostic) -> String? {
// snippet.show
    switch event {
    case let .context(before, after, .trimmed):
        let removed = before.fragments - after.fragments
        return "Removed \(removed) earlier lines. Kept \(after.utf8Bytes) bytes."
    case .context(_, _, .currentTextTooLarge):
        return "Shorten this passage."
    case .analyzerRejected(.unsupportedContext):
        return "Turn off history."
    case .analyzerRejected(.unsupportedLanguage):
        return "Choose a supported language."
    default:
        return nil
    }
// snippet.hide
}
// snippet.show
