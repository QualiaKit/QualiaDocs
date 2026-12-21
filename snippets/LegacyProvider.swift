// snippet.hide
import Foundation
import NaturalLanguage
import Qualia
import QualiaBert

func compareDrafts(vocabulary: URL, model: URL) async throws -> (Double, Double) {
// snippet.show
    let provider = try BertProvider(vocabURL: vocabulary, modelURL: model)
    let russian = try await provider.analyzeSentiment(
        "Как хорошо, что ты здесь!", language: .russian
    )
    let english = try await provider.analyzeSentiment(
        "I’m glad you’re here!", language: .english
    )
// snippet.hide
    return (russian, english)
}
// snippet.show
