import QualiaCoreML

func traceConfiguration(
    units: CoreMLAnalyzerConfiguration.ComputeUnits = .cpuOnly
) -> CoreMLAnalyzerConfiguration {
    CoreMLAnalyzerConfiguration(computeUnits: units) { event in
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
}
