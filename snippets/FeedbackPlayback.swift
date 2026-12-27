// snippet.hide
import QualiaKit
import SwiftUI

@MainActor
struct FeedbackResult: View {
    let feedback: SentimentFeedback

    var body: some View {
// snippet.show
        if case .completed(let analysis) = feedback.state {
            Text(analysis.score.formatted())
            switch analysis.playback {
            case .played:
                Text("Pulse played.")
            case .notPlayed:
                Text("No pulse.")
            case .failed(let error):
                Text("Pulse failed: \(String(describing: error))")
                Button("Retry setup") { feedback.reset() }
            }
        }
// snippet.hide
    }
}
// snippet.show
