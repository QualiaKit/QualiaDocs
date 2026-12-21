// snippet.hide
import Foundation
import QualiaCoreML

func modelStatus(in folder: URL) async throws -> String {
// snippet.show
    let source = FileQualiaModelSource(directory: folder)
    do {
        let model = try await CoreMLQualiaAnalyzer(source: source)
        return "Ready for \(model.capabilities.languages.count) languages"
    } catch CoreMLRuntimeError.missingAsset {
        return "Check manifest.json, model.mlmodel and vocab.txt in the model folder."
    } catch CoreMLRuntimeError.checksumMismatch {
        return "Reinstall the model and vocabulary from the same release as the manifest."
    }
// snippet.hide
}
// snippet.show
