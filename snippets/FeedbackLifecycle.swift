// snippet.hide
import QualiaKit

@MainActor
func checkTone(_ draft: String) async -> Float? {
// snippet.show
    let feedback = SentimentFeedback()
    await feedback.setActive(true).value
    await feedback.analyze(draft)
    let score = feedback.score
    await feedback.setActive(false).value
// snippet.hide
    return score
}
// snippet.show
