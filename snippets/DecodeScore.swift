// snippet.hide
import Foundation
import QualiaKit

func restoredTap() throws -> HapticEvent {
// snippet.show
    let data = Data(#"{"value":0.8}"#.utf8)
    let score = try JSONDecoder().decode(QualiaScore.self, from: data)
    let intensity = try HapticValue(score.value)

    let tap = try HapticEvent.transient(
        at: .zero, intensity: intensity, sharpness: HapticValue(0.7)
    )
// snippet.hide
    return tap
}
// snippet.show
