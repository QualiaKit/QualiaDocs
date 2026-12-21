// snippet.hide
import QualiaKit
// snippet.show
struct SilentPreview: QualiaReactionPolicy {
    func plan(
        for transition: QualiaSceneTransition,
        context: QualiaReactionContext
    ) -> QualiaReactionPlan {
        let reason = QualiaReactionRationale(
            policyIdentifier: "reader.preview",
            policyVersion: "1",
            ruleIdentifier: "mute-preview",
            facts: [QualiaDiagnosticFact(key: "mode", value: "preview")]
        )
        return .preservingState(hapticCommands: [], rationale: reason, from: context)
    }
}
