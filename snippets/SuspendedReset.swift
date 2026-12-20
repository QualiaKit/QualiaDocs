import QualiaTesting

@MainActor
func resetWhileInactive() async throws -> Bool {
    let renderer = RecordingHapticRenderer()
    try renderer.prepare()
    await renderer.suspend()
    renderer.simulateEngineReset()
    let expected = HapticRecordingLifecycleEvent.engineReset(.suppressedWhileSuspended)
    return renderer.lifecycleHistory.last == expected && renderer.isSuspended
}
