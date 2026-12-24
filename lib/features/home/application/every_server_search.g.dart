// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'every_server_search.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The text of the desktop's search across every server, whose results stand in
/// the place of the open provider's head and servers.

@ProviderFor(EveryServerSearch)
final everyServerSearchProvider = EveryServerSearchProvider._();

/// The text of the desktop's search across every server, whose results stand in
/// the place of the open provider's head and servers.
final class EveryServerSearchProvider
    extends $NotifierProvider<EveryServerSearch, String> {
  /// The text of the desktop's search across every server, whose results stand in
  /// the place of the open provider's head and servers.
  EveryServerSearchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'everyServerSearchProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$everyServerSearchHash();

  @$internal
  @override
  EveryServerSearch create() => EveryServerSearch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$everyServerSearchHash() => r'2836f02f84ecb224b4c048a6ecc725c16bccb93f';

/// The text of the desktop's search across every server, whose results stand in
/// the place of the open provider's head and servers.

abstract class _$EveryServerSearch extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
