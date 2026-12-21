// snippet.hide
import QualiaCoreML

func traceConfiguration() -> CoreMLAnalyzerConfiguration {
// snippet.show
    let configuration = CoreMLAnalyzerConfiguration(computeUnits: .cpuOnly) { event in
        switch event.stage {
        case .tokenized:
            if let dropped = event.truncatedTokenCount, dropped > 0 {
                print("Dropped \(dropped) tokens")
            }
        case .predicted:
            print("\(event.computeUnits.rawValue) took \(event.durationSeconds * 1000) ms")
        default:
            break
        }
    }
// snippet.hide
    return configuration
}
// snippet.show
