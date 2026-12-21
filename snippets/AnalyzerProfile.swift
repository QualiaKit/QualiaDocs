// snippet.hide
import QualiaKit

func reviewCapabilities() throws -> QualiaAnalyzerCapabilities {
// snippet.show
    let english = try QualiaLanguage(rawValue: "en")
    let capabilities = QualiaAnalyzerCapabilities(
        languages: [english],
        dimensions: [.valence],
        signals: [],
        acceptsContext: false,
        execution: .onDevice
    )
// snippet.hide
    return capabilities
}
// snippet.show
