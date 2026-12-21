// snippet.hide
import QualiaKit

func fadeOut() throws -> HapticPattern {
// snippet.show
    let length = Duration.milliseconds(400)
    let strength = try HapticValue(0.6)
    let buzz = try HapticEvent.continuous(
        at: .zero, duration: length,
        intensity: strength, sharpness: HapticValue(0.2)
    )
    let fade = try HapticParameterCurve(parameter: .intensity, controlPoints: [
        HapticCurveControlPoint(at: .zero, value: strength),
        HapticCurveControlPoint(at: length, value: HapticValue(0))
    ])
    let pattern = try HapticPattern(duration: length, events: [buzz], curves: [fade])
// snippet.hide
    return pattern
}
// snippet.show
