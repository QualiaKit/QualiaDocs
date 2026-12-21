// snippet.hide
import QualiaCoreML

func tokenInput(
    in manifest: QualiaModelManifest
) throws -> (name: String, tensor: QualiaModelManifest.Tensor) {
// snippet.show
    guard let roles = manifest.runtime?.inputRoles,
          let name = roles.first(where: { $0.value == "tokenIDs" })?.key,
          let tensor = manifest.inputs[name] else {
        throw CoreMLRuntimeError.unsupportedExecutionContract
    }
    let length = manifest.tokenizer.maxSequenceLength
    guard tensor.shape == [length] || tensor.shape == [1, length] else {
        throw CoreMLRuntimeError.incompatibleModel
    }
// snippet.hide
    return (name, tensor)
}
// snippet.show
