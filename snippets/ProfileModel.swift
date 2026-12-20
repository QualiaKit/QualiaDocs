import QualiaKit

func predictionTimes(
    _ events: [QualiaDiagnosticEvent], identifier: String, version: String
) -> [Duration] {
    let model = QualiaDiagnosticIdentity(identifier: identifier, version: version)
    let revision = QualiaDiagnosticFingerprint(metadata: version)
    return events.compactMap { event in
        guard case let .model(.predicted, id, _, duration, _, _) = event,
              id.identifier == model.identifier, id.version == revision else { return nil }
        return duration
    }
}
