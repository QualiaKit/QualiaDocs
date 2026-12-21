// snippet.hide
import QualiaKit

func tensionScene() throws -> QualiaSceneStateConfiguration {
// snippet.show
    let tension = try QualiaContinuousSignalConfiguration(
        smoothingHalfLife: .seconds(1),
        missingDataPolicy: .decay(halfLife: .seconds(4), toward: 0),
        trendEpsilon: 0.025
    )
    let phase = try QualiaScenePhaseConfiguration(
        signals: [.suspense], idleThreshold: 0.1, buildingThreshold: 0.35, activeThreshold: 0.7
    )
    let settings = try QualiaSceneReducerConfiguration(
        signals: [.suspense: .continuous(tension), .shock: .event],
        phase: phase
    )
// snippet.hide
    return settings
}
// snippet.show
