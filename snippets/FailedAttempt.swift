// snippet.hide
import QualiaKit
import QualiaTesting

@MainActor
func failedAttempt() throws -> HapticRecordingEntry? {
    let renderer = RecordingHapticRenderer()
    try renderer.prepare()
    let tap = try HapticEvent.transient(
        at: .zero,
        intensity: HapticValue(0.45),
        sharpness: HapticValue(0.7)
    )
    let pattern = try HapticPattern(duration: .milliseconds(80), events: [tap])
// snippet.show
    renderer.failNext(with: .playerStartFailed)

    do {
        try renderer.execute(.play(pattern: pattern, channel: .accent))
    } catch HapticError.playerStartFailed {
        let attempt = renderer.history.last
        assert(attempt?.result == .failure(.playerStartFailed))
        return attempt
    }
// snippet.hide
    return nil
}
// snippet.show
