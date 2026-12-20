import Qualia

func legacyOutput(enabled: Bool) -> any HapticProvider {
    let provider: any HapticProvider
    #if os(iOS)
    if enabled {
        provider = IOSHapticProvider()
    } else {
        provider = NoOpHapticProvider()
    }
    #else
    provider = NoOpHapticProvider()
    #endif
    provider.prepare()
    return provider
}
