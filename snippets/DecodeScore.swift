import Foundation
import QualiaKit

func loadGain(from data: Data = Data(#"{"value":0.8}"#.utf8)) throws -> HapticValue {
    let score = try JSONDecoder().decode(QualiaScore.self, from: data)
    return try HapticValue(score.value)
}
