// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../../data/db/tables.dart';
import '../../../data/sources/rule_text.dart';
import '../../../data/sources/rule_values.dart';

/// What the rules table's input reads from a line the user typed: a prefix the
/// core knows (`geosite:`, `ip:`) names the kind, anything else is a domain, or
/// an address when it reads as one.
class TypedRule {
  const TypedRule({required this.kind, required this.value});

  final RuleKind kind;
  final String value;

  /// Whether the core would take it.
  bool get isValid => isWellFormedMatcher(kind, value);

  MatcherFault? get fault => matcherFault(kind, value);
}

TypedRule? readTypedRule(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  if (parseRuleLine(trimmed) case RuleLineParsed(:final kind, :final value)) {
    return TypedRule(kind: kind, value: value);
  }
  final colon = trimmed.indexOf(':');
  if (colon > 0) {
    final prefix = trimmed.substring(0, colon).trim();
    for (final kind in RuleKind.values) {
      if (kind.name == prefix) {
        return TypedRule(
          kind: kind,
          value: trimmed.substring(colon + 1).trim(),
        );
      }
    }
  }
  if (isWellFormedMatcher(RuleKind.ip, trimmed)) {
    return TypedRule(kind: RuleKind.ip, value: trimmed);
  }
  return TypedRule(kind: RuleKind.domain, value: trimmed);
}
