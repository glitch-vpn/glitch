// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/geo/geo_file_tags.dart';

void main() {
  group('geoNamespaceOf', () {
    test('takes 128 bits of the digest', () {
      final sha = 'abcdef0123456789' * 4;

      expect(geoNamespaceOf(sha), 'gabcdef0123456789abcdef0123456789_');
    });
  });

  // As the pinned engines word them, asked with files made for it.
  group('refusedGeoNamespace', () {
    const namespace = 'g0123456789abcdef0123456789abcdef_';
    const site = 'GEOSITE,${namespace}ads,DIRECT';
    const ip = 'GEOIP,${namespace}ru,DIRECT,no-resolve';
    String mihomo(String rule, String error) =>
        '[mihomo] Failed to start: [mihomo] config build: rules[1] [$rule] '
        'error: $error';
    String xray(String error) =>
        '[Xray] Failed to start: [Xray] Core init failed: common/geodata: '
        '$error';
    final code = namespace.toUpperCase();

    for (final (name, reason) in [
      (
        'an expression',
        mihomo(site, 'load GeoSite data error, error parsing regexp: `ads(`'),
      ),
      (
        'a domain',
        mihomo(site, 'load GeoSite data error, invalid domain "": empty'),
      ),
      (
        'a domain that quotes an error of its own',
        mihomo(
          site,
          'load GeoSite data error, invalid domain "+.failed to open file.": '
          'trailing dot is not allowed',
        ),
      ),
      (
        'a text of the sites',
        mihomo(
          site,
          'load GeoSite data error, failed to decode geodata file: '
          'geosite.dat, base error: string field contains invalid UTF-8',
        ),
      ),
      (
        'the frame of the addresses',
        mihomo(
          ip,
          '[GeoIP] failed to decode geodata file: geoip.dat, base error: '
          'proto: cannot parse invalid wire-format data',
        ),
      ),
      (
        'an address',
        mihomo(ip, '[GeoIP] error when loading GeoIP: invalid IP: h'),
      ),
      (
        'an address of an inverse rule',
        mihomo(
          'GEOIP,!${namespace}ru,DIRECT',
          '[GeoIP] error when loading GeoIP: not valid ipcidr range',
        ),
      ),
      (
        'the sites on xray',
        xray('error unmarshal Site in geosite.dat:${code}ADS > unexpected EOF'),
      ),
      (
        'the addresses on xray',
        xray('error unmarshal IP in geoip.dat:${code}RU > proto: cannot parse'),
      ),
    ]) {
      test('names the file blamed for $name', () {
        expect(refusedGeoNamespace(reason), namespace);
      });
    }

    for (final (name, reason) in [
      (
        'mihomo could not open',
        mihomo(
          site,
          'load GeoSite data error, failed to decode geodata file: '
          'geosite.dat, base error: failed to open file: geosite.dat',
        ),
      ),
      (
        'mihomo found no list in',
        mihomo(
          site,
          'load GeoSite data error, failed to decode geodata file: '
          'geosite.dat, base error: list ${namespace}ads not found in geosite.dat',
        ),
      ),
      (
        'xray could not open',
        xray('failed to open geosite.dat > open geosite.dat: denied'),
      ),
      (
        'xray found no list in',
        xray('failed to check code ${code}ADS from geosite.dat > EOF'),
      ),
      ('nothing was said of', '[Xray] Failed to start: no server'),
    ]) {
      test('blames no file that $name', () {
        expect(refusedGeoNamespace(reason), isNull);
      });
    }
  });

  group('isGeoCodeTag', () {
    test('takes ASCII letters, digits, underscore, bang and hyphen', () {
      expect(isGeoCodeTag('geolocation-!cn'), isTrue);
      expect(isGeoCodeTag('Category_RU9'), isTrue);
    });

    test('refuses anything else, an empty tag and a long one', () {
      expect(isGeoCodeTag(''), isFalse);
      expect(isGeoCodeTag('bad.tag'), isFalse);
      expect(isGeoCodeTag('Kx'), isFalse);
      expect(isGeoCodeTag('a' * 94), isFalse);
    });

    test('keeps a code under 128 bytes with its namespace in front', () {
      final code = '${geoNamespaceOf('0' * 64)}${'a' * 93}';

      expect(isGeoCodeTag('a' * 93), isTrue);
      expect(code.length, lessThan(128));
    });
  });

  group('indexOfNamespaceClash', () {
    test('finds the file whose namespace another content already holds', () {
      expect(
        indexOfNamespaceClash([
          (namespace: 'g1_', sha256: 'aa'),
          (namespace: 'g2_', sha256: 'bb'),
          (namespace: 'g1_', sha256: 'cc'),
        ]),
        2,
      );
    });

    test('lets two files of one content share a namespace', () {
      expect(
        indexOfNamespaceClash([
          (namespace: 'g1_', sha256: 'aa'),
          (namespace: 'g1_', sha256: 'aa'),
        ]),
        isNull,
      );
    });
  });
}
