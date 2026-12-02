// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exit_country_learning.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Stores the exit's country, as the core's echo names it, on the saved server
/// carrying the session whenever its own link names no country. Watched from the
/// composition root; nothing else reads it.
///
/// Only an echo answer triggers it: after a balancer re-pick the live node is
/// the new pick while the answer held is still the previous pick's, until the
/// core's echo for the new pick arrives. A later answer replaces an earlier
/// country, so one that moves is followed; an answer naming none keeps it.

@ProviderFor(exitCountryLearning)
final exitCountryLearningProvider = ExitCountryLearningProvider._();

/// Stores the exit's country, as the core's echo names it, on the saved server
/// carrying the session whenever its own link names no country. Watched from the
/// composition root; nothing else reads it.
///
/// Only an echo answer triggers it: after a balancer re-pick the live node is
/// the new pick while the answer held is still the previous pick's, until the
/// core's echo for the new pick arrives. A later answer replaces an earlier
/// country, so one that moves is followed; an answer naming none keeps it.

final class ExitCountryLearningProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Stores the exit's country, as the core's echo names it, on the saved server
  /// carrying the session whenever its own link names no country. Watched from the
  /// composition root; nothing else reads it.
  ///
  /// Only an echo answer triggers it: after a balancer re-pick the live node is
  /// the new pick while the answer held is still the previous pick's, until the
  /// core's echo for the new pick arrives. A later answer replaces an earlier
  /// country, so one that moves is followed; an answer naming none keeps it.
  ExitCountryLearningProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exitCountryLearningProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exitCountryLearningHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return exitCountryLearning(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$exitCountryLearningHash() =>
    r'bc9d32ffb7c987795032a1365ba9c881127c24bb';
