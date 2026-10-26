// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routing_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The rule kinds the editor offers on the running platform. The mapping lives
/// in the data layer ([offerableRuleKinds]); the screen watches this and never
/// looks at the platform itself.

@ProviderFor(offerableKinds)
final offerableKindsProvider = OfferableKindsProvider._();

/// The rule kinds the editor offers on the running platform. The mapping lives
/// in the data layer ([offerableRuleKinds]); the screen watches this and never
/// looks at the platform itself.

final class OfferableKindsProvider
    extends $FunctionalProvider<List<RuleKind>, List<RuleKind>, List<RuleKind>>
    with $Provider<List<RuleKind>> {
  /// The rule kinds the editor offers on the running platform. The mapping lives
  /// in the data layer ([offerableRuleKinds]); the screen watches this and never
  /// looks at the platform itself.
  OfferableKindsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'offerableKindsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$offerableKindsHash();

  @$internal
  @override
  $ProviderElement<List<RuleKind>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<RuleKind> create(Ref ref) {
    return offerableKinds(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<RuleKind> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<RuleKind>>(value),
    );
  }
}

String _$offerableKindsHash() => r'4765ebf049b2eb980473ac6fc3ce66fa53e2d88e';

/// Watches the rule groups and joins each to its geo verdict, then exposes the
/// two group-level mutations this screen drives. Catch-all and the override
/// switch are preferences, not rules, so they are read from [preferencesProvider]
/// and written through [settingsRepositoryProvider] by the screen directly.

@ProviderFor(RoutingController)
final routingControllerProvider = RoutingControllerProvider._();

/// Watches the rule groups and joins each to its geo verdict, then exposes the
/// two group-level mutations this screen drives. Catch-all and the override
/// switch are preferences, not rules, so they are read from [preferencesProvider]
/// and written through [settingsRepositoryProvider] by the screen directly.
final class RoutingControllerProvider
    extends $StreamNotifierProvider<RoutingController, RoutingState> {
  /// Watches the rule groups and joins each to its geo verdict, then exposes the
  /// two group-level mutations this screen drives. Catch-all and the override
  /// switch are preferences, not rules, so they are read from [preferencesProvider]
  /// and written through [settingsRepositoryProvider] by the screen directly.
  RoutingControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routingControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routingControllerHash();

  @$internal
  @override
  RoutingController create() => RoutingController();
}

String _$routingControllerHash() => r'1c48e7bf0195743401504cc0a67823bc85e8bceb';

/// Watches the rule groups and joins each to its geo verdict, then exposes the
/// two group-level mutations this screen drives. Catch-all and the override
/// switch are preferences, not rules, so they are read from [preferencesProvider]
/// and written through [settingsRepositoryProvider] by the screen directly.

abstract class _$RoutingController extends $StreamNotifier<RoutingState> {
  Stream<RoutingState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<RoutingState>, RoutingState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<RoutingState>, RoutingState>,
              AsyncValue<RoutingState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
