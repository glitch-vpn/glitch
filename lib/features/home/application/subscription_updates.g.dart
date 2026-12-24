// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_updates.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The updates of stored subscriptions that a person asks for, and what those
/// let past the kill switch came to, by subscription. It is told until the next
/// try of that subscription, the app's own included.

@ProviderFor(SubscriptionUpdates)
final subscriptionUpdatesProvider = SubscriptionUpdatesProvider._();

/// The updates of stored subscriptions that a person asks for, and what those
/// let past the kill switch came to, by subscription. It is told until the next
/// try of that subscription, the app's own included.
final class SubscriptionUpdatesProvider
    extends $NotifierProvider<SubscriptionUpdates, Map<int, LetThroughUpdate>> {
  /// The updates of stored subscriptions that a person asks for, and what those
  /// let past the kill switch came to, by subscription. It is told until the next
  /// try of that subscription, the app's own included.
  SubscriptionUpdatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionUpdatesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionUpdatesHash();

  @$internal
  @override
  SubscriptionUpdates create() => SubscriptionUpdates();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<int, LetThroughUpdate> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<int, LetThroughUpdate>>(value),
    );
  }
}

String _$subscriptionUpdatesHash() =>
    r'103396db95e0bf4694def85386699961234bc472';

/// The updates of stored subscriptions that a person asks for, and what those
/// let past the kill switch came to, by subscription. It is told until the next
/// try of that subscription, the app's own included.

abstract class _$SubscriptionUpdates
    extends $Notifier<Map<int, LetThroughUpdate>> {
  Map<int, LetThroughUpdate> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<Map<int, LetThroughUpdate>, Map<int, LetThroughUpdate>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                Map<int, LetThroughUpdate>,
                Map<int, LetThroughUpdate>
              >,
              Map<int, LetThroughUpdate>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
