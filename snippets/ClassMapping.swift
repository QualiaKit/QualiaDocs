import QualiaCoreML
import QualiaKit

func signalInfo(
    for label: String, in manifest: QualiaModelManifest
) throws -> (key: QualiaSignal, meaning: String) {
    let output: QualiaModelManifest.Output = manifest.outputs
    guard let match = output.labels.first(where: { $0.name == label }),
          let key = match.productSignal,
          match.semanticMeaning.status == "verified",
          let meaning = match.semanticMeaning.value else {
        throw CoreMLRuntimeError.invalidSemanticMapping
    }
    return (try QualiaSignal(rawValue: key), meaning.canonicalMeaning)
}
