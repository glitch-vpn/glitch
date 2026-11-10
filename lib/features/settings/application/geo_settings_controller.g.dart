// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geo_settings_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Backs the Geoip.dat / Geosite.dat cards inside a routing rule group, keyed by
/// the group and its two stored URLs. It reads each source's last-fetch time and
/// size and re-fetches on demand: a card carries a [GeoDownload] while the
/// pipeline transfers its address, whoever started it, fed by the transport's
/// per-chunk progress. The URLs are
/// editable only through [setUrl], which always writes the user's own group — a
/// delivered group's addresses are read-only.

@ProviderFor(GeoSettingsController)
final geoSettingsControllerProvider = GeoSettingsControllerFamily._();

/// Backs the Geoip.dat / Geosite.dat cards inside a routing rule group, keyed by
/// the group and its two stored URLs. It reads each source's last-fetch time and
/// size and re-fetches on demand: a card carries a [GeoDownload] while the
/// pipeline transfers its address, whoever started it, fed by the transport's
/// per-chunk progress. The URLs are
/// editable only through [setUrl], which always writes the user's own group — a
/// delivered group's addresses are read-only.
final class GeoSettingsControllerProvider
    extends $AsyncNotifierProvider<GeoSettingsController, GeoSettingsState> {
  /// Backs the Geoip.dat / Geosite.dat cards inside a routing rule group, keyed by
  /// the group and its two stored URLs. It reads each source's last-fetch time and
  /// size and re-fetches on demand: a card carries a [GeoDownload] while the
  /// pipeline transfers its address, whoever started it, fed by the transport's
  /// per-chunk progress. The URLs are
  /// editable only through [setUrl], which always writes the user's own group — a
  /// delivered group's addresses are read-only.
  GeoSettingsControllerProvider._({
    required GeoSettingsControllerFamily super.from,
    required ({int groupId, String? geoipUrl, String? geositeUrl})
    super.argument,
  }) : super(
         retry: null,
         name: r'geoSettingsControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$geoSettingsControllerHash();

  @override
  String toString() {
    return r'geoSettingsControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  GeoSettingsController create() => GeoSettingsController();

  @override
  bool operator ==(Object other) {
    return other is GeoSettingsControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$geoSettingsControllerHash() =>
    r'd4780769c05eed12d530b32ff2c3e0d9603fafcb';

/// Backs the Geoip.dat / Geosite.dat cards inside a routing rule group, keyed by
/// the group and its two stored URLs. It reads each source's last-fetch time and
/// size and re-fetches on demand: a card carries a [GeoDownload] while the
/// pipeline transfers its address, whoever started it, fed by the transport's
/// per-chunk progress. The URLs are
/// editable only through [setUrl], which always writes the user's own group — a
/// delivered group's addresses are read-only.

final class GeoSettingsControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          GeoSettingsController,
          AsyncValue<GeoSettingsState>,
          GeoSettingsState,
          FutureOr<GeoSettingsState>,
          ({int groupId, String? geoipUrl, String? geositeUrl})
        > {
  GeoSettingsControllerFamily._()
    : super(
        retry: null,
        name: r'geoSettingsControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Backs the Geoip.dat / Geosite.dat cards inside a routing rule group, keyed by
  /// the group and its two stored URLs. It reads each source's last-fetch time and
  /// size and re-fetches on demand: a card carries a [GeoDownload] while the
  /// pipeline transfers its address, whoever started it, fed by the transport's
  /// per-chunk progress. The URLs are
  /// editable only through [setUrl], which always writes the user's own group — a
  /// delivered group's addresses are read-only.

  GeoSettingsControllerProvider call({
    required int groupId,
    required String? geoipUrl,
    required String? geositeUrl,
  }) => GeoSettingsControllerProvider._(
    argument: (groupId: groupId, geoipUrl: geoipUrl, geositeUrl: geositeUrl),
    from: this,
  );

  @override
  String toString() => r'geoSettingsControllerProvider';
}

/// Backs the Geoip.dat / Geosite.dat cards inside a routing rule group, keyed by
/// the group and its two stored URLs. It reads each source's last-fetch time and
/// size and re-fetches on demand: a card carries a [GeoDownload] while the
/// pipeline transfers its address, whoever started it, fed by the transport's
/// per-chunk progress. The URLs are
/// editable only through [setUrl], which always writes the user's own group — a
/// delivered group's addresses are read-only.

abstract class _$GeoSettingsController
    extends $AsyncNotifier<GeoSettingsState> {
  late final _$args =
      ref.$arg as ({int groupId, String? geoipUrl, String? geositeUrl});
  int get groupId => _$args.groupId;
  String? get geoipUrl => _$args.geoipUrl;
  String? get geositeUrl => _$args.geositeUrl;

  FutureOr<GeoSettingsState> build({
    required int groupId,
    required String? geoipUrl,
    required String? geositeUrl,
  });
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<GeoSettingsState>, GeoSettingsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<GeoSettingsState>, GeoSettingsState>,
              AsyncValue<GeoSettingsState>,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(
        groupId: _$args.groupId,
        geoipUrl: _$args.geoipUrl,
        geositeUrl: _$args.geositeUrl,
      ),
    );
  }
}
