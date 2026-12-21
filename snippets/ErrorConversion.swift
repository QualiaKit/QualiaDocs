// snippet.hide
import QualiaKit
// snippet.show
struct MalformedPrediction: Error, QualiaErrorConvertible {
    var qualiaError: QualiaError {
        .invalidModelOutput(reason: .modelOutput)
    }
}
