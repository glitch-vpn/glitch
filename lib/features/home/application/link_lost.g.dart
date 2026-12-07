// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'link_lost.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the session is connected and the core reports its link down: the
/// core is resetting its server connections to bring it back, and Home with
/// Play says «Reconnecting». The core's stats carry the link's level every
/// second (`VpnStats.linkUp`, null until its first conclusive probe, which
/// reads Connected). A link that reads down is lost whether or not it was ever
/// up, so a server that never answers reads Reconnecting while the tunnel
/// holds.
///
/// Only stats that arrive after the session was connected count: the last
/// report of an earlier session says nothing of this one.

@ProviderFor(LinkLost)
final linkLostProvider = LinkLostProvider._();

/// Whether the session is connected and the core reports its link down: the
/// core is resetting its server connections to bring it back, and Home with
/// Play says «Reconnecting». The core's stats carry the link's level every
/// second (`VpnStats.linkUp`, null until its first conclusive probe, which
/// reads Connected). A link that reads down is lost whether or not it was ever
/// up, so a server that never answers reads Reconnecting while the tunnel
/// holds.
///
/// Only stats that arrive after the session was connected count: the last
/// report of an earlier session says nothing of this one.
final class LinkLostProvider extends $NotifierProvider<LinkLost, bool> {
  /// Whether the session is connected and the core reports its link down: the
  /// core is resetting its server connections to bring it back, and Home with
  /// Play says «Reconnecting». The core's stats carry the link's level every
  /// second (`VpnStats.linkUp`, null until its first conclusive probe, which
  /// reads Connected). A link that reads down is lost whether or not it was ever
  /// up, so a server that never answers reads Reconnecting while the tunnel
  /// holds.
  ///
  /// Only stats that arrive after the session was connected count: the last
  /// report of an earlier session says nothing of this one.
  LinkLostProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'linkLostProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$linkLostHash();

  @$internal
  @override
  LinkLost create() => LinkLost();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$linkLostHash() => r'509c2c6891a7de068818ba208817ad04d43e6e9e';

/// Whether the session is connected and the core reports its link down: the
/// core is resetting its server connections to bring it back, and Home with
/// Play says «Reconnecting». The core's stats carry the link's level every
/// second (`VpnStats.linkUp`, null until its first conclusive probe, which
/// reads Connected). A link that reads down is lost whether or not it was ever
/// up, so a server that never answers reads Reconnecting while the tunnel
/// holds.
///
/// Only stats that arrive after the session was connected count: the last
/// report of an earlier session says nothing of this one.

abstract class _$LinkLost extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
