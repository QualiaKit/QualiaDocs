// snippet.hide
import QualiaTesting

@MainActor
func resetWhileInactive() async throws {
    let renderer = RecordingHapticRenderer()
    try renderer.prepare()
// snippet.show
    await renderer.suspend()
    renderer.simulateEngineReset()

    let event = renderer.lifecycleHistory.last
    assert(event == .engineReset(.suppressedWhileSuspended))
    assert(renderer.isSuspended)
// snippet.hide
}
// snippet.show
