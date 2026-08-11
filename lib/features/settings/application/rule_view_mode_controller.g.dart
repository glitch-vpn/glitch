// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rule_view_mode_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RuleViewModeController)
final ruleViewModeControllerProvider = RuleViewModeControllerFamily._();

final class RuleViewModeControllerProvider
    extends $NotifierProvider<RuleViewModeController, RuleViewMode> {
  RuleViewModeControllerProvider._({
    required RuleViewModeControllerFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'ruleViewModeControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$ruleViewModeControllerHash();

  @override
  String toString() {
    return r'ruleViewModeControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RuleViewModeController create() => RuleViewModeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RuleViewMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RuleViewMode>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RuleViewModeControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$ruleViewModeControllerHash() =>
    r'bdca84302bdd3e2d4e0166e4cf7135027ee29edf';

final class RuleViewModeControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          RuleViewModeController,
          RuleViewMode,
          RuleViewMode,
          RuleViewMode,
          int
        > {
  RuleViewModeControllerFamily._()
    : super(
        retry: null,
        name: r'ruleViewModeControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  RuleViewModeControllerProvider call(int groupId) =>
      RuleViewModeControllerProvider._(argument: groupId, from: this);

  @override
  String toString() => r'ruleViewModeControllerProvider';
}

abstract class _$RuleViewModeController extends $Notifier<RuleViewMode> {
  late final _$args = ref.$arg as int;
  int get groupId => _$args;

  RuleViewMode build(int groupId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RuleViewMode, RuleViewMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RuleViewMode, RuleViewMode>,
              RuleViewMode,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
