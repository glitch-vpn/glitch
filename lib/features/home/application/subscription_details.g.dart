// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_details.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Follows the subscription for as long as a screen has it open, including
/// joins that happen while the store is still publishing the previous one.

@ProviderFor(OpenSubscription)
final openSubscriptionProvider = OpenSubscriptionFamily._();

/// Follows the subscription for as long as a screen has it open, including
/// joins that happen while the store is still publishing the previous one.
final class OpenSubscriptionProvider
    extends $NotifierProvider<OpenSubscription, SubscriptionWithProvider?> {
  /// Follows the subscription for as long as a screen has it open, including
  /// joins that happen while the store is still publishing the previous one.
  OpenSubscriptionProvider._({
    required OpenSubscriptionFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'openSubscriptionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$openSubscriptionHash();

  @override
  String toString() {
    return r'openSubscriptionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  OpenSubscription create() => OpenSubscription();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubscriptionWithProvider? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubscriptionWithProvider?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is OpenSubscriptionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$openSubscriptionHash() => r'ced664f05c1fd1ae18bef2760dda47113e009d18';

/// Follows the subscription for as long as a screen has it open, including
/// joins that happen while the store is still publishing the previous one.

final class OpenSubscriptionFamily extends $Family
    with
        $ClassFamilyOverride<
          OpenSubscription,
          SubscriptionWithProvider?,
          SubscriptionWithProvider?,
          SubscriptionWithProvider?,
          int
        > {
  OpenSubscriptionFamily._()
    : super(
        retry: null,
        name: r'openSubscriptionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Follows the subscription for as long as a screen has it open, including
  /// joins that happen while the store is still publishing the previous one.

  OpenSubscriptionProvider call(int providerId) =>
      OpenSubscriptionProvider._(argument: providerId, from: this);

  @override
  String toString() => r'openSubscriptionProvider';
}

/// Follows the subscription for as long as a screen has it open, including
/// joins that happen while the store is still publishing the previous one.

abstract class _$OpenSubscription extends $Notifier<SubscriptionWithProvider?> {
  late final _$args = ref.$arg as int;
  int get providerId => _$args;

  SubscriptionWithProvider? build(int providerId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<SubscriptionWithProvider?, SubscriptionWithProvider?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SubscriptionWithProvider?, SubscriptionWithProvider?>,
              SubscriptionWithProvider?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

@ProviderFor(ruleGroups)
final ruleGroupsProvider = RuleGroupsProvider._();

final class RuleGroupsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RuleGroupWithRules>>,
          List<RuleGroupWithRules>,
          Stream<List<RuleGroupWithRules>>
        >
    with
        $FutureModifier<List<RuleGroupWithRules>>,
        $StreamProvider<List<RuleGroupWithRules>> {
  RuleGroupsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ruleGroupsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ruleGroupsHash();

  @$internal
  @override
  $StreamProviderElement<List<RuleGroupWithRules>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RuleGroupWithRules>> create(Ref ref) {
    return ruleGroups(ref);
  }
}

String _$ruleGroupsHash() => r'76935b1a2f373add462979d66a94ae1902b84193';

@ProviderFor(subscriptionPoolEngine)
final subscriptionPoolEngineProvider = SubscriptionPoolEngineFamily._();

final class SubscriptionPoolEngineProvider
    extends $FunctionalProvider<VpnEngine, VpnEngine, VpnEngine>
    with $Provider<VpnEngine> {
  SubscriptionPoolEngineProvider._({
    required SubscriptionPoolEngineFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'subscriptionPoolEngineProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$subscriptionPoolEngineHash();

  @override
  String toString() {
    return r'subscriptionPoolEngineProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<VpnEngine> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VpnEngine create(Ref ref) {
    final argument = this.argument as int;
    return subscriptionPoolEngine(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VpnEngine value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VpnEngine>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SubscriptionPoolEngineProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$subscriptionPoolEngineHash() =>
    r'e84c400830feeb7fcf47b9dd107efaafa7bf5e00';

final class SubscriptionPoolEngineFamily extends $Family
    with $FunctionalFamilyOverride<VpnEngine, int> {
  SubscriptionPoolEngineFamily._()
    : super(
        retry: null,
        name: r'subscriptionPoolEngineProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SubscriptionPoolEngineProvider call(int providerId) =>
      SubscriptionPoolEngineProvider._(argument: providerId, from: this);

  @override
  String toString() => r'subscriptionPoolEngineProvider';
}

/// Null while any of the stores is loading, and for a provider with no
/// subscription.

@ProviderFor(subscriptionDetails)
final subscriptionDetailsProvider = SubscriptionDetailsFamily._();

/// Null while any of the stores is loading, and for a provider with no
/// subscription.

final class SubscriptionDetailsProvider
    extends
        $FunctionalProvider<
          SubscriptionDetails?,
          SubscriptionDetails?,
          SubscriptionDetails?
        >
    with $Provider<SubscriptionDetails?> {
  /// Null while any of the stores is loading, and for a provider with no
  /// subscription.
  SubscriptionDetailsProvider._({
    required SubscriptionDetailsFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'subscriptionDetailsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$subscriptionDetailsHash();

  @override
  String toString() {
    return r'subscriptionDetailsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<SubscriptionDetails?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SubscriptionDetails? create(Ref ref) {
    final argument = this.argument as int;
    return subscriptionDetails(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubscriptionDetails? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubscriptionDetails?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SubscriptionDetailsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$subscriptionDetailsHash() =>
    r'cfdc11b5fbb418e7d2b24db48c76bfa46ffbede7';

/// Null while any of the stores is loading, and for a provider with no
/// subscription.

final class SubscriptionDetailsFamily extends $Family
    with $FunctionalFamilyOverride<SubscriptionDetails?, int> {
  SubscriptionDetailsFamily._()
    : super(
        retry: null,
        name: r'subscriptionDetailsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Null while any of the stores is loading, and for a provider with no
  /// subscription.

  SubscriptionDetailsProvider call(int providerId) =>
      SubscriptionDetailsProvider._(argument: providerId, from: this);

  @override
  String toString() => r'subscriptionDetailsProvider';
}
