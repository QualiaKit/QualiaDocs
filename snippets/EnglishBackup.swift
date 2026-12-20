import QualiaKit

func offlinePreview(primary: any QualiaAnalyzing) throws -> FallbackAnalyzer? {
    let backup = try FallbackAnalyzer(
        primary: primary,
        fallback: AppleSentimentAnalyzer(),
        causes: [.analyzerUnavailable]
    )
    return backup.capabilities.execution == .onDevice ? backup : nil
}
