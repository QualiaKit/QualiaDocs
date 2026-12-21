// snippet.hide
import QualiaKit

func storySetupHint(
    model: QualiaAnalyzerCapabilities, device: HapticCapabilities
) throws -> String? {
// snippet.show
    do {
        try HorrorNarrativePolicy().validate(analyzerCapabilities: model, hapticCapabilities: device)
        return nil
    } catch QualiaReactionConfigurationError.missingAnalyzerSignal(.suspense) {
        return "Choose a model with suspense scores."
    } catch QualiaReactionConfigurationError.unsupportedHapticFeature(.continuousHaptics) {
        return "Check whether the model supplies impact or shock for accents."
    } catch QualiaReactionConfigurationError.hapticsUnavailable {
        return "Use silent reading on this device."
    }
// snippet.hide
}
// snippet.show
