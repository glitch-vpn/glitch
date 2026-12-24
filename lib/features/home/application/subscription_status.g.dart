// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_status.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The servers a connect on the choice would hand over, as the rule groups are
/// read against them. Null with nothing chosen, and for a pool that is not known
/// yet or that no engine carries.

@ProviderFor(choiceScope)
final choiceScopeProvider = ChoiceScopeProvider._();

/// The servers a connect on the choice would hand over, as the rule groups are
/// read against them. Null with nothing chosen, and for a pool that is not known
/// yet or that no engine carries.

final class ChoiceScopeProvider
    extends $FunctionalProvider<ServerScope?, ServerScope?, ServerScope?>
    with $Provider<ServerScope?> {
  /// The servers a connect on the choice would hand over, as the rule groups are
  /// read against them. Null with nothing chosen, and for a pool that is not known
  /// yet or that no engine carries.
  ChoiceScopeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'choiceScopeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$choiceScopeHash();

  @$internal
  @override
  $ProviderElement<ServerScope?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ServerScope? create(Ref ref) {
    return choiceScope(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ServerScope? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ServerScope?>(value),
    );
  }
}

String _$choiceScopeHash() => r'7ee6acb8ae277cc5165c661df5eea8503f86ff0c';

/// The subscription K4's bar speaks for: the one of the selection's provider,
/// which under Auto across every provider is the provider of the node a live
/// session is on. Before the core names a node, a pool of one provider speaks
/// for it where [beforeNodeIsNamed], as the desktop's bar does. Null draws no
/// bar: no selection, a provider without a subscription, or a pool whose node
/// is not named.

@ProviderFor(statusBarSubscription)
final statusBarSubscriptionProvider = StatusBarSubscriptionFamily._();

/// The subscription K4's bar speaks for: the one of the selection's provider,
/// which under Auto across every provider is the provider of the node a live
/// session is on. Before the core names a node, a pool of one provider speaks
/// for it where [beforeNodeIsNamed], as the desktop's bar does. Null draws no
/// bar: no selection, a provider without a subscription, or a pool whose node
/// is not named.

final class StatusBarSubscriptionProvider
    extends
        $FunctionalProvider<
          SubscriptionWithProvider?,
          SubscriptionWithProvider?,
          SubscriptionWithProvider?
        >
    with $Provider<SubscriptionWithProvider?> {
  /// The subscription K4's bar speaks for: the one of the selection's provider,
  /// which under Auto across every provider is the provider of the node a live
  /// session is on. Before the core names a node, a pool of one provider speaks
  /// for it where [beforeNodeIsNamed], as the desktop's bar does. Null draws no
  /// bar: no selection, a provider without a subscription, or a pool whose node
  /// is not named.
  StatusBarSubscriptionProvider._({
    required StatusBarSubscriptionFamily super.from,
    required bool super.argument,
  }) : super(
         retry: null,
         name: r'statusBarSubscriptionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$statusBarSubscriptionHash();

  @override
  String toString() {
    return r'statusBarSubscriptionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<SubscriptionWithProvider?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SubscriptionWithProvider? create(Ref ref) {
    final argument = this.argument as bool;
    return statusBarSubscription(ref, beforeNodeIsNamed: argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubscriptionWithProvider? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubscriptionWithProvider?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is StatusBarSubscriptionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$statusBarSubscriptionHash() =>
    r'59e4a7d11c4038110beaffd77760f909703011f7';

/// The subscription K4's bar speaks for: the one of the selection's provider,
/// which under Auto across every provider is the provider of the node a live
/// session is on. Before the core names a node, a pool of one provider speaks
/// for it where [beforeNodeIsNamed], as the desktop's bar does. Null draws no
/// bar: no selection, a provider without a subscription, or a pool whose node
/// is not named.

final class StatusBarSubscriptionFamily extends $Family
    with $FunctionalFamilyOverride<SubscriptionWithProvider?, bool> {
  StatusBarSubscriptionFamily._()
    : super(
        retry: null,
        name: r'statusBarSubscriptionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The subscription K4's bar speaks for: the one of the selection's provider,
  /// which under Auto across every provider is the provider of the node a live
  /// session is on. Before the core names a node, a pool of one provider speaks
  /// for it where [beforeNodeIsNamed], as the desktop's bar does. Null draws no
  /// bar: no selection, a provider without a subscription, or a pool whose node
  /// is not named.

  StatusBarSubscriptionProvider call({required bool beforeNodeIsNamed}) =>
      StatusBarSubscriptionProvider._(argument: beforeNodeIsNamed, from: this);

  @override
  String toString() => r'statusBarSubscriptionProvider';
}

/// The moment the bar's dates are counted from.

@ProviderFor(statusBarMoment)
final statusBarMomentProvider = StatusBarMomentProvider._();

/// The moment the bar's dates are counted from.

final class StatusBarMomentProvider
    extends $FunctionalProvider<DateTime, DateTime, DateTime>
    with $Provider<DateTime> {
  /// The moment the bar's dates are counted from.
  StatusBarMomentProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statusBarMomentProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statusBarMomentHash();

  @$internal
  @override
  $ProviderElement<DateTime> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DateTime create(Ref ref) {
    return statusBarMoment(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$statusBarMomentHash() => r'b81b61c76abcb43487f0df495c8a81f156d1bd4b';
