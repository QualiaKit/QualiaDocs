// snippet.hide
import QualiaKit

func muteReader(_ session: QualiaSession) async throws -> QualiaSessionSnapshot {
// snippet.show
    let before = await session.snapshot
    try await session.updateHapticPreferences(.disabled)
    let after = await session.snapshot

    assert(after.scene.revision == before.scene.revision)
// snippet.hide
    return after
}
// snippet.show
