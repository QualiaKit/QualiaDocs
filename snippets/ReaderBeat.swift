import QualiaKit

@MainActor
func updateBeat(
    on renderer: any HapticRendering,
    owner: HapticOwnerID,
    bpm: Double = 75,
    remaining: Duration
) throws {
    let id = try HapticEffectID(rawValue: "beat", scope: .owned(owner))
    guard remaining > .zero else {
        try renderer.execute(.stop(id: id), ownedBy: owner)
        return
    }
    let settings = try HeartbeatParameters(
        beatsPerMinute: bpm, intensity: HapticValue(0.4), sharpness: HapticValue(0.2)
    )
    let beat = try HeartbeatPatternFactory().makePattern(
        parameters: settings, maximumDuration: remaining
    )
    let active: HapticActiveEffect? = renderer.activeEffects[id]
    let command: HapticCommand = active == nil
        ? .start(id: id, pattern: beat, channel: .ambient)
        : .replace(id: id, pattern: beat, channel: .ambient)
    try renderer.execute(command, ownedBy: owner)
}
