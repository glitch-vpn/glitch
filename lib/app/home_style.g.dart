// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_style.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Home in force (K43): the stored style, [HomeStyle.button] until chosen
/// and while the preferences load. [HomeStyle.table] is the desktop's, and
/// reads as [HomeStyle.button] on every other shell.

@ProviderFor(homeStyle)
final homeStyleProvider = HomeStyleProvider._();

/// The Home in force (K43): the stored style, [HomeStyle.button] until chosen
/// and while the preferences load. [HomeStyle.table] is the desktop's, and
/// reads as [HomeStyle.button] on every other shell.

final class HomeStyleProvider
    extends $FunctionalProvider<HomeStyle, HomeStyle, HomeStyle>
    with $Provider<HomeStyle> {
  /// The Home in force (K43): the stored style, [HomeStyle.button] until chosen
  /// and while the preferences load. [HomeStyle.table] is the desktop's, and
  /// reads as [HomeStyle.button] on every other shell.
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

String _$homeStyleHash() => r'367445c22dbd2d88b5bd321eaca565f1822353e9';

/// The connect button's look in force (K43): the stored choice, else the
/// platform's default, [ConnectLookChoice.powerComet] on the television and
/// [ConnectLookChoice.glitchDog] elsewhere.

@ProviderFor(connectLookChoice)
final connectLookChoiceProvider = ConnectLookChoiceProvider._();

/// The connect button's look in force (K43): the stored choice, else the
/// platform's default, [ConnectLookChoice.powerComet] on the television and
/// [ConnectLookChoice.glitchDog] elsewhere.

final class ConnectLookChoiceProvider
    extends
        $FunctionalProvider<
          ConnectLookChoice,
          ConnectLookChoice,
          ConnectLookChoice
        >
    with $Provider<ConnectLookChoice> {
  /// The connect button's look in force (K43): the stored choice, else the
  /// platform's default, [ConnectLookChoice.powerComet] on the television and
  /// [ConnectLookChoice.glitchDog] elsewhere.
  ConnectLookChoiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectLookChoiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectLookChoiceHash();

  @$internal
  @override
  $ProviderElement<ConnectLookChoice> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ConnectLookChoice create(Ref ref) {
    return connectLookChoice(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectLookChoice value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectLookChoice>(value),
    );
  }
}

String _$connectLookChoiceHash() => r'e53b7f57d7ade720ddd2b3ff7f59d2b47a566de2';
