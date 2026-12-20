import Foundation
import QualiaCoreML
import QualiaKit
import QualiaTesting

@main
struct ReferenceSmokeTests {
    @MainActor
    static func main() async throws {
        checkReaderCues()
        let session = try await previewSession()
        let muted = try await muteReader(session)
        precondition(muted.lifecycle == .active)
        try await session.suspend()
        let missingID = try await missingFixtureID()
        precondition(missingID?.rawValue == "next-line")
        let history = try lastLine()
        precondition(history.context.map(\.id.rawValue) == ["b"])
        let scene = try doorSlam()
        precondition(scene.current.revision == 1)
        let report = try lifecycleReport()
        precondition(report.omittedEventCount == 1)
        let deadline = try await debounceDeadline()
        precondition(deadline == .milliseconds(350))
        let late = try await lateAnswer()
        precondition(late.dimensions.valence?.value == 0.8)
        let failure = try failedAttempt()
        precondition(failure?.result == .failure(.playerStartFailed))
        let suppressed = try await resetWhileInactive()
        precondition(suppressed)
        let strong = try await recordedTaps()
        let mild = try await recordedTaps(valence: 0.55)
        precondition(strong == 1 && mild == 0)
        let tone = await lanternTone()
        precondition(tone.0 == .mysterious && tone.1 == 0.7)
        precondition(verifyLegacyLoop())
        let owner = try HapticOwnerID(rawValue: "reader")
        let renderer = RecordingHapticRenderer()
        try renderer.prepare()
        try updateBeat(on: renderer, owner: owner, remaining: .seconds(3))
        try updateBeat(on: renderer, owner: owner, bpm: 80, remaining: .seconds(2))
        try updateBeat(on: renderer, owner: owner, remaining: .zero)
        precondition(renderer.commands.count == 3 && renderer.activeEffects.isEmpty)
        let sink = try RecordingQualiaDiagnosticsSink()
        do {
            _ = try checkConfidence(sink: sink)
            preconditionFailure("Accepted language confidence below the threshold")
        } catch QualiaError.languageUndetermined {
            precondition(sink.entries.count == 1)
        }
        try await checkFixture(URL(fileURLWithPath: CommandLine.arguments[1]))
        print("Verified context, scene, diagnostics, cancellation, haptic commands, legacy and Core ML examples")
    }

    static func checkFixture(_ source: URL) async throws {
        let files = FileManager.default
        let folder = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try files.copyItem(at: source, to: folder)
        defer { try? files.removeItem(at: folder) }
        let data = try Data(contentsOf: folder.appendingPathComponent("manifest.json"))
        let manifest = try QualiaModelManifest.decode(data)
        let inventory = try requiredFiles(in: data)
        precondition(inventory == ["model.mlmodel", "vocab.txt"])
        precondition(missingEvidence(in: manifest).isEmpty)
        let mapping = try signalInfo(for: "LABEL_0", in: manifest)
        precondition(mapping.key.rawValue == "com.qualiakit.fixture.component0")
        let budget = try contentBudget(manifest.tokenizer)
        let input = try tokenInput(in: manifest)
        precondition(budget == 6 && input.name == "pieces")
        let score = try await quietScore(in: folder)
        precondition(abs(score - 0.5127499) < 0.000001)
        let vocabulary = folder.appendingPathComponent("vocab.txt")
        try files.removeItem(at: vocabulary)
        let missing = try await modelStatus(in: folder)
        precondition(missing.hasPrefix("Check"))
        try Data("wrong release".utf8).write(to: vocabulary)
        let mismatch = try await modelStatus(in: folder)
        precondition(mismatch.hasPrefix("Reinstall"))
        print("Core ML fixture returned \(score). Missing and mismatched vocabularies took distinct paths.")
    }
}
