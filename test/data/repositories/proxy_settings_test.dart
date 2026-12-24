// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';

void main() {
  group('a port', () {
    test('is accepted from 1024 to 65535', () {
      expect(isValidProxyPort(1024), isTrue);
      expect(isValidProxyPort(10808), isTrue);
      expect(isValidProxyPort(65535), isTrue);
    });

    test('is refused below 1024 and above 65535', () {
      expect(isValidProxyPort(1023), isFalse);
      expect(isValidProxyPort(0), isFalse);
      expect(isValidProxyPort(-1), isFalse);
      expect(isValidProxyPort(65536), isFalse);
    });
  });

  group('a login and a password', () {
    test('may hold what a URL leaves as it is', () {
      expect(isValidProxyCredential('Az09-._~'), isTrue);
    });

    test('are their own percent-encoding', () {
      const value = 'Az09-._~';

      expect(Uri.encodeComponent(value), value);
    });

    test('hold no character a field separator, a mark or a space could be', () {
      for (final character in [
        ':',
        '&',
        '=',
        '<',
        '>',
        '@',
        '/',
        '?',
        '#',
        '%',
        ' ',
        '\t',
        '\n',
        '\u0000',
        r'$',
        '+',
        ',',
        ';',
        '!',
        "'",
        '(',
        ')',
        '*',
        'ä',
        '密',
      ]) {
        expect(
          isValidProxyCredential('ab${character}cd'),
          isFalse,
          reason: character,
        );
        expect(isProxyCredentialCharacter(character.codeUnitAt(0)), isFalse);
      }
    });

    test('are refused empty', () {
      expect(isValidProxyCredential(''), isFalse);
    });

    test('are held to the 255 bytes SOCKS5 carries', () {
      expect(isValidProxyCredential('a' * 255), isTrue);
      expect(isValidProxyCredential('a' * 256), isFalse);
    });

    test('print no value, as a pair or in the settings', () {
      const credentials = ProxyCredentials(login: 'alice', password: 's3cret');
      const settings = ProxySettings(login: 'alice', password: 's3cret');

      expect('$credentials', isNot(contains('alice')));
      expect('$credentials', isNot(contains('s3cret')));
      expect('$settings', isNot(contains('alice')));
      expect('$settings', isNot(contains('s3cret')));
    });

    test('compare by value', () {
      expect(
        const ProxyCredentials(login: 'a', password: 'b'),
        const ProxyCredentials(login: 'a', password: 'b'),
      );
      expect(
        const ProxyCredentials(login: 'a', password: 'b'),
        isNot(const ProxyCredentials(login: 'a', password: 'c')),
      );
    });
  });

  group('minting', () {
    test('makes a login that holds a digit and is no ordinary word', () {
      final random = Random(7);
      for (var i = 0; i < 200; i++) {
        final login = mintProxyLogin(random: random);

        expect(login, hasLength(12));
        expect(login, matches(RegExp(r'\d')));
        expect(isValidProxyCredential(login), isTrue);
      }
    });

    test('makes a password a proxy accepts, from the same alphabet', () {
      final password = mintProxyPassword(random: Random(3));

      expect(password, hasLength(16));
      expect(password, matches(RegExp(r'^[a-z0-9]+$')));
      expect(isValidProxyCredential(password), isTrue);
    });

    test('draws anew each time when no source is handed in', () {
      expect(mintProxyLogin(), isNot(mintProxyLogin()));
      expect(mintProxyPassword(), isNot(mintProxyPassword()));
    });
  });

  group('the running session', () {
    test('round-trips through its stored text', () {
      const session = SessionProxy(mode: ConnectionMode.proxy, port: 10808);

      expect(SessionProxy.decode(session.encode()), session);
      expect(
        SessionProxy.decode(
          const SessionProxy(
            mode: ConnectionMode.systemProxy,
            port: 2000,
          ).encode(),
        )?.mode,
        ConnectionMode.systemProxy,
      );
    });

    test('finds its login in the settings again and stores none of it', () {
      const session = SessionProxy.withReportedLogin(
        mode: ConnectionMode.proxy,
        port: 10808,
        credentials: ProxyCredentials(login: 'reader12', password: 'sample'),
      );
      final stored = session.encode()!;
      expect(stored, isNot(contains('reader12')));
      expect(stored, isNot(contains('sample')));

      final restored = SessionProxy.decode(stored)!;
      expect(restored.canCopyUrl, isFalse);
      expect(restored.encode(), stored);
      expect(
        restored.withLoginOf(
          const ProxySettings(login: 'reader12', password: 'sample'),
        ),
        session,
      );
      for (final changed in const [
        ProxySettings(login: 'reader12', password: 'another'),
        ProxySettings(),
      ]) {
        expect(restored.withLoginOf(changed).credentials, isNull);
        expect(restored.withLoginOf(changed).canCopyUrl, isFalse);
      }
    });

    test('is known to ask no login after a restore too', () {
      const session = SessionProxy.withReportedLogin(
        mode: ConnectionMode.proxy,
        port: 10808,
        credentials: null,
      );
      const settings = ProxySettings(login: 'reader12', password: 'sample');

      expect(
        SessionProxy.decode(session.encode())!.withLoginOf(settings),
        session,
      );
      const unreported = SessionProxy(mode: ConnectionMode.proxy, port: 10808);
      expect(
        SessionProxy.decode(
          unreported.encode(),
        )!.withLoginOf(settings).canCopyUrl,
        isFalse,
      );
    });

    test('a line that prints it names neither the login nor the password', () {
      const credentials = ProxyCredentials(
        login: 'reader12',
        password: 'sample-secret-1',
      );
      final printed =
          '${const SessionProxy.withReportedLogin(mode: ConnectionMode.proxy, port: 10808, credentials: credentials)} $credentials';
      expect(printed, isNot(contains(credentials.login)));
      expect(printed, isNot(contains(credentials.password)));
    });

    test('reads as no session when what is stored is not one', () {
      for (final stored in [
        null,
        'not json',
        '[]',
        '{"mode":"vpn","port":10808}',
        '{"mode":"other","port":10808}',
        '{"mode":"proxy","port":80}',
        '{"mode":"proxy","port":"10808"}',
        '{"mode":"proxy"}',
      ]) {
        expect(SessionProxy.decode(stored), isNull, reason: '$stored');
      }
    });
  });
}
