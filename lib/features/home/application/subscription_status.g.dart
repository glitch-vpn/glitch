// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_status.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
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
    r'bf3680c6309650dfe1dc1bdbc8ffb5420de5cbe1';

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
