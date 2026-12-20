import QualiaKit

func restoreLoop(_ effect: HapticActiveEffect, strength: Float) throws -> QualiaReactionState {
    guard effect.channel == .ambient else { return .empty }
    do {
        let saved = try QualiaAppliedAmbientState(
            effectID: effect.id, normalizedValue: strength, intensityScale: 1, pattern: effect.pattern
        )
        return QualiaReactionState.empty.applying(saved)
    } catch QualiaReactionStateError.invalidNormalizedValue {
        return .empty
    }
}
