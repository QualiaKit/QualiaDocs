import QualiaKit

func fadeOut(on device: HapticCapabilities) throws -> HapticPattern {
    guard device.supportsHaptics else { throw HapticError.hapticsUnavailable }
    guard device.supportsContinuousHaptics else {
        throw HapticError.unsupportedFeature(.continuousHaptics)
    }
    guard device.supportsParameterCurves else {
        throw HapticError.unsupportedFeature(.parameterCurves)
    }

    let length = Duration.milliseconds(400)
    let strength = try HapticValue(0.6)
    let event = try HapticEvent.continuous(
        at: .zero, duration: length, intensity: strength, sharpness: HapticValue(0.2)
    )
    let curve = try HapticParameterCurve(parameter: .intensity, controlPoints: [
        HapticCurveControlPoint(at: .zero, value: strength),
        HapticCurveControlPoint(at: length, value: HapticValue(0))
    ])
    return try HapticPattern(duration: length, events: [event], curves: [curve])
}
