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
    r'c11e9b67fd9598cb05f3da6dc78945bbef3b24b0';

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
