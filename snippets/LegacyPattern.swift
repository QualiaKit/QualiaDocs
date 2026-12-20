import Qualia

@MainActor
func previewLegacyCue() {
    let cue = HapticPattern(events: [
        HapticEvent(delay: 0, intensity: 0.7),
        HapticEvent(delay: 0.1, intensity: 0.4)
    ])
    let engine = HapticEngine.shared
    engine.prepareHaptics()
    engine.register(pattern: cue, for: .positive)
    engine.play(for: .positive, intensity: 0.5)
}
