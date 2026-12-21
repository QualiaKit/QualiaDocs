// snippet.hide
import QualiaKit

func editorSettings(delay: Int) throws -> QualiaLiveReactionConfiguration {
// snippet.show
    do {
        return try QualiaLiveReactionConfiguration(
            debounce: .milliseconds(delay), minimumCharacters: 8
        )
    } catch QualiaLiveReactionConfigurationError.negativeDebounce {
        return .default
    }
// snippet.hide
}
// snippet.show
