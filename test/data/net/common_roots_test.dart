// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/net/common_roots.dart';

import '../../support/console.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the common roots', () {
    final printed = silenceDebugPrint();

    test(
      'are the certificates the file names, and a bare context accepts them',
      () async {
        final data = await rootBundle.load(commonRootsAsset);
        final text = utf8.decode(Uint8List.sublistView(data));
        final certificates = _certificatesNamed(text);

        expect(certificates, hasLength(8));
        expect('-----BEGIN CERTIFICATE-----'.allMatches(text), hasLength(8));
        for (final certificate in certificates) {
          expect(
            sha256.convert(certificate.der).toString(),
            certificate.fingerprint,
            reason: certificate.name,
          );
        }

        await addCommonRoots(
          context: SecurityContext(withTrustedRoots: false),
          bundle: rootBundle,
        );
        expect(printed, isEmpty);
      },
    );

    test('a broken file does not throw', () async {
      await addCommonRoots(
        context: SecurityContext(withTrustedRoots: false),
        bundle: _BytesBundle(utf8.encode('not a certificate')),
      );
      await addCommonRoots(
        context: SecurityContext(withTrustedRoots: false),
        bundle: _UnreadableBundle(),
      );

      expect(printed, hasLength(2));
      for (final line in printed) {
        expect(
          line,
          matches(RegExp(r'^Common roots were not added: [A-Za-z0-9_]+$')),
        );
      }
    });
  });
}

final class _NamedCertificate {
  _NamedCertificate(this.name, this.fingerprint, this.der);

  final String name;
  final String fingerprint;
  final Uint8List der;
}

/// A name comment, the fingerprint comment under it, then one certificate.
List<_NamedCertificate> _certificatesNamed(String text) {
  final lines = const LineSplitter().convert(text);
  final certificates = <_NamedCertificate>[];
  final nameLine = RegExp(r'^# (.+)$');
  final fingerprintLine = RegExp(r'^# ([0-9a-f]{64})$');
  var index = 0;
  while (index < lines.length) {
    final name = nameLine.firstMatch(lines[index]);
    final fingerprint =
        index + 1 < lines.length
            ? fingerprintLine.firstMatch(lines[index + 1])
            : null;
    if (name == null ||
        fingerprint == null ||
        RegExp(r'^[0-9a-f]{64}$').hasMatch(name.group(1)!)) {
      index++;
      continue;
    }
    index += 2;
    expect(lines[index], '-----BEGIN CERTIFICATE-----');
    final body = StringBuffer();
    index++;
    while (lines[index] != '-----END CERTIFICATE-----') {
      body.write(lines[index]);
      index++;
    }
    index++;
    certificates.add(
      _NamedCertificate(
        name.group(1)!,
        fingerprint.group(1)!,
        base64.decode(body.toString()),
      ),
    );
  }
  return certificates;
}

final class _BytesBundle extends AssetBundle {
  _BytesBundle(this.bytes);

  final List<int> bytes;

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(bytes));
}

final class _UnreadableBundle extends AssetBundle {
  @override
  Future<ByteData> load(String key) async => throw StateError('unreadable');
}
