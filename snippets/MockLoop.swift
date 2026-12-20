import Qualia

func verifyLegacyLoop() -> Bool {
    let output = MockHapticProvider()
    let pattern = HapticPattern(
        events: [HapticEvent(delay: 0, intensity: 0.6)],
        looping: true, loopDuration: 1.5
    )
    output.prepare()
    output.play(pattern: pattern, baseIntensity: 0.5)
    let started = output.isLooping
    output.stopLooping()
    return started && !output.isLooping && output.playedIntensities == [0.5]
}
