// snippet.hide
import QualiaKit

func predictionTimes(
    _ events: [QualiaDiagnosticEvent], identifier: String, version: String
) -> [Duration] {
// snippet.show
    let model = QualiaDiagnosticIdentity(identifier: identifier, version: version)
    let revision = QualiaDiagnosticFingerprint(metadata: version)
    let durations = events.compactMap { event -> Duration? in
        guard case let .model(.predicted, id, _, duration, _, _) = event,
              id.identifier == model.identifier, id.version == revision else { return nil }
        return duration
    }
// snippet.hide
    return durations
}
// snippet.show
