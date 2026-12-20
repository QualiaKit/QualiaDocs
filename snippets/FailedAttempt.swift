import QualiaKit
import QualiaTesting

@MainActor
func failedAttempt() throws -> HapticRecordingEntry? {
    let renderer = RecordingHapticRenderer()
    try renderer.prepare()
    renderer.failNext(with: .playerStartFailed)
    let tap = try HapticEvent.transient(
        at: .zero, intensity: HapticValue(0.3), sharpness: HapticValue(0.5)
    )
    let cue = try HapticPattern(duration: .milliseconds(90), events: [tap])
    do {
        try renderer.execute(.play(pattern: cue, channel: .accent))
        return nil
    } catch HapticError.playerStartFailed {
        return renderer.history.last { $0.result == .failure(.playerStartFailed) }
    }
}
