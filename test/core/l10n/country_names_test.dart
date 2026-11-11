// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/l10n/country_names.dart';

void main() {
  test('names a country in each of the six languages', () {
    expect(countryName('NL', const Locale('en')), 'Netherlands');
    expect(countryName('NL', const Locale('ru')), 'Нидерланды');
    expect(countryName('NL', const Locale('tr')), 'Hollanda');
    expect(countryName('NL', const Locale('zh')), '荷兰');
    expect(countryName('NL', const Locale('es')), 'Países Bajos');
    expect(countryName('NL', const Locale('de')), 'Niederlande');
  });

  test('reads a lowercase code', () {
    expect(countryName('de', const Locale('en')), 'Germany');
  });

  test('a code the names lack stands for itself', () {
    expect(countryName('xx', const Locale('en')), 'XX');
  });

  test('a language outside the six reads in English', () {
    expect(countryName('NL', const Locale('fr')), 'Netherlands');
  });
}
