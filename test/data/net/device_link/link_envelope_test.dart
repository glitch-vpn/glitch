// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/net/device_link/link_envelope.dart';

void main() {
  test('each kind reads back with the body as it was written', () {
    final body = Uint8List.fromList([0, 10, 255, 10, 7]);

    for (final kind in LinkDocumentKind.values) {
      final read = readLinkEnvelope(writeLinkEnvelope(kind, body));

      expect(read?.kind, kind);
      expect(read?.body, body);
    }
  });

  test('an empty body reads as an empty body', () {
    final read = readLinkEnvelope(
      writeLinkEnvelope(LinkDocumentKind.logs, const []),
    );

    expect(read?.kind, LinkDocumentKind.logs);
    expect(read?.body, isEmpty);
  });

  test('bytes without a known kind and a line feed are not an envelope', () {
    for (final bytes in [
      Uint8List(0),
      Uint8List.fromList('logs'.codeUnits),
      Uint8List.fromList('log\nx'.codeUnits),
      Uint8List.fromList('reports\nx'.codeUnits),
      Uint8List.fromList('\nlogs'.codeUnits),
      Uint8List.fromList('${'a' * 100}\nx'.codeUnits),
    ]) {
      expect(readLinkEnvelope(bytes), isNull);
    }
  });
}
