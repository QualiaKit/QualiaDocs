// snippet.hide
import QualiaCoreML
import QualiaKit

func signalInfo(
    for label: String, in manifest: QualiaModelManifest
) throws -> (key: QualiaSignal, meaning: String) {
// snippet.show
    guard let match = manifest.outputs.labels.first(where: { $0.name == label }),
          let key = match.productSignal,
          match.semanticMeaning.status == "verified",
          let meaning = match.semanticMeaning.value else {
        throw CoreMLRuntimeError.invalidSemanticMapping
    }
    let signal = try QualiaSignal(rawValue: key)
    let description = meaning.canonicalMeaning
// snippet.hide
    return (signal, description)
}
// snippet.show
