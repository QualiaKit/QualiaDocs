// snippet.hide
import QualiaKit
import SwiftUI

@MainActor
struct ToneCheck: View {
    @State private var feedback = SentimentFeedback()
    @State private var draft = "I’m so glad you came."

    var body: some View {
// snippet.show
        VStack {
            TextField("Message", text: $draft)
            Button("Check tone") {
                Task { await feedback.analyze(draft) }
            }
            .disabled(!feedback.state.canAnalyze || draft.isEmpty)

            switch feedback.state {
            case .inactive, .ready: EmptyView()
            case .preparing, .analyzing: ProgressView()
            case .completed(let analysis):
                Text(analysis.score.formatted())
                if case .failed = analysis.playback {
                    Button("Retry setup") { feedback.reset() }
                }
            case .analysisFailed: Text("Check the text and try again.")
            case .setupFailed, .cleanupFailed:
                Button("Retry setup") { feedback.reset() }
            }
        }
        .sentimentFeedback(feedback)
// snippet.hide
    }
}
// snippet.show
