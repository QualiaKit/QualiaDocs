// snippet.hide
import QualiaKit

func localDiagnostics(enabled: Bool) -> QualiaDiagnosticsConfiguration {
// snippet.show
    let diagnostics = QualiaDiagnosticsConfiguration(
        sink: enabled
            ? OSLogQualiaDiagnosticsSink()
            : NoOpQualiaDiagnosticsSink()
    )
// snippet.hide
    return diagnostics
}
// snippet.show
