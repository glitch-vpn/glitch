import '../../data/repositories/repository_failure.dart';
import '../../data/sources/parse_failure.dart';
import '../../i18n/translations.g.dart';

extension ParseFailureText on ParseFailure {
  String localized(Translations t) => switch (this) {
    UnsupportedScheme(:final scheme) when scheme.isEmpty =>
      t.configImport.notAConfigLink,
    UnsupportedScheme(:final scheme) => t.configImport.unsupportedScheme(
      scheme: scheme,
    ),
    MalformedLink() => t.configImport.malformedLink,
    MissingEndpoint() => t.configImport.missingEndpoint,
  };
}

extension RepositoryFailureText on RepositoryFailure {
  String localized(Translations t) => switch (this) {
    ProviderIsPermanent(:final name) => t.providerGroup.permanent(name: name),
    ProviderNameEmpty() => t.providerGroup.nameEmpty,
    ProviderMissing() => t.providerGroup.missing,
  };
}
