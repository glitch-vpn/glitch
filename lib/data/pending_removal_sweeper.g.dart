// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_removal_sweeper.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Runs `ConfigRepository.dropPendingRemovals` when a session ends, and when one
/// has taken another's place, which the status shows as connected, connecting
/// and connected again. At launch it settles a session whose end nothing saw.
/// Watched from the composition root; nothing else reads it.

@ProviderFor(pendingRemovalSweeper)
final pendingRemovalSweeperProvider = PendingRemovalSweeperProvider._();

/// Runs `ConfigRepository.dropPendingRemovals` when a session ends, and when one
/// has taken another's place, which the status shows as connected, connecting
/// and connected again. At launch it settles a session whose end nothing saw.
/// Watched from the composition root; nothing else reads it.

final class PendingRemovalSweeperProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Runs `ConfigRepository.dropPendingRemovals` when a session ends, and when one
  /// has taken another's place, which the status shows as connected, connecting
  /// and connected again. At launch it settles a session whose end nothing saw.
  /// Watched from the composition root; nothing else reads it.
  PendingRemovalSweeperProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingRemovalSweeperProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingRemovalSweeperHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return pendingRemovalSweeper(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$pendingRemovalSweeperHash() =>
    r'2900fbc1c7097482a1c302835185b213353449b9';

/// Geo downloads outlive the rules that named them: a provider taking its
/// profile back, or a user editing a URL, leaves tens of megabytes on disk that
/// nothing points at. Swept once on the way up, so a withdrawal that landed in
/// the background does not keep its file until the next connect. The rules on the
/// files the app carries are judged again on the way.

@ProviderFor(geoSourceSweeper)
final geoSourceSweeperProvider = GeoSourceSweeperProvider._();

/// Geo downloads outlive the rules that named them: a provider taking its
/// profile back, or a user editing a URL, leaves tens of megabytes on disk that
/// nothing points at. Swept once on the way up, so a withdrawal that landed in
/// the background does not keep its file until the next connect. The rules on the
/// files the app carries are judged again on the way.

final class GeoSourceSweeperProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Geo downloads outlive the rules that named them: a provider taking its
  /// profile back, or a user editing a URL, leaves tens of megabytes on disk that
  /// nothing points at. Swept once on the way up, so a withdrawal that landed in
  /// the background does not keep its file until the next connect. The rules on the
  /// files the app carries are judged again on the way.
  GeoSourceSweeperProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geoSourceSweeperProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geoSourceSweeperHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return geoSourceSweeper(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$geoSourceSweeperHash() => r'1748fc7b591224bed4dd77d037da2646cf3da848';
