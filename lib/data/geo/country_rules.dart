// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../db/tables.dart' show RuleKind;

/// A country's two-letter code, lower-cased, as its `geoip:` tag spells it.
final countryCodePattern = RegExp(r'^[a-z]{2}$');

/// The rules that take the sites of a country by name, for the countries the
/// Add rule wizard offers: the category the carried geosite file has for it,
/// which holds the country's top-level domains too, else those domains
/// themselves, which need no file. A non-Latin one is in punycode, the only
/// spelling of a site's name both engines meet.
///
/// Any other two-letter code is a category of whatever its file means by it.
const countrySiteRules = <String, List<(RuleKind, String)>>{
  'ru': [(RuleKind.geosite, 'category-ru')],
  'cn': [(RuleKind.geosite, 'cn')],
  'ir': [(RuleKind.geosite, 'category-ir')],
  'tr': [(RuleKind.domain, 'tr')],
  'by': [(RuleKind.domain, 'by'), (RuleKind.domain, 'xn--90ais')],
  'kz': [(RuleKind.domain, 'kz'), (RuleKind.domain, 'xn--80ao21a')],
  'uz': [(RuleKind.domain, 'uz')],
  'tm': [(RuleKind.geosite, 'category-tm')],
  'ae': [(RuleKind.domain, 'ae'), (RuleKind.domain, 'xn--mgbaam7a8h')],
  'sa': [(RuleKind.domain, 'sa'), (RuleKind.domain, 'xn--mgberp4a5d4ar')],
  'pk': [(RuleKind.domain, 'pk'), (RuleKind.domain, 'xn--mgbai9azgqp6j')],
  'eg': [(RuleKind.domain, 'eg'), (RuleKind.domain, 'xn--wgbh1c')],
  'vn': [(RuleKind.domain, 'vn')],
  'mm': [(RuleKind.domain, 'mm')],
  'de': [(RuleKind.domain, 'de')],
};
