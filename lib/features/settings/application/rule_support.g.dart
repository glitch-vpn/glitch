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

String _$ruleSupportHash() => r'86cc265f330b3d08c8597688a5c888175a598941';
