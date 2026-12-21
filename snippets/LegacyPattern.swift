// snippet.hide
import Qualia

@MainActor
func previewLegacyCue() {
    HapticEngine.shared.prepareHaptics()
// snippet.show
    let engine = HapticEngine.shared
    let cue = HapticPattern(events: [
        HapticEvent(delay: 0, intensity: 0.7),
        HapticEvent(delay: 0.1, intensity: 0.4)
    ])
    engine.register(pattern: cue, for: .positive)
    engine.play(for: .positive, intensity: 0.5)
// snippet.hide
}
// snippet.show
