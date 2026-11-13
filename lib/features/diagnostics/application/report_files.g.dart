// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_files.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(reportFiles)
final reportFilesProvider = ReportFilesProvider._();

final class ReportFilesProvider
    extends $FunctionalProvider<ReportFiles, ReportFiles, ReportFiles>
    with $Provider<ReportFiles> {
  ReportFilesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportFilesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportFilesHash();

  @$internal
  @override
  $ProviderElement<ReportFiles> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReportFiles create(Ref ref) {
    return reportFiles(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReportFiles value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReportFiles>(value),
    );
  }
}

String _$reportFilesHash() => r'e939c42b058c3171bd1cbe7fa57c40cf25be8660';
