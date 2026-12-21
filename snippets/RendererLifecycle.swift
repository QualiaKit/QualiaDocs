// snippet.hide
import QualiaKit

@MainActor
func previewOnDevice(pattern: HapticPattern) async throws {
// snippet.show
    let renderer = CoreHapticRenderer()
    guard renderer.capabilities.supportsHaptics else { return }

    try renderer.prepare()
    try renderer.execute(.play(pattern: pattern, channel: .accent))

    // When the screen leaves the foreground
    await renderer.suspend()
// snippet.hide
}
// snippet.show
