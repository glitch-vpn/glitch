// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../i18n/translations.g.dart';

/// slang ships no cardinal resolver for these two languages and substitutes a
/// tolerant fallback that prints an error line every time it resolves a plural
/// — once a second for as long as a countdown runs.
const _cardinalResolvers = <String, PluralResolver>{
  'tr': _turkish,
  'zh': _chinese,
};

Future<void> applyPluralResolvers() async {
  for (final entry in _cardinalResolvers.entries) {
    await LocaleSettings.setPluralResolver(
      language: entry.key,
      cardinalResolver: entry.value,
    );
  }
}

String _turkish(
  num n, {
  String? zero,
  String? one,
  String? two,
  String? few,
  String? many,
  String? other,
}) => n == 1 ? one ?? other! : other!;

String _chinese(
  num n, {
  String? zero,
  String? one,
  String? two,
  String? few,
  String? many,
  String? other,
}) => other!;
