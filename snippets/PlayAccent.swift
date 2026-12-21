// snippet.hide
import QualiaKit

@MainActor
func playConfirmation(renderer: any HapticRendering) throws {
// snippet.show
    let tap = try HapticEvent.transient(
        at: .zero,
        intensity: HapticValue(0.45),
        sharpness: HapticValue(0.7)
    )
    let pattern = try HapticPattern(duration: .milliseconds(80), events: [tap])

    try renderer.execute(.play(pattern: pattern, channel: .accent))
// snippet.hide
}
// snippet.show
