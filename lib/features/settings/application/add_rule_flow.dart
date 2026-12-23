// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';

import '../../../core/result.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/repository_failure.dart';
import 'standard_routing.dart';

/// The countries the wizard offers after the device's own, in the order the
/// design lists them (K16, `COUNTRIES`).
const wizardCountryCodes = [
  'ru',
  'cn',
  'ir',
  'tr',
  'by',
  'kz',
  'uz',
  'tm',
  'ae',
  'sa',
  'pk',
  'eg',
  'vn',
  'mm',
];

/// The wizard's list of countries: the device's region first when the design
/// names it, then the rest.
List<String> countryChoices(String? deviceRegion) {
  final region = deviceRegion?.toLowerCase();
  const named = [...wizardCountryCodes, 'de'];
  if (region == null || !named.contains(region)) return wizardCountryCodes;
  return [region, ...wizardCountryCodes.where((code) => code != region)];
}

/// Where the wizard stands. The first step picks a kind and the second the
/// value, which is typed, picked from the countries or picked from the apps.
enum AddRuleStep { type, value }

/// What the footer's segmented row chooses: the main list the mode points at,
/// or the block list.
enum AddRuleAction { list, block }

/// Step state of the Add rule wizard (K16, NS3–NS5, NM4, NM5). It holds what is
/// typed or picked and says whether it can be added; the screen writes it.
class AddRuleFlow extends ChangeNotifier {
  AddRuleFlow({required this.projection});

  final StandardProjection projection;

  AddRuleStep _step = AddRuleStep.type;
  StandardEntryKind? _kind;
  String _text = '';
  String? _country;
  final Set<String> _apps = {};
  AddRuleAction _action = AddRuleAction.list;

  AddRuleStep get step => _step;
  StandardEntryKind get kind => _kind ?? StandardEntryKind.site;
  String get text => _text;
  String? get country => _country;
  Set<String> get apps => Set.unmodifiable(_apps);
  AddRuleAction get action => _action;

  /// An app cannot be blocked: the tunnel's own service has no way to drop an
  /// app's traffic.
  bool get canBlock => kind != StandardEntryKind.app;

  RuleOutcome get outcome =>
      _action == AddRuleAction.block && canBlock
          ? RuleOutcome.reject
          : projection.listedOutcome;

  /// The value a text step reads, or null while it does not read.
  String? get readValue => switch (kind) {
    StandardEntryKind.site => readSite(_text),
    StandardEntryKind.address => readAddress(_text),
    _ => null,
  };

  /// A typed value that is not yet a value: what the step answers with an
  /// error once something is typed.
  bool get textIsInvalid => _text.trim().isNotEmpty && readValue == null;

  /// The values this addition would write, one entry each.
  List<String> get values => switch (kind) {
    StandardEntryKind.site ||
    StandardEntryKind.address => [if (readValue case final value?) value],
    StandardEntryKind.country => [if (_country case final code?) code],
    StandardEntryKind.app => _apps.toList(),
  };

  bool get canAdd => values.isNotEmpty;

  /// The list a value is already in, when it is not the one this would add to.
  RuleOutcome? movesFrom(String value) {
    final held = projection.holding(kind, value);
    if (held == null || held.outcome == outcome) return null;
    return held.outcome;
  }

  void pickKind(StandardEntryKind kind) {
    _kind = kind;
    _step = AddRuleStep.value;
    _text = '';
    _country = null;
    _apps.clear();
    _action = AddRuleAction.list;
    notifyListeners();
  }

  void back() {
    _step = AddRuleStep.type;
    notifyListeners();
  }

  void setText(String text) {
    _text = text;
    notifyListeners();
  }

  void pickCountry(String code) {
    _country = code;
    notifyListeners();
  }

  void toggleApp(String value) {
    if (!_apps.remove(value)) _apps.add(value);
    notifyListeners();
  }

  void setAction(AddRuleAction action) {
    _action = action;
    notifyListeners();
  }

  /// Writes every value; the first refusal stops it and comes last.
  Future<List<Result<void, RepositoryFailure>>> add(
    StandardRoutingEditor editor,
  ) async {
    final writes = <Result<void, RepositoryFailure>>[];
    for (final value in values) {
      final written = await editor.add(
        kind: kind,
        value: value,
        outcome: outcome,
      );
      writes.add(written);
      if (written is Err) break;
    }
    return writes;
  }
}
