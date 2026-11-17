// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shell_mode_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A television gets its own shell. Otherwise the stored setting chooses
/// between the two desktop shells; the window's width is never read.

@ProviderFor(shellMode)
final shellModeProvider = ShellModeProvider._();

/// A television gets its own shell. Otherwise the stored setting chooses
/// between the two desktop shells; the window's width is never read.

final class ShellModeProvider
    extends $FunctionalProvider<ShellMode, ShellMode, ShellMode>
    with $Provider<ShellMode> {
  /// A television gets its own shell. Otherwise the stored setting chooses
  /// between the two desktop shells; the window's width is never read.
  ShellModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shellModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shellModeHash();

  @$internal
  @override
  $ProviderElement<ShellMode> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ShellMode create(Ref ref) {
    return shellMode(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShellMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShellMode>(value),
    );
  }
}

String _$shellModeHash() => r'426a801ca12716e8c8a9f4cad0e25d80dbf94863';
