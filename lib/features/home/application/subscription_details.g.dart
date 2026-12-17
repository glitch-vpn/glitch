// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_details.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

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
    extends
        $FunctionalProvider<
          AsyncValue<VpnEngine>,
          VpnEngine,
          FutureOr<VpnEngine>
        >
    with $FutureModifier<VpnEngine>, $FutureProvider<VpnEngine> {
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
  $FutureProviderElement<VpnEngine> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<VpnEngine> create(Ref ref) {
    final argument = this.argument as int;
    return subscriptionPoolEngine(ref, argument);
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
    r'8682067b14cd7cc34098d2cc8a46fcda19e31823';

final class SubscriptionPoolEngineFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<VpnEngine>, int> {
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
    r'c7dffaa1920a30179c1b22ebef61b24dcfae7943';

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
