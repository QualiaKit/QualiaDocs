import QualiaCoreML

func architectureName(_ model: QualiaModelManifest.Model) -> String? {
    guard let metadata = model.architectureFamily.value,
          case let .object(fields) = metadata,
          case let .string(family)? = fields["family"] else { return nil }
    return family
}
