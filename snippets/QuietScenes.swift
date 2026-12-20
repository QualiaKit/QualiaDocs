import QualiaKit

struct QuietScenes: QualiaReactionPolicy {
    let base: HorrorNarrativePolicy

    func validate(analyzerCapabilities: QualiaAnalyzerCapabilities,
                  hapticCapabilities: HapticCapabilities) throws {
        try base.validate(analyzerCapabilities: analyzerCapabilities, hapticCapabilities: hapticCapabilities)
    }

    func plan(for transition: QualiaSceneTransition, context: QualiaReactionContext) -> QualiaReactionPlan {
        guard transition.current.phase == .idle, context.state.activeEffects.isEmpty else {
            return base.plan(for: transition, context: context)
        }
        let reason = QualiaReactionRationale(
            policyIdentifier: "reader.quiet", policyVersion: "1", ruleIdentifier: "skip-idle",
            facts: [QualiaDiagnosticFact(key: "phase", value: "idle")]
        )
        return .preservingState(hapticCommands: [], rationale: reason, from: context)
    }
}
