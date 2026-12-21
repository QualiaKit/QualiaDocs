// snippet.hide
import QualiaKit
import SwiftUI

@MainActor
struct ReactionLabel: View {
    @State private var status = ""
    var body: some View { Text(status) }
    var handler: QualiaReactionResultHandler {
// snippet.show
        let receive: QualiaReactionResultHandler = { result in
            switch result {
            case .success(let response):
                status = response.observation.dimensions.valence?.value.formatted() ?? ""
            case .failure(let error) where error is CancellationError:
                break
            case .failure:
                status = "Could not score this draft."
            }
        }
// snippet.hide
        return receive
    }
}
// snippet.show
