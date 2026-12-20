import QualiaKit

func tapReceipt(_ response: QualiaResponse) -> (taps: Int, dispatch: Duration?) {
    let receipt: QualiaExecutionSummary = response.execution
    let accepted = receipt.commands.filter { attempt in
        guard case .play = attempt.command else { return false }
        return attempt.outcome == .succeeded
    }
    let timing: QualiaExecutionTiming? = receipt.timing
    return (accepted.count, timing?.dispatch)
}
