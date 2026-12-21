// snippet.hide
import QualiaKit

func gentlePulse(for change: QualiaSceneTransition) throws -> QualiaReactionPlan {
// snippet.show
    let settings = try SentimentPulsePolicy.Configuration(
        minimumDistanceFromNeutral: 0.2, minimumIntensity: 0.1, maximumIntensity: 0.45
    )
    let policy = SentimentPulsePolicy(configuration: settings)
    let context = QualiaReactionContext(
        analyzerCapabilities: AppleSentimentAnalyzer().capabilities,
        hapticCapabilities: .full,
        instant: change.current.updatedAt,
        effectScope: .global
    )
    let plan = policy.plan(for: change, context: context)
// snippet.hide
    return plan
}
// snippet.show
