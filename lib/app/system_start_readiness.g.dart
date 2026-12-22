// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'system_start_readiness.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(systemStartReadiness)
final systemStartReadinessProvider = SystemStartReadinessProvider._();

final class SystemStartReadinessProvider
    extends
        $FunctionalProvider<
          AsyncValue<SystemStartReadiness>,
          SystemStartReadiness,
          FutureOr<SystemStartReadiness>
        >
    with
        $FutureModifier<SystemStartReadiness>,
        $FutureProvider<SystemStartReadiness> {
  SystemStartReadinessProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'systemStartReadinessProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$systemStartReadinessHash();

  @$internal
  @override
  $FutureProviderElement<SystemStartReadiness> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SystemStartReadiness> create(Ref ref) {
    return systemStartReadiness(ref);
  }
}

String _$systemStartReadinessHash() =>
    r'54b6f97b78bb3d68a5eefa5c067fec0b53f850c7';
