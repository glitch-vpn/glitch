// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rule_draft_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The single open rule draft, or null when no row is being edited. Only one
/// draft exists at a time: opening another — a different row, or the add row —
/// replaces it.

@ProviderFor(RuleDraftController)
final ruleDraftControllerProvider = RuleDraftControllerProvider._();

/// The single open rule draft, or null when no row is being edited. Only one
/// draft exists at a time: opening another — a different row, or the add row —
/// replaces it.
final class RuleDraftControllerProvider
    extends $NotifierProvider<RuleDraftController, RuleDraft?> {
  /// The single open rule draft, or null when no row is being edited. Only one
  /// draft exists at a time: opening another — a different row, or the add row —
  /// replaces it.
  RuleDraftControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ruleDraftControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ruleDraftControllerHash();

  @$internal
  @override
  RuleDraftController create() => RuleDraftController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RuleDraft? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RuleDraft?>(value),
    );
  }
}

String _$ruleDraftControllerHash() =>
    r'19dd8ea1180720211a6c6d6043a0770d43a8ee49';

/// The single open rule draft, or null when no row is being edited. Only one
/// draft exists at a time: opening another — a different row, or the add row —
/// replaces it.

abstract class _$RuleDraftController extends $Notifier<RuleDraft?> {
  RuleDraft? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RuleDraft?, RuleDraft?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RuleDraft?, RuleDraft?>,
              RuleDraft?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
