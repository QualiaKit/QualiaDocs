// snippet.hide
import Foundation
import QualiaKit

func tapTrace(
    _ events: [QualiaDiagnosticEvent], session: UUID, generation: UInt64
) -> (plays: Int, skipped: [QualiaDiagnosticEvent.Suppression], dispatch: Duration?) {
// snippet.show
    var plays = 0
    var skipped = [QualiaDiagnosticEvent.Suppression]()
    var dispatch: Duration?
    for case let .correlated(id, number, event) in events
        where id == session && number == generation {
        switch event {
        case .command(.play, failure: nil): plays += 1
        case .suppressed(let reason): skipped.append(reason)
        case .timing(.dispatch, let duration): dispatch = duration
        default: break
        }
    }
// snippet.hide
    return (plays, skipped, dispatch)
}
// snippet.show
