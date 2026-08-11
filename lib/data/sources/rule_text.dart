// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import 'rule_values.dart';

/// One rule serialised as the text view draws it: `<kind>:<value>`, where the
/// kind is the [RuleKind] name the parser reads back — never the localized
/// label, which differs (`ip/cidr` for [RuleKind.ip]).
String formatRuleLine(RuleKind kind, String value) => '${kind.name}:$value';

/// The rules of one [outcome], one per line, in the order the list holds them.
String rulesToText(List<RoutingRule> rules, RuleOutcome outcome) => rules
    .where((rule) => rule.outcome == outcome)
    .map((rule) => formatRuleLine(rule.kind, rule.value))
    .join('\n');

/// Why a text line could not become a rule. Kept as a code so `data/` carries
/// no user-facing words; `core/l10n/failure_text.dart` turns it into a message.
enum RuleLineFault {
  /// The prefix before the first colon is not a [RuleKind] name, or there is
  /// no colon at all.
  unknownKind,

  /// The value the core would refuse — a comma the bucket re-splits on, a tag
  /// outside the alphabet, a prefix length the family cannot reach.
  malformedValue,

  /// An `app` rule under the block section: VpnService can route an app but
  /// cannot reject it, the same rule the inline editor withholds.
  appCannotReject,
}

sealed class RuleLineResult {
  const RuleLineResult();
}

final class RuleLineParsed extends RuleLineResult {
  const RuleLineParsed(this.kind, this.value);

  final RuleKind kind;
  final String value;
}

/// The offending line is clamped on the way in — it is untrusted text that
/// lands in a toast — exactly as [RuleEntryInvalid] clamps a delivered value.
final class RuleLineInvalid extends RuleLineResult {
  RuleLineInvalid(String line, this.fault)
    : line = clampedForDisplay(line, maximum: lineLimit);

  static const lineLimit = 64;

  final String line;
  final RuleLineFault fault;
}

/// Splits on the **first** colon only, so an IPv6 value keeps the colons that
/// are part of the address (`ip:2001:db8::1`). The prefix must name a
/// [RuleKind]; the value must be one the routing core would accept.
RuleLineResult parseRuleLine(String line) {
  final trimmed = line.trim();
  final colon = trimmed.indexOf(':');
  if (colon <= 0) return RuleLineInvalid(line, RuleLineFault.unknownKind);

  final kind = _kindByName(trimmed.substring(0, colon).trim());
  if (kind == null) return RuleLineInvalid(line, RuleLineFault.unknownKind);

  final value = trimmed.substring(colon + 1).trim();
  if (!isWellFormedMatcher(kind, value)) {
    return RuleLineInvalid(line, RuleLineFault.malformedValue);
  }
  return RuleLineParsed(kind, value);
}

class RulesTextResult {
  const RulesTextResult({required this.rules, required this.invalid});

  final List<RuleLineParsed> rules;
  final List<RuleLineInvalid> invalid;
}

/// Parses a whole section for [outcome]. Blank and whitespace-only lines are
/// skipped rather than reported; every other line is a rule or a fault. An
/// `app` line under [RuleOutcome.reject] is a fault here, mirroring the inline
/// editor, though the repository would refuse it in any case.
RulesTextResult parseRulesText(String text, RuleOutcome outcome) {
  final rules = <RuleLineParsed>[];
  final invalid = <RuleLineInvalid>[];

  for (final line in text.split('\n')) {
    if (line.trim().isEmpty) continue;
    switch (parseRuleLine(line)) {
      case RuleLineParsed parsed:
        if (parsed.kind == RuleKind.app && outcome == RuleOutcome.reject) {
          invalid.add(RuleLineInvalid(line, RuleLineFault.appCannotReject));
        } else {
          rules.add(parsed);
        }
      case RuleLineInvalid invalidLine:
        invalid.add(invalidLine);
    }
  }

  return RulesTextResult(rules: rules, invalid: invalid);
}

RuleKind? _kindByName(String name) {
  for (final kind in RuleKind.values) {
    if (kind.name == name) return kind;
  }
  return null;
}
