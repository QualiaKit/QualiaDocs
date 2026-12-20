import QualiaKit

func slowerStage(in receipt: QualiaExecutionSummary) -> QualiaDiagnosticEvent.TimingStage? {
    guard let timing = receipt.timing else { return nil }
    return timing.stateAndPolicy > timing.dispatch ? .stateAndPolicy : .dispatch
}
