import QualiaKit

func muteReader(_ session: QualiaSession) async throws -> QualiaSessionSnapshot {
    try await session.updateHapticPreferences(.disabled)
    return await session.snapshot
}
