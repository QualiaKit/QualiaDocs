// snippet.hide
import QualiaKit

@MainActor
func readerLoop(renderer: any HapticRendering, beat: HapticPattern) throws {
// snippet.show
    let owner = try HapticOwnerID(rawValue: "reader")
    let id = try HapticEffectID(rawValue: "heartbeat", scope: .owned(owner))
    try renderer.execute(
        .start(id: id, pattern: beat, channel: .ambient), ownedBy: owner
    )

    assert(renderer.activeEffects[id]?.channel == .ambient)
    try renderer.stopEffects(ownedBy: owner)
// snippet.hide
}
// snippet.show
