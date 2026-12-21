// snippet.hide
import QualiaKit

func checkReaderCues() {
// snippet.show
    let tapsOnly = HapticCapabilities(
        supportsHaptics: true,
        supportsContinuousHaptics: false,
        supportsParameterCurves: false
    )

    assert(tapsOnly.supportsHaptics)
    assert(!HapticCapabilities.unavailable.supportsHaptics)
    assert(HapticCapabilities.full.supportsParameterCurves)
// snippet.hide
}
// snippet.show
