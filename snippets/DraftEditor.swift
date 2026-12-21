// snippet.hide
import QualiaKit
import SwiftUI

@MainActor
struct DraftEditor: View {
    let session: QualiaSession
    @State private var draft = ""
    @State private var status = ""

    var body: some View {
// snippet.show
        TextEditor(text: $draft)
            .qualiaLiveReaction(
                text: $draft,
                configuration: .default,
                session: session,
                onResult: receive
            )
// snippet.hide
    }

    private var receive: QualiaReactionResultHandler {
        { result in
            if case .success(let response) = result {
                status = response.observation.dimensions.valence?.value.formatted() ?? ""
            }
        }
    }
}
// snippet.show
