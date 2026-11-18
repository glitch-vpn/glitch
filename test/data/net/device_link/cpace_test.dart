// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/net/device_link/cpace.dart';

Uint8List _hex(String text) {
  final clean = text.replaceAll(RegExp(r'\s'), '');
  return Uint8List.fromList([
    for (var index = 0; index < clean.length; index += 2)
      int.parse(clean.substring(index, index + 2), radix: 16),
  ]);
}

String _toHex(List<int> bytes) =>
    bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

List<int> _ascii(String text) => text.codeUnits;

// draft-irtf-cfrg-cpace-21, appendix B.1: CPACE-X25519-SHA512.
final _prs = _ascii('Password');
final _channelIdentifier = _hex(
  '0b415f696e69746961746f720b425f726573706f6e646572',
);
final _sessionId = _hex('7e4b4791d6a8ef019b936c79fb7f2c57');
final _scalarA = _hex(
  '21b4f4bd9e64ed355c3eb676a28ebedaf6d8f17bdc365995b319097153044080',
);
final _scalarB = _hex(
  '848b0779ff415f0af4ea14df9dd1d3c29ac41d836c7808896c4eba19c51ac40a',
);

void main() {
  group('string utilities (A.1)', () {
    test('a length of 127 or less is one byte and more is LEB128', () {
      expect(_toHex(prependLength(<int>[])), '00');
      expect(_toHex(prependLength(_ascii('1234'))), '0431323334');
      expect(prependLength(Uint8List(200)).take(2).toList(), [0xc8, 0x01]);
    });

    test('lv_cat prefixes each part with its length', () {
      expect(
        _toHex(
          lengthValueConcatenation([
            _ascii('1234'),
            _ascii('5'),
            <int>[],
            _ascii('678'),
          ]),
        ),
        '043132333401350003363738',
      );
    });

    test('the initiator-responder transcript joins both messages', () {
      expect(
        _toHex(
          transcriptInitiatorResponder(
            initiatorShare: _ascii('123'),
            initiatorAssociatedData: _ascii('PartyA'),
            responderShare: _ascii('234'),
            responderAssociatedData: _ascii('PartyB'),
          ),
        ),
        '03313233065061727479410332333406506172747942',
      );
    });
  });

  group('CPACE-X25519-SHA512 test vectors (B.1)', () {
    late Uint8List generator;

    setUp(() {
      generator = calculateGenerator(
        passwordRelatedString: _prs,
        channelIdentifier: _channelIdentifier,
        sessionId: _sessionId,
      );
    });

    test('the generator string pads PRS to the first hash block', () {
      final text = generatorString(
        passwordRelatedString: _prs,
        channelIdentifier: _channelIdentifier,
        sessionId: _sessionId,
      );
      expect(text.length, 170);
      expect(
        _toHex(text),
        '0843506163653235350850617373776f72646d000000000000000000'
        '00000000000000000000000000000000000000000000000000000000'
        '00000000000000000000000000000000000000000000000000000000'
        '00000000000000000000000000000000000000000000000000000000'
        '00000000000000000000000000000000180b415f696e69746961746f'
        '720b425f726573706f6e646572107e4b4791d6a8ef019b936c79fb7f'
        '2c57',
      );
    });

    test('the generator is the Elligator2 image of the hashed string', () {
      expect(
        _toHex(generator),
        'd04bf6d41f6a289632a2e929fa29bebd51092512a7829fdde7d314b62f05a73f',
      );
    });

    test('message from A and from B', () async {
      expect(
        _toHex(await publicShare(scalar: _scalarA, generator: generator)),
        '1d13c89278cdadd826f6d8d7f887701430f8380ddc17611cdd6dc989ce0c9f32',
      );
      expect(
        _toHex(await publicShare(scalar: _scalarB, generator: generator)),
        '248cccf6d5cdc3646f0ad593f9e6cef4e69d4945f8372e623512ecea32185623',
      );
    });

    test('secret point K, from either side', () async {
      final shareA = await publicShare(scalar: _scalarA, generator: generator);
      final shareB = await publicShare(scalar: _scalarB, generator: generator);
      const expected =
          '5b067effbdc0b2a0e1d907b21ebb25cfedb96a852179a847c37e43ee71322c6b';
      expect(_toHex(await scalarMultiply(_scalarA, shareB)), expected);
      expect(_toHex(await scalarMultiply(_scalarB, shareA)), expected);
    });

    test('ISK, initiator and responder', () async {
      final shareA = await publicShare(scalar: _scalarA, generator: generator);
      final shareB = await publicShare(scalar: _scalarB, generator: generator);
      final transcript = transcriptInitiatorResponder(
        initiatorShare: shareA,
        initiatorAssociatedData: _ascii('ADa'),
        responderShare: shareB,
        responderAssociatedData: _ascii('ADb'),
      );
      expect(
        _toHex(transcript),
        '201d13c89278cdadd826f6d8d7f887701430f8380ddc17611cdd6dc9'
        '89ce0c9f320341446120248cccf6d5cdc3646f0ad593f9e6cef4e69d'
        '4945f8372e623512ecea3218562303414462',
      );
      const expected =
          '6e19b875f7a561d6b3ca3dbb9ef42ac55de3e717881018204b8922b4'
          'd5e53bb2aa82c300bea7b65d2b671da71922ddf6472301b79bc270ad'
          'fa8bf413285f2263';
      expect(
        _toHex(
          (await intermediateSessionKey(
            ownScalar: _scalarA,
            peerShare: shareB,
            sessionId: _sessionId,
            transcript: transcript,
          ))!,
        ),
        expected,
      );
      expect(
        _toHex(
          (await intermediateSessionKey(
            ownScalar: _scalarB,
            peerShare: shareA,
            sessionId: _sessionId,
            transcript: transcript,
          ))!,
        ),
        expected,
      );
    });
  });

  group('abort conditions (8.2.1)', () {
    final transcript = Uint8List(4);

    Future<Uint8List?> against(List<int> peerShare) => intermediateSessionKey(
      ownScalar: _scalarA,
      peerShare: peerShare,
      sessionId: _sessionId,
      transcript: transcript,
    );

    // Points of order 1, 2, 4 and 8 on the curve and of low order on the
    // twist (the small-subgroup list of RFC 7748's discussion).
    final lowOrderPoints = <String>[
      '0000000000000000000000000000000000000000000000000000000000000000',
      '0100000000000000000000000000000000000000000000000000000000000000',
      'e0eb7a7c3b41b8ae1656e3faf19fc46ada098deb9c32b1fd866205165f49b800',
      '5f9c95bca3508c24b1d0b1559c83ef5b04445cc4581c8e86d8224eddd09f1157',
      'ecffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f',
    ];

    for (final point in lowOrderPoints) {
      test('a low-order share aborts: ${point.substring(0, 8)}', () async {
        expect(await against(_hex(point)), isNull);
      });
    }

    test('a non-canonical encoding of a low-order point aborts', () async {
      expect(
        await against(
          _hex(
            '0000000000000000000000000000000000000000000000000000000000000080',
          ),
        ),
        isNull,
      );
      expect(
        await against(
          _hex(
            '0100000000000000000000000000000000000000000000000000000000000080',
          ),
        ),
        isNull,
      );
    });

    test('bit 255 of an honest share is ignored', () async {
      final generator = calculateGenerator(
        passwordRelatedString: _prs,
        channelIdentifier: _channelIdentifier,
        sessionId: _sessionId,
      );
      final share = await publicShare(scalar: _scalarB, generator: generator);
      final flipped = Uint8List.fromList(share)..[31] |= 0x80;
      expect(
        await scalarMultiply(_scalarA, flipped),
        await scalarMultiply(_scalarA, share),
      );
    });
  });
}
