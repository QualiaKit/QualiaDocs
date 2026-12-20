import QualiaKit

func tapsOnly(enabled: Bool) throws -> QualiaHapticConfiguration {
    let preferences = try QualiaHapticPreferences(
        enabled: enabled, continuousEffectsEnabled: false, intensityScale: 0.5
    )
    return QualiaHapticConfiguration(preferences: preferences, arbitration: .independentOwners)
}
