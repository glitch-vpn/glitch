// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inspector_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(inspectorSharer)
final inspectorSharerProvider = InspectorSharerProvider._();

final class InspectorSharerProvider
    extends
        $FunctionalProvider<InspectorSharer, InspectorSharer, InspectorSharer>
    with $Provider<InspectorSharer> {
  InspectorSharerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inspectorSharerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inspectorSharerHash();

  @$internal
  @override
  $ProviderElement<InspectorSharer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  InspectorSharer create(Ref ref) {
    return inspectorSharer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InspectorSharer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InspectorSharer>(value),
    );
  }
}

String _$inspectorSharerHash() => r'7805f4884369e6a6c4c7a02b0d15ce532b4216da';

/// K24's list of routed connections. The core's inspector runs while something
/// listens to this: it is switched on when the first listener arrives and off
/// when the last one leaves — the tab changed, the screen popped, the shell
/// switched to simple — and while the app is in the background.

@ProviderFor(InspectorController)
final inspectorControllerProvider = InspectorControllerProvider._();

/// K24's list of routed connections. The core's inspector runs while something
/// listens to this: it is switched on when the first listener arrives and off
/// when the last one leaves — the tab changed, the screen popped, the shell
/// switched to simple — and while the app is in the background.
final class InspectorControllerProvider
    extends $NotifierProvider<InspectorController, InspectorState> {
  /// K24's list of routed connections. The core's inspector runs while something
  /// listens to this: it is switched on when the first listener arrives and off
  /// when the last one leaves — the tab changed, the screen popped, the shell
  /// switched to simple — and while the app is in the background.
  InspectorControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inspectorControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inspectorControllerHash();

  @$internal
  @override
  InspectorController create() => InspectorController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InspectorState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InspectorState>(value),
    );
  }
}

String _$inspectorControllerHash() =>
    r'940ee337e8d2a49ee965207cec45e83b30daeabd';

/// K24's list of routed connections. The core's inspector runs while something
/// listens to this: it is switched on when the first listener arrives and off
/// when the last one leaves — the tab changed, the screen popped, the shell
/// switched to simple — and while the app is in the background.

abstract class _$InspectorController extends $Notifier<InspectorState> {
  InspectorState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<InspectorState, InspectorState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<InspectorState, InspectorState>,
              InspectorState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The rule groups, which hold the targets a chain or a profile's name stands for.

@ProviderFor(inspectorRuleGroups)
final inspectorRuleGroupsProvider = InspectorRuleGroupsProvider._();

/// The rule groups, which hold the targets a chain or a profile's name stands for.

final class InspectorRuleGroupsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RuleGroupWithRules>>,
          List<RuleGroupWithRules>,
          Stream<List<RuleGroupWithRules>>
        >
    with
        $FutureModifier<List<RuleGroupWithRules>>,
        $StreamProvider<List<RuleGroupWithRules>> {
  /// The rule groups, which hold the targets a chain or a profile's name stands for.
  InspectorRuleGroupsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inspectorRuleGroupsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inspectorRuleGroupsHash();

  @$internal
  @override
  $StreamProviderElement<List<RuleGroupWithRules>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RuleGroupWithRules>> create(Ref ref) {
    return inspectorRuleGroups(ref);
  }
}

String _$inspectorRuleGroupsHash() =>
    r'3e61ff9b404996f8cbb9d580b38231bfb521e239';

@ProviderFor(inspectorTargets)
final inspectorTargetsProvider = InspectorTargetsProvider._();

final class InspectorTargetsProvider
    extends
        $FunctionalProvider<
          InspectorTargets,
          InspectorTargets,
          InspectorTargets
        >
    with $Provider<InspectorTargets> {
  InspectorTargetsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inspectorTargetsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inspectorTargetsHash();

  @$internal
  @override
  $ProviderElement<InspectorTargets> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  InspectorTargets create(Ref ref) {
    return inspectorTargets(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InspectorTargets value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InspectorTargets>(value),
    );
  }
}

String _$inspectorTargetsHash() => r'fdc2bb69cc01532f6f0f0732bcddaa8159a0be1d';
