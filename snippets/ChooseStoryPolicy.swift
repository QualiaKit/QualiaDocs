import QualiaKit

func storyPolicy(
    model: QualiaAnalyzerCapabilities, device: HapticCapabilities
) throws -> HorrorNarrativePolicy {
    let canLoop = model.signals.contains(.suspense) && device.supportsContinuousHaptics
    let mode: HorrorNarrativeCompatibilityMode = canLoop ? .strict : .transientAccentsOnly
    let settings = try HorrorNarrativePolicy.Configuration(
        heartbeat: HeartbeatPolicyConfiguration(maximumDuration: .seconds(6)),
        compatibilityMode: mode
    )
    let policy = HorrorNarrativePolicy(configuration: settings)
    try policy.validate(analyzerCapabilities: model, hapticCapabilities: device)
    return policy
}
