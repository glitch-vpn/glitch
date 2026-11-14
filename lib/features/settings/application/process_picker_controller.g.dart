// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'process_picker_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Windows process picker's second source and its file chooser. The
/// Running tab is read again each time it is opened; the Installed tab is the
/// ordinary [AppPickerController]'s.

@ProviderFor(ProcessPickerController)
final processPickerControllerProvider = ProcessPickerControllerProvider._();

/// The Windows process picker's second source and its file chooser. The
/// Running tab is read again each time it is opened; the Installed tab is the
/// ordinary [AppPickerController]'s.
final class ProcessPickerControllerProvider
    extends $NotifierProvider<ProcessPickerController, ProcessPickerState> {
  /// The Windows process picker's second source and its file chooser. The
  /// Running tab is read again each time it is opened; the Installed tab is the
  /// ordinary [AppPickerController]'s.
  ProcessPickerControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'processPickerControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$processPickerControllerHash();

  @$internal
  @override
  ProcessPickerController create() => ProcessPickerController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProcessPickerState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProcessPickerState>(value),
    );
  }
}

String _$processPickerControllerHash() =>
    r'326f2d5a4be48f5662de51acaab5533986ba7968';

/// The Windows process picker's second source and its file chooser. The
/// Running tab is read again each time it is opened; the Installed tab is the
/// ordinary [AppPickerController]'s.

abstract class _$ProcessPickerController extends $Notifier<ProcessPickerState> {
  ProcessPickerState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ProcessPickerState, ProcessPickerState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProcessPickerState, ProcessPickerState>,
              ProcessPickerState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
