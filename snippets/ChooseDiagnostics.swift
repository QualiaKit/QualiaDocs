import QualiaKit

func localDiagnostics(enabled: Bool) -> QualiaDiagnosticsConfiguration {
    let sink: any QualiaDiagnosticsSink
    if enabled {
        sink = OSLogQualiaDiagnosticsSink()
    } else {
        sink = NoOpQualiaDiagnosticsSink()
    }
    return QualiaDiagnosticsConfiguration(sink: sink)
}
