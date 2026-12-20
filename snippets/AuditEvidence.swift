import QualiaCoreML

func missingEvidence(in manifest: QualiaModelManifest) -> [String] {
    let gate = manifest.runtimeRefactorGate
    var missing: [String] = gate.status == "open" ? [] : ["gate"]
    for key in ["labelSemantics", "outputKind", "provenance", "tokenizerTrainingParity"]
        where gate.conditions[key] != "resolved" {
        missing.append(key)
    }
    for key in ["source", "dataset", "domain", "classBalance", "trainingConfiguration"] {
        guard let item = manifest.provenance[key],
              item.status == "verified", let value = item.value,
              let reference = item.evidence, !reference.isEmpty else {
            missing.append(key)
            continue
        }
        if case .null = value { missing.append(key) }
    }
    return missing
}
