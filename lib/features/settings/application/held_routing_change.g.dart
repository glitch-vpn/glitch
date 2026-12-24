// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'held_routing_change.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// How long the store has to rest after a write before the app reconnects for
/// it, so that several changes cost one reconnect.

@ProviderFor(changesRest)
final changesRestProvider = ChangesRestProvider._();

/// How long the store has to rest after a write before the app reconnects for
/// it, so that several changes cost one reconnect.

final class ChangesRestProvider
    extends $FunctionalProvider<Duration, Duration, Duration>
    with $Provider<Duration> {
  /// How long the store has to rest after a write before the app reconnects for
  /// it, so that several changes cost one reconnect.
  ChangesRestProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changesRestProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changesRestHash();

  @$internal
  @override
  $ProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Duration create(Ref ref) {
    return changesRest(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Duration value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Duration>(value),
    );
  }
}

String _$changesRestHash() => r'a66cb6d2fae84fcc8f03c4718042336f96187660';

/// Compares what the running session took of the routing, the settings and its
/// servers with what a connect would take now, and reconnects by itself where
/// they differ. It looks once the store has rested after a write, whoever made
/// it, when a geo download ends and when a session is confirmed. While a file
/// for this session is coming or the hand is at work ([HeldRoutingHost]) it
/// waits, [changeHeldAtMost] at the longest.
///
/// Where all that differs is geo files the session waited for
/// ([SessionRouting.awaited]), the session is first changed in place
/// ([geoFilesReconnectProvider]).
///
/// A difference that came by itself, a mended geo file or an update of a
/// subscription, never costs the session a geo rule that is in force: it is then
/// left for the next connect, or for another file. One the person made goes
/// through, and the rules it is without say so.
///
/// Its state is the one answer to whether what the settings show is in force.

@ProviderFor(HeldRoutingChange)
final heldRoutingChangeProvider = HeldRoutingChangeProvider._();

/// Compares what the running session took of the routing, the settings and its
/// servers with what a connect would take now, and reconnects by itself where
/// they differ. It looks once the store has rested after a write, whoever made
/// it, when a geo download ends and when a session is confirmed. While a file
/// for this session is coming or the hand is at work ([HeldRoutingHost]) it
/// waits, [changeHeldAtMost] at the longest.
///
/// Where all that differs is geo files the session waited for
/// ([SessionRouting.awaited]), the session is first changed in place
/// ([geoFilesReconnectProvider]).
///
/// A difference that came by itself, a mended geo file or an update of a
/// subscription, never costs the session a geo rule that is in force: it is then
/// left for the next connect, or for another file. One the person made goes
/// through, and the rules it is without say so.
///
/// Its state is the one answer to whether what the settings show is in force.
final class HeldRoutingChangeProvider
    extends $NotifierProvider<HeldRoutingChange, ChangeStanding> {
  /// Compares what the running session took of the routing, the settings and its
  /// servers with what a connect would take now, and reconnects by itself where
  /// they differ. It looks once the store has rested after a write, whoever made
  /// it, when a geo download ends and when a session is confirmed. While a file
  /// for this session is coming or the hand is at work ([HeldRoutingHost]) it
  /// waits, [changeHeldAtMost] at the longest.
  ///
  /// Where all that differs is geo files the session waited for
  /// ([SessionRouting.awaited]), the session is first changed in place
  /// ([geoFilesReconnectProvider]).
  ///
  /// A difference that came by itself, a mended geo file or an update of a
  /// subscription, never costs the session a geo rule that is in force: it is then
  /// left for the next connect, or for another file. One the person made goes
  /// through, and the rules it is without say so.
  ///
  /// Its state is the one answer to whether what the settings show is in force.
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
  Override overrideWithValue(ChangeStanding value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangeStanding>(value),
    );
  }
}

String _$heldRoutingChangeHash() => r'fb6c21eecd29862491fb3376e21e16a62676f5cd';

/// Compares what the running session took of the routing, the settings and its
/// servers with what a connect would take now, and reconnects by itself where
/// they differ. It looks once the store has rested after a write, whoever made
/// it, when a geo download ends and when a session is confirmed. While a file
/// for this session is coming or the hand is at work ([HeldRoutingHost]) it
/// waits, [changeHeldAtMost] at the longest.
///
/// Where all that differs is geo files the session waited for
/// ([SessionRouting.awaited]), the session is first changed in place
/// ([geoFilesReconnectProvider]).
///
/// A difference that came by itself, a mended geo file or an update of a
/// subscription, never costs the session a geo rule that is in force: it is then
/// left for the next connect, or for another file. One the person made goes
/// through, and the rules it is without say so.
///
/// Its state is the one answer to whether what the settings show is in force.

abstract class _$HeldRoutingChange extends $Notifier<ChangeStanding> {
  ChangeStanding build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ChangeStanding, ChangeStanding>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ChangeStanding, ChangeStanding>,
              ChangeStanding,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
