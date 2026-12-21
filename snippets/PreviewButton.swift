// snippet.hide
import QualiaKit
import SwiftUI

@MainActor
struct ToneCheck: View {
    @StateObject private var feedback = SentimentFeedback()
    @State private var draft = "I’m so glad you came."

    var body: some View {
// snippet.show
        VStack {
            TextField("Message", text: $draft)
            Button("Check tone") {
                Task { await feedback.analyze(draft) }
            }
            .disabled(!feedback.isReady || feedback.isProcessing || draft.isEmpty)

            if let score = feedback.score {
                Text(score.formatted())
            }
        }
        .sentimentFeedback(feedback)
// snippet.hide
    }
}
// snippet.show
