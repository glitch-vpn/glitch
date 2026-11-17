// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_status.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The subscription K4's bar speaks for: the one of the selection's provider,
/// which under Auto across every provider is the provider of the node a live
/// session is on. Null draws no bar: no selection, a provider without a
/// subscription, or the pool before the core names a node.

@ProviderFor(statusBarSubscription)
final statusBarSubscriptionProvider = StatusBarSubscriptionProvider._();

/// The subscription K4's bar speaks for: the one of the selection's provider,
/// which under Auto across every provider is the provider of the node a live
/// session is on. Null draws no bar: no selection, a provider without a
/// subscription, or the pool before the core names a node.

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
  /// session is on. Null draws no bar: no selection, a provider without a
  /// subscription, or the pool before the core names a node.
  StatusBarSubscriptionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statusBarSubscriptionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statusBarSubscriptionHash();

  @$internal
  @override
  $ProviderElement<SubscriptionWithProvider?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SubscriptionWithProvider? create(Ref ref) {
    return statusBarSubscription(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubscriptionWithProvider? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubscriptionWithProvider?>(value),
    );
  }
}

String _$statusBarSubscriptionHash() =>
    r'2107038c056157cbc049f7f14b5760e16e940125';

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
