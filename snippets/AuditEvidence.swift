// snippet.hide
import QualiaCoreML

func missingEvidence(in manifest: QualiaModelManifest) -> [String] {
// snippet.show
    let required = ["source", "dataset", "domain", "classBalance", "trainingConfiguration"]
    let missing = required.filter { key in
        guard let record = manifest.provenance[key],
              record.status == "verified",
              let value = record.value,
              let reference = record.evidence, !reference.isEmpty else {
            return true
        }
        if case .null = value { return true }
        return false
    }
// snippet.hide
    return missing
}
// snippet.show
