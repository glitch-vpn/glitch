// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'held_routing_change.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Compares what the running session took of the routing with what a connect
/// would take now, and has [HeldRoutingNotice] say when they differ. It looks
/// after a routing write ([changed]), when a geo download ends and when a
/// session is confirmed. While a file for this session is coming it waits, so
/// a Reconnect can always do what the notice offers.

@ProviderFor(HeldRoutingChange)
final heldRoutingChangeProvider = HeldRoutingChangeProvider._();

/// Compares what the running session took of the routing with what a connect
/// would take now, and has [HeldRoutingNotice] say when they differ. It looks
/// after a routing write ([changed]), when a geo download ends and when a
/// session is confirmed. While a file for this session is coming it waits, so
/// a Reconnect can always do what the notice offers.
final class HeldRoutingChangeProvider
    extends $NotifierProvider<HeldRoutingChange, void> {
  /// Compares what the running session took of the routing with what a connect
  /// would take now, and has [HeldRoutingNotice] say when they differ. It looks
  /// after a routing write ([changed]), when a geo download ends and when a
  /// session is confirmed. While a file for this session is coming it waits, so
  /// a Reconnect can always do what the notice offers.
  HeldRoutingChangeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'heldRoutingChangeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$heldRoutingChangeHash();

  @$internal
  @override
  HeldRoutingChange create() => HeldRoutingChange();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$heldRoutingChangeHash() => r'4569daa0e325ba07a34afb34797e5b202d761097';

/// Compares what the running session took of the routing with what a connect
/// would take now, and has [HeldRoutingNotice] say when they differ. It looks
/// after a routing write ([changed]), when a geo download ends and when a
/// session is confirmed. While a file for this session is coming it waits, so
/// a Reconnect can always do what the notice offers.

abstract class _$HeldRoutingChange extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
