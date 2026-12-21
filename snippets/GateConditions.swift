// snippet.hide
import QualiaCoreML

func passesReleaseGate(in manifest: QualiaModelManifest) -> Bool {
// snippet.show
    let gate = manifest.runtimeRefactorGate
    let required = ["labelSemantics", "outputKind", "provenance", "tokenizerTrainingParity"]
    let unresolved = required.filter { gate.conditions[$0] != "resolved" }

    let gatePassed = gate.status == "open" && unresolved.isEmpty
// snippet.hide
    return gatePassed
}
// snippet.show
