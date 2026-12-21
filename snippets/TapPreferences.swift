// snippet.hide
import QualiaKit

func tapsOnly(enabled: Bool) throws -> QualiaHapticConfiguration {
// snippet.show
    let preferences = try QualiaHapticPreferences(
        enabled: enabled,
        continuousEffectsEnabled: false,
        intensityScale: 0.5
    )
    let haptics = QualiaHapticConfiguration(
        preferences: preferences, arbitration: .independentOwners
    )
// snippet.hide
    return haptics
}
// snippet.show
