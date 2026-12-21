// snippet.hide
import QualiaKit
import QualiaTesting

func lifecycleReport() throws -> QualiaDecisionReport {
// snippet.show
    let sink = try RecordingQualiaDiagnosticsSink(capacity: 8)
    sink.emit(.lifecycle(.created))
    sink.emit(.lifecycle(.reset))

    let events = sink.drain().map(\.event)
    let report = try QualiaDecisionReport(events: events, maximumEvents: 1)
    assert(report.omittedEventCount == 1)
// snippet.hide
    return report
}
// snippet.show
