// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'text_sharer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(textSharer)
final textSharerProvider = TextSharerProvider._();

final class TextSharerProvider
    extends $FunctionalProvider<TextSharer, TextSharer, TextSharer>
    with $Provider<TextSharer> {
  TextSharerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textSharerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$textSharerHash();

  @$internal
  @override
  $ProviderElement<TextSharer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TextSharer create(Ref ref) {
    return textSharer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TextSharer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TextSharer>(value),
    );
  }
}

String _$textSharerHash() => r'faa88df5a26f5e826587c2b10f97af9234581ec8';
