// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_picker_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the Android picker hides system packages without a launcher entry.
/// On by default and dropped with the picker, so a new picker starts hidden.

@ProviderFor(HideSystemApps)
final hideSystemAppsProvider = HideSystemAppsProvider._();

/// Whether the Android picker hides system packages without a launcher entry.
/// On by default and dropped with the picker, so a new picker starts hidden.
final class HideSystemAppsProvider
    extends $NotifierProvider<HideSystemApps, bool> {
  /// Whether the Android picker hides system packages without a launcher entry.
  /// On by default and dropped with the picker, so a new picker starts hidden.
  HideSystemAppsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hideSystemAppsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hideSystemAppsHash();

  @$internal
  @override
  HideSystemApps create() => HideSystemApps();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$hideSystemAppsHash() => r'ba5e23d65f3e1aeb537b25b75c48ee4e56b25bf0';

/// Whether the Android picker hides system packages without a launcher entry.
/// On by default and dropped with the picker, so a new picker starts hidden.

abstract class _$HideSystemApps extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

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
    r'dab6e89f1d1ab04fa6c78a856102c63d2711a88d';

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

/// One app's label by its package, for resolving an `app` rule's stored
/// package to the name the design's calm row shows. One lookup per package,
/// cached by the provider family and independent of the picker's listing; null
/// where the app is not installed, so the call site keeps the package name.

@ProviderFor(installedAppLabel)
final installedAppLabelProvider = InstalledAppLabelFamily._();

/// One app's label by its package, for resolving an `app` rule's stored
/// package to the name the design's calm row shows. One lookup per package,
/// cached by the provider family and independent of the picker's listing; null
/// where the app is not installed, so the call site keeps the package name.

final class InstalledAppLabelProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  /// One app's label by its package, for resolving an `app` rule's stored
  /// package to the name the design's calm row shows. One lookup per package,
  /// cached by the provider family and independent of the picker's listing; null
  /// where the app is not installed, so the call site keeps the package name.
  InstalledAppLabelProvider._({
    required InstalledAppLabelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'installedAppLabelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$installedAppLabelHash();

  @override
  String toString() {
    return r'installedAppLabelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    final argument = this.argument as String;
    return installedAppLabel(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is InstalledAppLabelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$installedAppLabelHash() => r'caca585ad0a9512efc735a398644d3cd01fc45d7';

/// One app's label by its package, for resolving an `app` rule's stored
/// package to the name the design's calm row shows. One lookup per package,
/// cached by the provider family and independent of the picker's listing; null
/// where the app is not installed, so the call site keeps the package name.

final class InstalledAppLabelFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<String?>, String> {
  InstalledAppLabelFamily._()
    : super(
        retry: null,
        name: r'installedAppLabelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One app's label by its package, for resolving an `app` rule's stored
  /// package to the name the design's calm row shows. One lookup per package,
  /// cached by the provider family and independent of the picker's listing; null
  /// where the app is not installed, so the call site keeps the package name.

  InstalledAppLabelProvider call(String package) =>
      InstalledAppLabelProvider._(argument: package, from: this);

  @override
  String toString() => r'installedAppLabelProvider';
}

/// The labels of an `app` rule group's packages, read in one call so a rules
/// list measures a row and draws it from the same name. Keyed by the group's
/// whole package set, so a filter that shows fewer rules reuses the labels
/// already read. Empty where the platform lists no apps.

@ProviderFor(installedAppLabels)
final installedAppLabelsProvider = InstalledAppLabelsFamily._();

/// The labels of an `app` rule group's packages, read in one call so a rules
/// list measures a row and draws it from the same name. Keyed by the group's
/// whole package set, so a filter that shows fewer rules reuses the labels
/// already read. Empty where the platform lists no apps.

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
  /// The labels of an `app` rule group's packages, read in one call so a rules
  /// list measures a row and draws it from the same name. Keyed by the group's
  /// whole package set, so a filter that shows fewer rules reuses the labels
  /// already read. Empty where the platform lists no apps.
  InstalledAppLabelsProvider._({
    required InstalledAppLabelsFamily super.from,
    required AppPackageSet super.argument,
  }) : super(
         retry: null,
         name: r'installedAppLabelsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$installedAppLabelsHash();

  @override
  String toString() {
    return r'installedAppLabelsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, String>> create(Ref ref) {
    final argument = this.argument as AppPackageSet;
    return installedAppLabels(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is InstalledAppLabelsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$installedAppLabelsHash() =>
    r'0608f45a82d5b5eaa350e47d53b081f53ad7d65c';

/// The labels of an `app` rule group's packages, read in one call so a rules
/// list measures a row and draws it from the same name. Keyed by the group's
/// whole package set, so a filter that shows fewer rules reuses the labels
/// already read. Empty where the platform lists no apps.

final class InstalledAppLabelsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Map<String, String>>,
          AppPackageSet
        > {
  InstalledAppLabelsFamily._()
    : super(
        retry: null,
        name: r'installedAppLabelsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The labels of an `app` rule group's packages, read in one call so a rules
  /// list measures a row and draws it from the same name. Keyed by the group's
  /// whole package set, so a filter that shows fewer rules reuses the labels
  /// already read. Empty where the platform lists no apps.

  InstalledAppLabelsProvider call(AppPackageSet packages) =>
      InstalledAppLabelsProvider._(argument: packages, from: this);

  @override
  String toString() => r'installedAppLabelsProvider';
}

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
