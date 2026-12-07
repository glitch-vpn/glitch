// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_with_system.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(startWithSystemApply)
final startWithSystemApplyProvider = StartWithSystemApplyProvider._();

final class StartWithSystemApplyProvider
    extends
        $FunctionalProvider<
          Future<void> Function(bool enabled),
          Future<void> Function(bool enabled),
          Future<void> Function(bool enabled)
        >
    with $Provider<Future<void> Function(bool enabled)> {
  StartWithSystemApplyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'startWithSystemApplyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$startWithSystemApplyHash();

  @$internal
  @override
  $ProviderElement<Future<void> Function(bool enabled)> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<void> Function(bool enabled) create(Ref ref) {
    return startWithSystemApply(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function(bool enabled) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<void> Function(bool enabled)>(
        value,
      ),
    );
  }
}

String _$startWithSystemApplyHash() =>
    r'2260d632ce40c0eaa1ae42848762c274cbd23e97';

/// Applies the stored switch now, and again whenever it changes. Read at
/// every start so the receivers match the stored switch.

@ProviderFor(startWithSystemSync)
final startWithSystemSyncProvider = StartWithSystemSyncProvider._();

/// Applies the stored switch now, and again whenever it changes. Read at
/// every start so the receivers match the stored switch.

final class StartWithSystemSyncProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Applies the stored switch now, and again whenever it changes. Read at
  /// every start so the receivers match the stored switch.
  StartWithSystemSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'startWithSystemSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$startWithSystemSyncHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return startWithSystemSync(ref);
  }
}

String _$startWithSystemSyncHash() =>
    r'98a7f8beb64c507d7369b416554f44e38d1e7fbe';
