// snippet.hide
import QualiaKit

func offlinePreview(primary: any QualiaAnalyzing) throws -> FallbackAnalyzer? {
// snippet.show
    let backup = try FallbackAnalyzer(
        primary: primary,
        fallback: AppleSentimentAnalyzer(),
        causes: [.analyzerUnavailable]
    )
    let runsLocally = backup.capabilities.execution == .onDevice
// snippet.hide
    return runsLocally ? backup : nil
}
// snippet.show
