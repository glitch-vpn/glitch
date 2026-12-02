// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connect_look_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What Connect on Home wears: the look [connectLookChoiceProvider] names. A
/// new look is chosen here and nowhere else; Reduce motion stills the look
/// without replacing it.

@ProviderFor(connectLook)
final connectLookProvider = ConnectLookProvider._();

/// What Connect on Home wears: the look [connectLookChoiceProvider] names. A
/// new look is chosen here and nowhere else; Reduce motion stills the look
/// without replacing it.

final class ConnectLookProvider
    extends $FunctionalProvider<ConnectLook, ConnectLook, ConnectLook>
    with $Provider<ConnectLook> {
  /// What Connect on Home wears: the look [connectLookChoiceProvider] names. A
  /// new look is chosen here and nowhere else; Reduce motion stills the look
  /// without replacing it.
  ConnectLookProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectLookProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectLookHash();

  @$internal
  @override
  $ProviderElement<ConnectLook> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectLook create(Ref ref) {
    return connectLook(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectLook value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectLook>(value),
    );
  }
}

String _$connectLookHash() => r'b51cad6d106b887c8e27aff4f89c1bbd13ce983e';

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

String _$connectLookChoiceHash() => r'4c629c884cbc6670f1aa3fda9a473a68e404b64e';
