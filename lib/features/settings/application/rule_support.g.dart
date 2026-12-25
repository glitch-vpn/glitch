// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rule_support.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether each rule would take effect on the engine the settings ask for, as
/// the service that assembles a session answers it: the screen marks a row from
/// this and never decides support itself. A rule of a group that is not in
/// force is judged as well, so switching the group on shows no surprise.

@ProviderFor(ruleSupport)
final ruleSupportProvider = RuleSupportProvider._();

/// Whether each rule would take effect on the engine the settings ask for, as
/// the service that assembles a session answers it: the screen marks a row from
/// this and never decides support itself. A rule of a group that is not in
/// force is judged as well, so switching the group on shows no surprise.

final class RuleSupportProvider
    extends
        $FunctionalProvider<
          RuleSupportReport,
          RuleSupportReport,
          RuleSupportReport
        >
    with $Provider<RuleSupportReport> {
  /// Whether each rule would take effect on the engine the settings ask for, as
  /// the service that assembles a session answers it: the screen marks a row from
  /// this and never decides support itself. A rule of a group that is not in
  /// force is judged as well, so switching the group on shows no surprise.
  RuleSupportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ruleSupportProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ruleSupportHash();

  @$internal
  @override
  $ProviderElement<RuleSupportReport> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RuleSupportReport create(Ref ref) {
    return ruleSupport(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RuleSupportReport value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RuleSupportReport>(value),
    );
  }
}

String _$ruleSupportHash() => r'eb05ddd930d2a26e5bcdc99ce6129657fceea295';

/// The reach of a session made on [selection]; null with none, and while its
/// pool is not known.

@ProviderFor(selectionReach)
final selectionReachProvider = SelectionReachFamily._();

/// The reach of a session made on [selection]; null with none, and while its
/// pool is not known.

final class SelectionReachProvider
    extends $FunctionalProvider<GroupReach?, GroupReach?, GroupReach?>
    with $Provider<GroupReach?> {
  /// The reach of a session made on [selection]; null with none, and while its
  /// pool is not known.
  SelectionReachProvider._({
    required SelectionReachFamily super.from,
    required ServerSelection? super.argument,
  }) : super(
         retry: null,
         name: r'selectionReachProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$selectionReachHash();

  @override
  String toString() {
    return r'selectionReachProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<GroupReach?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GroupReach? create(Ref ref) {
    final argument = this.argument as ServerSelection?;
    return selectionReach(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GroupReach? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GroupReach?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SelectionReachProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$selectionReachHash() => r'd2c0420c60ed732c2385efda0bb56dd45e1e13a5';

/// The reach of a session made on [selection]; null with none, and while its
/// pool is not known.

final class SelectionReachFamily extends $Family
    with $FunctionalFamilyOverride<GroupReach?, ServerSelection?> {
  SelectionReachFamily._()
    : super(
        retry: null,
        name: r'selectionReachProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The reach of a session made on [selection]; null with none, and while its
  /// pool is not known.

  SelectionReachProvider call(ServerSelection? selection) =>
      SelectionReachProvider._(argument: selection, from: this);

  @override
  String toString() => r'selectionReachProvider';
}

/// The reach the groups have now: of the connected session as it was started,
/// and with none, of the stored choice.

@ProviderFor(currentReach)
final currentReachProvider = CurrentReachProvider._();

/// The reach the groups have now: of the connected session as it was started,
/// and with none, of the stored choice.

final class CurrentReachProvider
    extends $FunctionalProvider<GroupReach?, GroupReach?, GroupReach?>
    with $Provider<GroupReach?> {
  /// The reach the groups have now: of the connected session as it was started,
  /// and with none, of the stored choice.
  CurrentReachProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentReachProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentReachHash();

  @$internal
  @override
  $ProviderElement<GroupReach?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GroupReach? create(Ref ref) {
    return currentReach(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GroupReach? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GroupReach?>(value),
    );
  }
}

String _$currentReachHash() => r'adae618abe76c72ae1e5adde407dcf2f065b21ba';

/// What a session on [reach] takes from the rule groups and the settings.

@ProviderFor(reachPlan)
final reachPlanProvider = ReachPlanFamily._();

/// What a session on [reach] takes from the rule groups and the settings.

final class ReachPlanProvider
    extends $FunctionalProvider<RoutingPlan?, RoutingPlan?, RoutingPlan?>
    with $Provider<RoutingPlan?> {
  /// What a session on [reach] takes from the rule groups and the settings.
  ReachPlanProvider._({
    required ReachPlanFamily super.from,
    required GroupReach? super.argument,
  }) : super(
         retry: null,
         name: r'reachPlanProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reachPlanHash();

  @override
  String toString() {
    return r'reachPlanProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<RoutingPlan?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RoutingPlan? create(Ref ref) {
    final argument = this.argument as GroupReach?;
    return reachPlan(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RoutingPlan? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RoutingPlan?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReachPlanProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reachPlanHash() => r'0fc6af5def4f49ecca2f3cc9b21ae2dde1b76380';

/// What a session on [reach] takes from the rule groups and the settings.

final class ReachPlanFamily extends $Family
    with $FunctionalFamilyOverride<RoutingPlan?, GroupReach?> {
  ReachPlanFamily._()
    : super(
        retry: null,
        name: r'reachPlanProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What a session on [reach] takes from the rule groups and the settings.

  ReachPlanProvider call(GroupReach? reach) =>
      ReachPlanProvider._(argument: reach, from: this);

  @override
  String toString() => r'reachPlanProvider';
}

@ProviderFor(whatAppliesPlan)
final whatAppliesPlanProvider = WhatAppliesPlanFamily._();

final class WhatAppliesPlanProvider
    extends $FunctionalProvider<RoutingPlan?, RoutingPlan?, RoutingPlan?>
    with $Provider<RoutingPlan?> {
  WhatAppliesPlanProvider._({
    required WhatAppliesPlanFamily super.from,
    required ServerSelection? super.argument,
  }) : super(
         retry: null,
         name: r'whatAppliesPlanProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$whatAppliesPlanHash();

  @override
  String toString() {
    return r'whatAppliesPlanProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<RoutingPlan?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RoutingPlan? create(Ref ref) {
    final argument = this.argument as ServerSelection?;
    return whatAppliesPlan(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RoutingPlan? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RoutingPlan?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WhatAppliesPlanProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$whatAppliesPlanHash() => r'0918665de37626d85a6f346b15fc227622eb0ecc';

final class WhatAppliesPlanFamily extends $Family
    with $FunctionalFamilyOverride<RoutingPlan?, ServerSelection?> {
  WhatAppliesPlanFamily._()
    : super(
        retry: null,
        name: r'whatAppliesPlanProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  WhatAppliesPlanProvider call(ServerSelection? selection) =>
      WhatAppliesPlanProvider._(argument: selection, from: this);

  @override
  String toString() => r'whatAppliesPlanProvider';
}
