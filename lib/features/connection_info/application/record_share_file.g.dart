// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'record_share_file.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(recordShareTarget)
final recordShareTargetProvider = RecordShareTargetProvider._();

final class RecordShareTargetProvider
    extends
        $FunctionalProvider<
          RecordShareTarget,
          RecordShareTarget,
          RecordShareTarget
        >
    with $Provider<RecordShareTarget> {
  RecordShareTargetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recordShareTargetProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recordShareTargetHash();

  @$internal
  @override
  $ProviderElement<RecordShareTarget> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecordShareTarget create(Ref ref) {
    return recordShareTarget(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecordShareTarget value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecordShareTarget>(value),
    );
  }
}

String _$recordShareTargetHash() => r'93af478ad8b3ca4d8bbb488e6910b9e4ad0aa6ae';
