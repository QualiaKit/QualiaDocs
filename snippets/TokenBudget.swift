import QualiaCoreML

func contentBudget(_ tokenizer: QualiaModelManifest.Tokenizer) throws -> Int {
    guard let layout = tokenizer.contextPairSupport.value,
          layout.mode == "singleText", layout.template == "[CLS] text [SEP]" else {
        throw CoreMLRuntimeError.unsupportedTemplate
    }
    guard let start = tokenizer.specialTokens["cls"],
          let end = tokenizer.specialTokens["sep"],
          start.id != end.id, tokenizer.maxSequenceLength >= 3 else {
        throw CoreMLRuntimeError.invalidVocabulary
    }
    return tokenizer.maxSequenceLength - 2
}
