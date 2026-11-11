// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_picker_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Drives the picker sheet: a debounced search over [InstalledAppsSource], with
/// row artwork loaded lazily and best-effort behind the list. It reads the
/// per-platform source, which already returns the right rows (Android app
/// packages, desktop process exes), so nothing here branches on the platform.

@ProviderFor(AppPickerController)
final appPickerControllerProvider = AppPickerControllerProvider._();

/// Drives the picker sheet: a debounced search over [InstalledAppsSource], with
/// row artwork loaded lazily and best-effort behind the list. It reads the
/// per-platform source, which already returns the right rows (Android app
/// packages, desktop process exes), so nothing here branches on the platform.
final class AppPickerControllerProvider
    extends $NotifierProvider<AppPickerController, AppPickerState> {
  /// Drives the picker sheet: a debounced search over [InstalledAppsSource], with
  /// row artwork loaded lazily and best-effort behind the list. It reads the
  /// per-platform source, which already returns the right rows (Android app
  /// packages, desktop process exes), so nothing here branches on the platform.
  AppPickerControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appPickerControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appPickerControllerHash();

  @$internal
  @override
  AppPickerController create() => AppPickerController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppPickerState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppPickerState>(value),
    );
  }
}

String _$appPickerControllerHash() =>
    r'aa2dfd8c3b8eff30690d3f110edbed2fa827a63d';

/// Drives the picker sheet: a debounced search over [InstalledAppsSource], with
/// row artwork loaded lazily and best-effort behind the list. It reads the
/// per-platform source, which already returns the right rows (Android app
/// packages, desktop process exes), so nothing here branches on the platform.

abstract class _$AppPickerController extends $Notifier<AppPickerState> {
  AppPickerState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppPickerState, AppPickerState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppPickerState, AppPickerState>,
              AppPickerState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// package → app label, read once, for resolving an `app` rule's stored package
/// to the name the design's calm row shows. An unresolved package falls back to
/// its raw value at the call site; a source that cannot list yields an empty map.

@ProviderFor(installedAppLabels)
final installedAppLabelsProvider = InstalledAppLabelsProvider._();

/// package → app label, read once, for resolving an `app` rule's stored package
/// to the name the design's calm row shows. An unresolved package falls back to
/// its raw value at the call site; a source that cannot list yields an empty map.

final class InstalledAppLabelsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, String>>,
          Map<String, String>,
          FutureOr<Map<String, String>>
        >
    with
        $FutureModifier<Map<String, String>>,
        $FutureProvider<Map<String, String>> {
  /// package → app label, read once, for resolving an `app` rule's stored package
  /// to the name the design's calm row shows. An unresolved package falls back to
  /// its raw value at the call site; a source that cannot list yields an empty map.
  InstalledAppLabelsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'installedAppLabelsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$installedAppLabelsHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, String>> create(Ref ref) {
    return installedAppLabels(ref);
  }
}

String _$installedAppLabelsHash() =>
    r'64687b4b93ab34426a93903e7ab7ffce19ef979f';

/// One app's artwork by its package, for an `app` rule's mark; null where the
/// source has none, so the mark stays its plain disc. One call per package,
/// cached by the provider family, rather than a listing of the device.

@ProviderFor(installedAppIcon)
final installedAppIconProvider = InstalledAppIconFamily._();

/// One app's artwork by its package, for an `app` rule's mark; null where the
/// source has none, so the mark stays its plain disc. One call per package,
/// cached by the provider family, rather than a listing of the device.

final class InstalledAppIconProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List?>,
          Uint8List?,
          FutureOr<Uint8List?>
        >
    with $FutureModifier<Uint8List?>, $FutureProvider<Uint8List?> {
  /// One app's artwork by its package, for an `app` rule's mark; null where the
  /// source has none, so the mark stays its plain disc. One call per package,
  /// cached by the provider family, rather than a listing of the device.
  InstalledAppIconProvider._({
    required InstalledAppIconFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'installedAppIconProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$installedAppIconHash();

  @override
  String toString() {
    return r'installedAppIconProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List?> create(Ref ref) {
    final argument = this.argument as String;
    return installedAppIcon(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is InstalledAppIconProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$installedAppIconHash() => r'b25d696ba309f1982f4c4ada7f918a852c26689a';

/// One app's artwork by its package, for an `app` rule's mark; null where the
/// source has none, so the mark stays its plain disc. One call per package,
/// cached by the provider family, rather than a listing of the device.

final class InstalledAppIconFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List?>, String> {
  InstalledAppIconFamily._()
    : super(
        retry: null,
        name: r'installedAppIconProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One app's artwork by its package, for an `app` rule's mark; null where the
  /// source has none, so the mark stays its plain disc. One call per package,
  /// cached by the provider family, rather than a listing of the device.

  InstalledAppIconProvider call(String package) =>
      InstalledAppIconProvider._(argument: package, from: this);

  @override
  String toString() => r'installedAppIconProvider';
}
