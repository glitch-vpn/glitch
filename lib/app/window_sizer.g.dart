// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'window_sizer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the window to the shell the user chose. The window opens before a
/// database exists, so it opens at the simple frame and grows once the stored
/// shell arrives — an advanced user sees it grow rather than a wrong-sized
/// first frame of content.
///
/// Watched from the composition root; nothing else reads it. The resize
/// reports its own failure, so nothing waits on it.

@ProviderFor(windowSizer)
final windowSizerProvider = WindowSizerProvider._();

/// Holds the window to the shell the user chose. The window opens before a
/// database exists, so it opens at the simple frame and grows once the stored
/// shell arrives — an advanced user sees it grow rather than a wrong-sized
/// first frame of content.
///
/// Watched from the composition root; nothing else reads it. The resize
/// reports its own failure, so nothing waits on it.

final class WindowSizerProvider extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Holds the window to the shell the user chose. The window opens before a
  /// database exists, so it opens at the simple frame and grows once the stored
  /// shell arrives — an advanced user sees it grow rather than a wrong-sized
  /// first frame of content.
  ///
  /// Watched from the composition root; nothing else reads it. The resize
  /// reports its own failure, so nothing waits on it.
  WindowSizerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowSizerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowSizerHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return windowSizer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$windowSizerHash() => r'37dbec88fd7c55a38ed70c69d3439e509d41855c';
