// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shell_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Kept alive, since Settings can be asked for while the first run stands in the
/// shell's place.

@ProviderFor(ShellController)
final shellControllerProvider = ShellControllerProvider._();

/// Kept alive, since Settings can be asked for while the first run stands in the
/// shell's place.
final class ShellControllerProvider
    extends $NotifierProvider<ShellController, ShellState> {
  /// Kept alive, since Settings can be asked for while the first run stands in the
  /// shell's place.
  ShellControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shellControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shellControllerHash();

  @$internal
  @override
  ShellController create() => ShellController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShellState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShellState>(value),
    );
  }
}

String _$shellControllerHash() => r'4df7a7317da6fd3dcfcfcf2635823a2b6075120d';

/// Kept alive, since Settings can be asked for while the first run stands in the
/// shell's place.

abstract class _$ShellController extends $Notifier<ShellState> {
  ShellState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ShellState, ShellState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ShellState, ShellState>,
              ShellState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
