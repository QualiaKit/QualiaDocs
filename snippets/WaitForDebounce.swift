import QualiaTesting

func debounceDeadline() async throws -> Duration {
    let clock = TestQualiaClock()
    let pending = Task {
        try await clock.sleep(for: .milliseconds(350))
        return clock.now
    }
    try await clock.waitUntilSleeping()
    try clock.advance(by: .milliseconds(350))
    return try await pending.value
}
