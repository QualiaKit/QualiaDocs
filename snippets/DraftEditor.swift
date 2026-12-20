import QualiaKit
import SwiftUI

@MainActor
struct DraftEditor: View {
    let session: QualiaSession
    @State private var draft = ""
    @State private var status = ""

    var body: some View {
        VStack {
            TextEditor(text: $draft)
                .qualiaLiveReaction(text: $draft, configuration: .default,
                                    session: session, onResult: receive)
            Text(status)
        }
    }

    private var receive: QualiaReactionResultHandler {
        { result in
            switch result {
            case .success(let response):
                status = response.observation.dimensions.valence?.value.formatted() ?? ""
            case .failure(let error) where error is CancellationError:
                break
            case .failure:
                status = "Could not score this draft."
            }
        }
    }
}
