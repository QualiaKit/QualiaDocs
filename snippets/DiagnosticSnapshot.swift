import QualiaKit
import QualiaTesting

func lifecycleReport() throws -> QualiaDecisionReport {
    let sink = try RecordingQualiaDiagnosticsSink(capacity: 8)
    let actions: [QualiaDiagnosticEvent.LifecycleEvent] = [.created, .reset]
    for action in actions {
        sink.emit(.lifecycle(action))
    }
    let entries: [RecordingQualiaDiagnosticsSink.Entry] = sink.drain()
    let events: [QualiaSessionDiagnostic] = entries.map(\.event)
    return try QualiaDecisionReport(events: events, maximumEvents: 1)
}
