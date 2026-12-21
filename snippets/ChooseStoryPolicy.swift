// snippet.hide
import QualiaKit

func storyPolicy(
    model: QualiaAnalyzerCapabilities, device: HapticCapabilities
) throws -> HorrorNarrativePolicy {
// snippet.show
    let canLoop = model.signals.contains(.suspense) && device.supportsContinuousHaptics
    let settings = try HorrorNarrativePolicy.Configuration(
        heartbeat: HeartbeatPolicyConfiguration(maximumDuration: .seconds(6)),
        compatibilityMode: canLoop ? .strict : .transientAccentsOnly
    )
    let policy = HorrorNarrativePolicy(configuration: settings)
    try policy.validate(analyzerCapabilities: model, hapticCapabilities: device)
// snippet.hide
    return policy
}
// snippet.show
