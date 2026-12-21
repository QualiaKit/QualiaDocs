// snippet.hide
import Foundation
import QualiaCoreML

func requiredFiles(in data: Data) throws -> [String] {
// snippet.show
    let manifest = try QualiaModelManifest.decode(data)
    guard let runtime = manifest.runtime else {
        throw CoreMLRuntimeError.unsupportedExecutionContract
    }
    let asset = runtime.model
    var names = [manifest.tokenizer.vocabulary]
    if let origin = runtime.compiledFrom {
        names.append(origin.source.path)
    }
    if let files = asset.files {
        names += files.keys.map { "\(asset.path)/\($0)" }
    } else {
        names.append(asset.path)
    }
// snippet.hide
    return names.sorted()
}
// snippet.show
