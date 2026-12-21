// snippet.hide
import QualiaKit

func heartbeatCycle() throws -> HapticPattern {
// snippet.show
    let parameters = try HeartbeatParameters(
        beatsPerMinute: 75,
        intensity: HapticValue(0.4),
        sharpness: HapticValue(0.2)
    )
    let beat = try HeartbeatPatternFactory().makePattern(
        parameters: parameters,
        maximumDuration: .seconds(12)
    )
// snippet.hide
    return beat
}
// snippet.show
