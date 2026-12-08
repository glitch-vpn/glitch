// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'autostart_row_found.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AutostartRowFound)
final autostartRowFoundProvider = AutostartRowFoundProvider._();

final class AutostartRowFoundProvider
    extends $NotifierProvider<AutostartRowFound, AutostartRowHighlight> {
  AutostartRowFoundProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'autostartRowFoundProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$autostartRowFoundHash();

  @$internal
  @override
  AutostartRowFound create() => AutostartRowFound();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AutostartRowHighlight value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AutostartRowHighlight>(value),
    );
  }
}

String _$autostartRowFoundHash() => r'bfb2c7cdabc9f481470f8a903e5f9199ca38996e';

abstract class _$AutostartRowFound extends $Notifier<AutostartRowHighlight> {
  AutostartRowHighlight build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AutostartRowHighlight, AutostartRowHighlight>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AutostartRowHighlight, AutostartRowHighlight>,
              AutostartRowHighlight,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
