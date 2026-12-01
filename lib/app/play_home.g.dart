// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'play_home.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the person chose Home with Play (K42): the server list on Home and a
/// Play button in place of Connect. Off until chosen, and while the preferences
/// load.

@ProviderFor(playHome)
final playHomeProvider = PlayHomeProvider._();

/// Whether the person chose Home with Play (K42): the server list on Home and a
/// Play button in place of Connect. Off until chosen, and while the preferences
/// load.

final class PlayHomeProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the person chose Home with Play (K42): the server list on Home and a
  /// Play button in place of Connect. Off until chosen, and while the preferences
  /// load.
  PlayHomeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playHomeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playHomeHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return playHome(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$playHomeHash() => r'de6cac14443a292f14bfce5e9a31f4a09d49ce25';
