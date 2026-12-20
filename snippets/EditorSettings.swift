import QualiaKit

func editorSettings(delay: Int) throws -> QualiaLiveReactionConfiguration {
    do {
        return try QualiaLiveReactionConfiguration(
            debounce: .milliseconds(delay), minimumCharacters: 8
        )
    } catch QualiaLiveReactionConfigurationError.negativeDebounce {
        return .default
    }
}
