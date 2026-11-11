// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui';

import 'package:common_locale_data/de.dart';
import 'package:common_locale_data/en.dart';
import 'package:common_locale_data/es.dart';
import 'package:common_locale_data/ru.dart';
import 'package:common_locale_data/tr.dart';
import 'package:common_locale_data/zh.dart';

final CommonLocaleData _english = CommonLocaleDataEn();

final Map<String, CommonLocaleData> _byLanguage = {
  'en': _english,
  'ru': CommonLocaleDataRu(),
  'tr': CommonLocaleDataTr(),
  'zh': CommonLocaleDataZh(),
  'es': CommonLocaleDataEs(),
  'de': CommonLocaleDataDe(),
};

/// What a country is called in [locale], from its ISO 3166-1 alpha-2 [code];
/// a code the names lack stands for itself.
String countryName(String code, Locale locale) {
  final upper = code.toUpperCase();
  final names = _byLanguage[locale.languageCode] ?? _english;
  return names.territories[upper]?.name ?? upper;
}
