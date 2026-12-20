import Foundation
import QualiaCoreML

struct ReaderModels: QualiaModelSource {
    let installed: URL?
    let bundled: BundledQualiaModelSource

    func resolve() async throws -> QualiaResolvedModel {
        try Task.checkCancellation()
        if let installed {
            return QualiaResolvedModel(directory: installed, sourceKind: .file)
        }
        return try await bundled.resolve()
    }
}
