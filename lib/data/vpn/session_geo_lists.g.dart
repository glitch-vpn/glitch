// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_geo_lists.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Follows the geo lists the running session goes without since its engine
/// cannot read them. The core names them with every session, and again when the
/// app opens over one; [SessionRouting.geoLists] says which rules read them there.
/// [GeoDownloads.unread] has those for every screen, until a session says
/// otherwise, another file comes or the app is closed. Of a file no engine has
/// read yet nothing is said, though its rules are in force only from the next
/// session on; one an engine has refused as well ([GeoDownloads.isRefused]) is
/// told of like the one before it.
///
/// The state names the other files a new session would be given for them, though
/// its `routingDigest` stays the same, and is null where there are none.

@ProviderFor(SessionGeoLists)
final sessionGeoListsProvider = SessionGeoListsProvider._();

/// Follows the geo lists the running session goes without since its engine
/// cannot read them. The core names them with every session, and again when the
/// app opens over one; [SessionRouting.geoLists] says which rules read them there.
/// [GeoDownloads.unread] has those for every screen, until a session says
/// otherwise, another file comes or the app is closed. Of a file no engine has
/// read yet nothing is said, though its rules are in force only from the next
/// session on; one an engine has refused as well ([GeoDownloads.isRefused]) is
/// told of like the one before it.
///
/// The state names the other files a new session would be given for them, though
/// its `routingDigest` stays the same, and is null where there are none.
final class SessionGeoListsProvider
    extends $NotifierProvider<SessionGeoLists, String?> {
  /// Follows the geo lists the running session goes without since its engine
  /// cannot read them. The core names them with every session, and again when the
  /// app opens over one; [SessionRouting.geoLists] says which rules read them there.
  /// [GeoDownloads.unread] has those for every screen, until a session says
  /// otherwise, another file comes or the app is closed. Of a file no engine has
  /// read yet nothing is said, though its rules are in force only from the next
  /// session on; one an engine has refused as well ([GeoDownloads.isRefused]) is
  /// told of like the one before it.
  ///
  /// The state names the other files a new session would be given for them, though
  /// its `routingDigest` stays the same, and is null where there are none.
  SessionGeoListsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionGeoListsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionGeoListsHash();

  @$internal
  @override
  SessionGeoLists create() => SessionGeoLists();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$sessionGeoListsHash() => r'4739349130424a3093d113a3433ed4653b3426d4';

/// Follows the geo lists the running session goes without since its engine
/// cannot read them. The core names them with every session, and again when the
/// app opens over one; [SessionRouting.geoLists] says which rules read them there.
/// [GeoDownloads.unread] has those for every screen, until a session says
/// otherwise, another file comes or the app is closed. Of a file no engine has
/// read yet nothing is said, though its rules are in force only from the next
/// session on; one an engine has refused as well ([GeoDownloads.isRefused]) is
/// told of like the one before it.
///
/// The state names the other files a new session would be given for them, though
/// its `routingDigest` stays the same, and is null where there are none.

abstract class _$SessionGeoLists extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
