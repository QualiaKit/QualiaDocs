// snippet.hide
import QualiaKit

func lastLine() throws -> QualiaInput {
// snippet.show
    let history = try [
        QualiaContextFragment(id: QualiaInputID(rawValue: "a"), text: "It was late."),
        QualiaContextFragment(id: QualiaInputID(rawValue: "b"), text: "Who’s there?")
    ]
    let page = try QualiaInput(
        id: QualiaInputID(rawValue: "c"), text: "A key turned.", context: history
    )
    let bounds = try QualiaContextConfiguration(maximumFragments: 1, maximumCharacters: 48)
    let window = QualiaContextWindow(configuration: bounds)
    let trimmed = try window.window(page)
// snippet.hide
    return trimmed
}
// snippet.show
