import QualiaKit

func checkReaderCues() {
    assert(readerCue(for: .full) == .fade)
    assert(readerCue(for: .unavailable) == .visualOnly)

    let tapsOnly = HapticCapabilities(
        supportsHaptics: true,
        supportsContinuousHaptics: false,
        supportsParameterCurves: false
    )
    assert(readerCue(for: tapsOnly) == .tap)
}

enum ReaderCue {
    case visualOnly, tap, fade
}

func readerCue(for device: HapticCapabilities) -> ReaderCue {
    guard device.supportsHaptics else { return .visualOnly }
    guard device.supportsContinuousHaptics, device.supportsParameterCurves else {
        return .tap
    }
    return .fade
}
