// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_style.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Home in force (K43): the stored style, [HomeStyle.button] until chosen
/// and while the preferences load. [HomeStyle.table] is the desktop's, and
/// reads as [HomeStyle.button] on every other device. The shell is chosen from
/// this, so the device is read, not the shell.

@ProviderFor(homeStyle)
final homeStyleProvider = HomeStyleProvider._();

/// The Home in force (K43): the stored style, [HomeStyle.button] until chosen
/// and while the preferences load. [HomeStyle.table] is the desktop's, and
/// reads as [HomeStyle.button] on every other device. The shell is chosen from
/// this, so the device is read, not the shell.

final class HomeStyleProvider
    extends $FunctionalProvider<HomeStyle, HomeStyle, HomeStyle>
    with $Provider<HomeStyle> {
  /// The Home in force (K43): the stored style, [HomeStyle.button] until chosen
  /// and while the preferences load. [HomeStyle.table] is the desktop's, and
  /// reads as [HomeStyle.button] on every other device. The shell is chosen from
  /// this, so the device is read, not the shell.
  HomeStyleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeStyleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeStyleHash();

  @$internal
  @override
  $ProviderElement<HomeStyle> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HomeStyle create(Ref ref) {
    return homeStyle(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeStyle value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeStyle>(value),
    );
  }
}

String _$homeStyleHash() => r'4513b4c9e53850836a5134194972e14532533b0c';
