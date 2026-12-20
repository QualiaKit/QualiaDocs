import SwiftUI
import QualiaKit

@MainActor
struct ToneCheck: View {
    @StateObject private var feedback = SentimentFeedback()
    @State private var draft = "I’m so glad you came."

    var body: some View {
        VStack {
            TextField("Message", text: $draft)
            Button("Check tone") {
                Task { await feedback.analyze(draft) }
            }
            .disabled(!feedback.isReady || feedback.isProcessing || draft.isEmpty)
            if let score = feedback.score {
                Text(score.formatted())
            }
            if feedback.error != nil {
                Button("Try again") { feedback.reset() }
            }
        }
        .sentimentFeedback(feedback)
    }
}
