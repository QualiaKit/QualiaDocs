import Qualia

func lanternTone() async -> (SenseEmotion, Double) {
    let provider: any SentimentProvider = NLTaggerProvider()
    let options = QualiaConfiguration(
        autoPlayHaptics: false, intenseKeywords: [], mysteriousKeywords: ["lantern"]
    )
    let client = QualiaClient(provider: provider, config: options)
    return await client.analyze("The lantern went out")
}
