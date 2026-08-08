// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shell_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ShellController)
final shellControllerProvider = ShellControllerProvider._();

final class ShellControllerProvider
    extends $NotifierProvider<ShellController, ShellState> {
  ShellControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shellControllerProvider',
        isAutoDispose: true,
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

String _$shellControllerHash() => r'afae313e43c8fe0e292bda969646d68b7506e503';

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
