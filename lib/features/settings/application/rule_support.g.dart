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

String _$ruleSupportHash() => r'2260114fd7cb492a6596c7a546c1ff5ecbd856ed';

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

String _$whatAppliesPlanHash() => r'98d69388aa71369413cdb91ffa329b4d60f9158d';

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
