// snippet.hide
import Qualia

func legacyOutput(enabled: Bool) -> any HapticProvider {
    #if os(iOS)
// snippet.show
    let provider: any HapticProvider
    if enabled {
        provider = IOSHapticProvider()
    } else {
        provider = NoOpHapticProvider()
    }
// snippet.hide
    provider.prepare()
    return provider
    #else
    return NoOpHapticProvider()
    #endif
}
// snippet.show
