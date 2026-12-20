import QualiaKit

func doorSlam() throws -> QualiaSceneTransition {
    let cue = try QualiaObservation(
        inputID: QualiaInputID(rawValue: "door"),
        signals: [
            .suspense: QualiaScore(value: 0.9, confidence: 0.95),
            .impact: QualiaScore(value: 0.8, confidence: 0.9)
        ],
        language: QualiaLanguage(rawValue: "en"),
        analyzer: QualiaAnalyzerIdentity(identifier: "reader.fixture", version: "1")
    )
    let reducer: any QualiaSceneReducing = QualiaSceneReducer(configuration: .narrative)
    let change = reducer.reduce(state: .initial(), observation: cue, at: .seconds(1))
    assert(change.current.phase == .active)
    assert(change.current.trends[.suspense] == .rising)
    assert(change.events[.impact] != nil && change.current.signals[.impact] == nil)
    return change
}
