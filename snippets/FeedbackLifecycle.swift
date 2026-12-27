// snippet.hide
import QualiaKit

@MainActor
func checkTone(_ draft: String) async -> Float? {
// snippet.show
    let feedback = SentimentFeedback()
    await feedback.setActive(true).value
    await feedback.analyze(draft)
    let result = feedback.state
    await feedback.setActive(false).value
    guard case .completed(let analysis) = result else { return nil }
    return analysis.score
// snippet.hide
}
// snippet.show
