// snippet.hide
import QualiaKit

@MainActor
func playHeartbeat(renderer: any HapticRendering) throws {
    let owner = try HapticOwnerID(rawValue: "reader")
    let factory = HeartbeatPatternFactory()
    let calm = try factory.makePattern(
        parameters: HeartbeatParameters(
            beatsPerMinute: 65,
            intensity: HapticValue(0.35),
            sharpness: HapticValue(0.2)
        ),
        maximumDuration: .seconds(12)
    )
    let tense = try factory.makePattern(
        parameters: HeartbeatParameters(
            beatsPerMinute: 110,
            intensity: HapticValue(0.6),
            sharpness: HapticValue(0.3)
        ),
        maximumDuration: .seconds(8)
    )
// snippet.show
    let id = try HapticEffectID(rawValue: "heartbeat", scope: .owned(owner))

    try renderer.execute(.start(id: id, pattern: calm, channel: .ambient), ownedBy: owner)

    try renderer.execute(.replace(id: id, pattern: tense, channel: .ambient), ownedBy: owner)

    try renderer.execute(.stop(id: id), ownedBy: owner)
// snippet.hide
}
// snippet.show
