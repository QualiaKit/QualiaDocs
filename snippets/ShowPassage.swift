import SwiftUI
import QualiaKit

struct AcceptedPassage: View {
    let session: QualiaSession
    let passage: QualiaInput
    let onResult: QualiaReactionResultHandler

    var body: some View {
        Text(passage.text)
            .qualiaReaction(eventID: passage.id, input: passage, session: session, onResult: onResult)
    }
}
