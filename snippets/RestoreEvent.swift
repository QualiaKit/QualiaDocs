// snippet.hide
import QualiaKit

func restoreImpact(
    from old: QualiaSceneState, to next: QualiaSceneState, score: QualiaScore
) throws -> QualiaSceneTransition? {
// snippet.show
    do {
        return try QualiaSceneTransition(
            previous: old, current: next, evidence: [.impact: score], events: [.impact: score]
        )
    } catch QualiaSceneValidationError.nonMonotonicTransitionTime {
        return nil
    } catch QualiaSceneValidationError.invalidTransitionRevision {
        return nil
    }
// snippet.hide
}
// snippet.show
