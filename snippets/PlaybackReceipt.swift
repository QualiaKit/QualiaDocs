// snippet.hide
import QualiaKit

func tapReceipt(_ response: QualiaResponse) -> (taps: Int, dispatch: Duration?) {
// snippet.show
    let receipt = response.execution
    let taps = receipt.commands.filter { attempt in
        guard case .play = attempt.command else { return false }
        return attempt.outcome == .succeeded
    }
    let dispatchTime = receipt.timing?.dispatch
// snippet.hide
    return (taps.count, dispatchTime)
}
// snippet.show
