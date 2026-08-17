// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_removal_sweeper.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Runs `ConfigRepository.dropPendingRemovals` on the live-to-ended edge of a
/// session. Watched from the composition root; nothing else reads it.

@ProviderFor(pendingRemovalSweeper)
final pendingRemovalSweeperProvider = PendingRemovalSweeperProvider._();

/// Runs `ConfigRepository.dropPendingRemovals` on the live-to-ended edge of a
/// session. Watched from the composition root; nothing else reads it.

final class PendingRemovalSweeperProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Runs `ConfigRepository.dropPendingRemovals` on the live-to-ended edge of a
  /// session. Watched from the composition root; nothing else reads it.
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
    r'4ff2d2f1a394894f259dd1e7f693fe0cc2f384b5';
