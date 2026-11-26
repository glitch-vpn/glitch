// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inspector_recording.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Routing Inspector's recording, held for the session: the person starts
/// it, it runs until [duration] has passed or Stop, and the routes it caught
/// stay after that, across leaving the screen. The core's inspector is on only
/// while it runs. Neither a disconnect nor the app's hiding stops it.

@ProviderFor(InspectorRecording)
final inspectorRecordingProvider = InspectorRecordingProvider._();

/// The Routing Inspector's recording, held for the session: the person starts
/// it, it runs until [duration] has passed or Stop, and the routes it caught
/// stay after that, across leaving the screen. The core's inspector is on only
/// while it runs. Neither a disconnect nor the app's hiding stops it.
final class InspectorRecordingProvider
    extends $NotifierProvider<InspectorRecording, InspectorRecordingState> {
  /// The Routing Inspector's recording, held for the session: the person starts
  /// it, it runs until [duration] has passed or Stop, and the routes it caught
  /// stay after that, across leaving the screen. The core's inspector is on only
  /// while it runs. Neither a disconnect nor the app's hiding stops it.
  InspectorRecordingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inspectorRecordingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inspectorRecordingHash();

  @$internal
  @override
  InspectorRecording create() => InspectorRecording();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InspectorRecordingState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InspectorRecordingState>(value),
    );
  }
}

String _$inspectorRecordingHash() =>
    r'17b7ff36837c914a7505e9875090a43479799c36';

/// The Routing Inspector's recording, held for the session: the person starts
/// it, it runs until [duration] has passed or Stop, and the routes it caught
/// stay after that, across leaving the screen. The core's inspector is on only
/// while it runs. Neither a disconnect nor the app's hiding stops it.

abstract class _$InspectorRecording extends $Notifier<InspectorRecordingState> {
  InspectorRecordingState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<InspectorRecordingState, InspectorRecordingState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<InspectorRecordingState, InspectorRecordingState>,
              InspectorRecordingState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The wall clock the recording reads; a test sets it.

@ProviderFor(inspectorRecordingClock)
final inspectorRecordingClockProvider = InspectorRecordingClockProvider._();

/// The wall clock the recording reads; a test sets it.

final class InspectorRecordingClockProvider
    extends
        $FunctionalProvider<
          DateTime Function(),
          DateTime Function(),
          DateTime Function()
        >
    with $Provider<DateTime Function()> {
  /// The wall clock the recording reads; a test sets it.
  InspectorRecordingClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inspectorRecordingClockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inspectorRecordingClockHash();

  @$internal
  @override
  $ProviderElement<DateTime Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DateTime Function() create(Ref ref) {
    return inspectorRecordingClock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime Function()>(value),
    );
  }
}

String _$inspectorRecordingClockHash() =>
    r'9628b5886e37fd4ca8cacb51972a4215ac1fa6fd';
