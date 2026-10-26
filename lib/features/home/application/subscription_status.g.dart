// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_status.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(statusBarSubscription)
final statusBarSubscriptionProvider = StatusBarSubscriptionProvider._();

final class StatusBarSubscriptionProvider
    extends
        $FunctionalProvider<
          SubscriptionWithProvider?,
          SubscriptionWithProvider?,
          SubscriptionWithProvider?
        >
    with $Provider<SubscriptionWithProvider?> {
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
    r'0dc427ec47506bea18391ce08c1b6da1ba683792';

/// The moment the bar's dates are counted from. The widgets read no clock, and a
/// test overrides this one.

@ProviderFor(statusBarMoment)
final statusBarMomentProvider = StatusBarMomentProvider._();

/// The moment the bar's dates are counted from. The widgets read no clock, and a
/// test overrides this one.

final class StatusBarMomentProvider
    extends $FunctionalProvider<DateTime, DateTime, DateTime>
    with $Provider<DateTime> {
  /// The moment the bar's dates are counted from. The widgets read no clock, and a
  /// test overrides this one.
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

String _$statusBarMomentHash() => r'cab073d3b671ce58cc4b83374b57e0c48f2f05b3';
