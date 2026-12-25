// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'window_sizer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Asks the window to take a shell's frame and completes once it has. The
/// resize reports its own failure, so a caller only waits for it to land.

@ProviderFor(windowResizer)
final windowResizerProvider = WindowResizerProvider._();

/// Asks the window to take a shell's frame and completes once it has. The
/// resize reports its own failure, so a caller only waits for it to land.

final class WindowResizerProvider
    extends
        $FunctionalProvider<
          Future<void> Function(ShellMode mode),
          Future<void> Function(ShellMode mode),
          Future<void> Function(ShellMode mode)
        >
    with $Provider<Future<void> Function(ShellMode mode)> {
  /// Asks the window to take a shell's frame and completes once it has. The
  /// resize reports its own failure, so a caller only waits for it to land.
  WindowResizerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowResizerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowResizerHash();

  @$internal
  @override
  $ProviderElement<Future<void> Function(ShellMode mode)> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<void> Function(ShellMode mode) create(Ref ref) {
    return windowResizer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function(ShellMode mode) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<Future<void> Function(ShellMode mode)>(value),
    );
  }
}

String _$windowResizerHash() => r'c53ce33b9a4b4d10689d659849532f6802323cce';

/// The shell the tree draws: the one the user chose, held back until the window
/// is as large as its frame. A start that knows the stored shell has sized the
/// window for it ([sizeWindowForFirstPage]). Where the store answers later, the
/// window opens at the simple frame and grows, so the advanced shell is never
/// drawn into a window too small for it.
///
/// A smaller shell is drawn at once, and the window shrinks around it. Watched
/// from the composition root; nothing else reads it.

@ProviderFor(DrawnShellMode)
final drawnShellModeProvider = DrawnShellModeProvider._();

/// The shell the tree draws: the one the user chose, held back until the window
/// is as large as its frame. A start that knows the stored shell has sized the
/// window for it ([sizeWindowForFirstPage]). Where the store answers later, the
/// window opens at the simple frame and grows, so the advanced shell is never
/// drawn into a window too small for it.
///
/// A smaller shell is drawn at once, and the window shrinks around it. Watched
/// from the composition root; nothing else reads it.
final class DrawnShellModeProvider
    extends $NotifierProvider<DrawnShellMode, ShellMode> {
  /// The shell the tree draws: the one the user chose, held back until the window
  /// is as large as its frame. A start that knows the stored shell has sized the
  /// window for it ([sizeWindowForFirstPage]). Where the store answers later, the
  /// window opens at the simple frame and grows, so the advanced shell is never
  /// drawn into a window too small for it.
  ///
  /// A smaller shell is drawn at once, and the window shrinks around it. Watched
  /// from the composition root; nothing else reads it.
  DrawnShellModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'drawnShellModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$drawnShellModeHash();

  @$internal
  @override
  DrawnShellMode create() => DrawnShellMode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShellMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShellMode>(value),
    );
  }
}

String _$drawnShellModeHash() => r'25c3a8b5d689fb0c6f8ff79df5cdee3c578587f9';

/// The shell the tree draws: the one the user chose, held back until the window
/// is as large as its frame. A start that knows the stored shell has sized the
/// window for it ([sizeWindowForFirstPage]). Where the store answers later, the
/// window opens at the simple frame and grows, so the advanced shell is never
/// drawn into a window too small for it.
///
/// A smaller shell is drawn at once, and the window shrinks around it. Watched
/// from the composition root; nothing else reads it.

abstract class _$DrawnShellMode extends $Notifier<ShellMode> {
  ShellMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ShellMode, ShellMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ShellMode, ShellMode>,
              ShellMode,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
