// snippet.hide
import QualiaCoreML

func architectureName(_ model: QualiaModelManifest.Model) -> String? {
// snippet.show
    guard let metadata = model.architectureFamily.value,
          case let .object(fields) = metadata,
          case let .string(family)? = fields["family"] else {
        return nil
    }
    return family
// snippet.hide
}
// snippet.show
