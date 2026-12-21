// snippet.hide
import QualiaKit

func slowerStage(in response: QualiaResponse) -> QualiaDiagnosticEvent.TimingStage? {
// snippet.show
    guard let timing = response.execution.timing else { return nil }

    return timing.stateAndPolicy > timing.dispatch
        ? .stateAndPolicy
        : .dispatch
// snippet.hide
}
// snippet.show
