// snippet.hide
import SwiftUI
import QualiaKit

struct AcceptedPassage: View {
    let session: QualiaSession
    let passage: QualiaInput
    let receive: QualiaReactionResultHandler

    var body: some View {
// snippet.show
        Text(passage.text)
            .qualiaReaction(
                eventID: passage.id,
                input: passage,
                session: session,
                onResult: receive
            )
// snippet.hide
    }
}
// snippet.show
