// snippet.hide
import QualiaKit

@MainActor
func playFade(renderer: any HapticRendering, fade: HapticPattern) throws {
// snippet.show
    do {
        try renderer.execute(.play(pattern: fade, channel: .accent))
    } catch HapticError.unsupportedFeature(.parameterCurves) {
        print("Use a constant intensity.")
    } catch HapticError.unsupportedFeature(.continuousHaptics) {
        print("Use a short tap.")
    }
// snippet.hide
}
// snippet.show
