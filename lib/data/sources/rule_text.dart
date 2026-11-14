// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import 'rule_values.dart';

/// The word a text line leads with for an outcome: the outbound's name as the
/// table writes it, `block` for [RuleOutcome.reject]. A [RuleOutcome.route]
/// rule names a target a line cannot hold, so it has no word.
String? outboundWord(RuleOutcome outcome) => switch (outcome) {
  RuleOutcome.proxy => 'proxy',
  RuleOutcome.direct => 'direct',
  RuleOutcome.reject => 'block',
  RuleOutcome.route => null,
};

RuleOutcome? _outcomeOfWord(String word) {
  for (final outcome in RuleOutcome.values) {
    if (outboundWord(outcome) == word) return outcome;
  }
  return null;
}

/// One rule serialised as the text view draws it: `<outbound> <matcher>`. The
/// matcher is `<kind>:<value>` with the [RuleKind] name the parser reads back —
/// never the localized label — and a bare address or block for [RuleKind.ip].
/// A [RuleOutcome.route] rule has no line.
String? formatRuleLine(RuleOutcome outcome, RuleKind kind, String value) {
  final word = outboundWord(outcome);
  if (word == null) return null;
  final matcher = kind == RuleKind.ip ? value : '${kind.name}:$value';
  return '$word $matcher';
}

/// The rules as the text view holds them: a line per rule in the order the
/// list holds them, rules that route to a target left out.
String rulesToText(List<RoutingRule> rules) => rules
    .map((rule) => formatRuleLine(rule.outcome, rule.kind, rule.value))
    .nonNulls
    .join('\n');

/// Why a text line could not become a rule. Kept as a code so `data/` carries
/// no user-facing words; `core/l10n/failure_text.dart` turns it into a message.
enum RuleLineFault {
  /// The line's first word is not an outbound.
  unknownOutbound,

  /// The matcher's prefix before its first colon is not a [RuleKind] name, and
  /// the matcher is not a bare address or block either.
  unknownKind,

  /// The value the core would refuse — a comma in a domain, a tag
  /// outside the alphabet, a prefix length the family cannot reach.
  malformedValue,

  /// An `app` rule that blocks: VpnService can route an app but cannot reject
  /// it, the same rule the inline editor withholds.
  appCannotReject,
}

sealed class RuleLineResult {
  const RuleLineResult();
}

final class RuleLineParsed extends RuleLineResult {
  const RuleLineParsed(this.outcome, this.kind, this.value);

  final RuleOutcome outcome;
  final RuleKind kind;
  final String value;
}

/// The offending text is clamped on the way in — it is untrusted text that
/// lands in a message — exactly as [RuleEntryInvalid] clamps a delivered value.
/// For an unknown outbound it is that first word alone, otherwise the line.
final class RuleLineInvalid extends RuleLineResult {
  RuleLineInvalid(String line, this.fault)
    : line = clampedForDisplay(line, maximum: lineLimit);

  static const lineLimit = 64;

  final String line;
  final RuleLineFault fault;
}

/// Reads `<outbound> <matcher>`. The outbound is the first word; the matcher is
/// the rest, split on its **first** colon only, so an IPv6 value keeps the
/// colons that are part of the address. A matcher with no [RuleKind] prefix is
/// read as a bare IP or block. The value must be one the routing core would
/// accept.
RuleLineResult parseRuleLine(String line) {
  final trimmed = line.trim();
  final gap = trimmed.indexOf(RegExp(r'\s'));
  final word = gap < 0 ? trimmed : trimmed.substring(0, gap);
  final outcome = _outcomeOfWord(word);
  if (outcome == null) {
    return RuleLineInvalid(word, RuleLineFault.unknownOutbound);
  }

  final matcher = gap < 0 ? '' : trimmed.substring(gap).trim();
  final colon = matcher.indexOf(':');
  final named =
      colon <= 0 ? null : _kindByName(matcher.substring(0, colon).trim());
  final RuleKind kind;
  final String value;
  if (named != null) {
    kind = named;
    value = matcher.substring(colon + 1).trim();
  } else if (isWellFormedMatcher(RuleKind.ip, matcher)) {
    kind = RuleKind.ip;
    value = matcher;
  } else {
    return RuleLineInvalid(line, RuleLineFault.unknownKind);
  }

  if (!isWellFormedMatcher(kind, value)) {
    return RuleLineInvalid(line, RuleLineFault.malformedValue);
  }
  if (kind == RuleKind.app && outcome == RuleOutcome.reject) {
    return RuleLineInvalid(line, RuleLineFault.appCannotReject);
  }
  return RuleLineParsed(outcome, kind, value);
}

class RulesTextResult {
  const RulesTextResult({required this.rules, required this.invalid});

  final List<RuleLineParsed> rules;
  final List<RuleLineInvalid> invalid;
}

/// Parses the whole text. Blank and whitespace-only lines are skipped rather
/// than reported; every other line is a rule or a fault.
RulesTextResult parseRulesText(String text) {
  final rules = <RuleLineParsed>[];
  final invalid = <RuleLineInvalid>[];

  for (final line in text.split('\n')) {
    if (line.trim().isEmpty) continue;
    switch (parseRuleLine(line)) {
      case RuleLineParsed parsed:
        rules.add(parsed);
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
