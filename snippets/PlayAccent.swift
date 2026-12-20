import QualiaKit

@MainActor
func playConfirmation(using renderer: CoreHapticRenderer) throws -> Bool {
    guard renderer.capabilities.supportsHaptics else { return false }
    if renderer.lifecycleState == .idle { try renderer.prepare() }
    guard renderer.isPrepared else { return false }

    let tap = try HapticEvent.transient(
        at: .zero, intensity: HapticValue(0.45), sharpness: HapticValue(0.7)
    )
    let pattern = try HapticPattern(duration: .milliseconds(80), events: [tap])
    do {
        try renderer.execute(.play(pattern: pattern, channel: .accent))
        return true
    } catch HapticError.hapticsUnavailable {
        return false
    }
}
