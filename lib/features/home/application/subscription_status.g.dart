// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_status.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The id of the provider whose servers alone make the pool of the choice; null where the
/// choice is no pool across providers, or its pool holds several providers'
/// servers. The pool is the one a connect would hand over.

@ProviderFor(soleProviderOfPool)
final soleProviderOfPoolProvider = SoleProviderOfPoolProvider._();

/// The id of the provider whose servers alone make the pool of the choice; null where the
/// choice is no pool across providers, or its pool holds several providers'
/// servers. The pool is the one a connect would hand over.

final class SoleProviderOfPoolProvider
    extends $FunctionalProvider<int?, int?, int?>
    with $Provider<int?> {
  /// The id of the provider whose servers alone make the pool of the choice; null where the
  /// choice is no pool across providers, or its pool holds several providers'
  /// servers. The pool is the one a connect would hand over.
  SoleProviderOfPoolProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'soleProviderOfPoolProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$soleProviderOfPoolHash();

  @$internal
  @override
  $ProviderElement<int?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int? create(Ref ref) {
    return soleProviderOfPool(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$soleProviderOfPoolHash() =>
    r'455bb22e012876d59c848e653a15d4cc69db959b';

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
    r'7acc4c6042a05a89e0a0058de0d7920b304f90d7';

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
