// snippet.hide
import QualiaCoreML

func contentBudget(_ tokenizer: QualiaModelManifest.Tokenizer) throws -> Int {
// snippet.show
    guard let layout = tokenizer.contextPairSupport.value,
          layout.mode == "singleText", layout.template == "[CLS] text [SEP]" else {
        throw CoreMLRuntimeError.unsupportedTemplate
    }
    guard let start = tokenizer.specialTokens["cls"],
          let end = tokenizer.specialTokens["sep"],
          start.id != end.id, tokenizer.maxSequenceLength >= 3 else {
        throw CoreMLRuntimeError.invalidVocabulary
    }
    let budget = tokenizer.maxSequenceLength - 2
// snippet.hide
    return budget
}
// snippet.show
