// snippet.hide
import Qualia

func lanternTone() async -> (SenseEmotion, Double) {
// snippet.show
    let provider = NLTaggerProvider()
    let options = QualiaConfiguration(
        autoPlayHaptics: false, intenseKeywords: [], mysteriousKeywords: ["lantern"]
    )
    let client = QualiaClient(provider: provider, config: options)
    let result = await client.analyze("The lantern went out")
// snippet.hide
    return result
}
// snippet.show
