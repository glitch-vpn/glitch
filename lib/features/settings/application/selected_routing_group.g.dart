// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'selected_routing_group.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The group whose content the Routing page shows beside the list; null until
/// the user picks one, which reads as the default group.

@ProviderFor(SelectedRoutingGroup)
final selectedRoutingGroupProvider = SelectedRoutingGroupProvider._();

/// The group whose content the Routing page shows beside the list; null until
/// the user picks one, which reads as the default group.
final class SelectedRoutingGroupProvider
    extends $NotifierProvider<SelectedRoutingGroup, int?> {
  /// The group whose content the Routing page shows beside the list; null until
  /// the user picks one, which reads as the default group.
  SelectedRoutingGroupProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedRoutingGroupProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedRoutingGroupHash();

  @$internal
  @override
  SelectedRoutingGroup create() => SelectedRoutingGroup();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$selectedRoutingGroupHash() =>
    r'6b2b7d22cb51bf5d0a6eca7bc59846fa1d42752e';

/// The group whose content the Routing page shows beside the list; null until
/// the user picks one, which reads as the default group.

abstract class _$SelectedRoutingGroup extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
