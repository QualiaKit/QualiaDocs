// snippet.hide
import QualiaKit

func repeatTick(tick: HapticEvent) throws -> HapticPattern {
// snippet.show
    let cycle = Duration.milliseconds(800)
    let rhythm = try HapticPattern(
        duration: cycle,
        events: [tick],
        looping: .loop(period: cycle),
        playbackDuration: .seconds(4)
    )
// snippet.hide
    return rhythm
}
// snippet.show
