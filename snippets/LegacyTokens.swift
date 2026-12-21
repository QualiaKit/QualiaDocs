// snippet.hide
import Foundation
import QualiaBert

func inspectTokens(text: String, vocabulary: URL, model: URL) throws -> (used: Int, score: Double) {
// snippet.show
    let tokenizer = try BertTokenizer(vocabURL: vocabulary, maxSequenceLength: 128)
    let tokens = tokenizer.tokenize(text: text)
    let predictor = try BertModelWrapper(modelURL: model)
    let score = try predictor.predictSentiment(
        inputIds: tokens.inputIds, attentionMask: tokens.attentionMask
    )
// snippet.hide
    return (tokens.attentionMask.reduce(0, +), score)
}
// snippet.show
