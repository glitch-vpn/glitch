// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'link_channel.dart';
import 'link_failure.dart';

/// How many characters of a device's name the other end shows.
const maximumNameCharacters = 48;

/// What a device name may weigh on the wire, before and after cleaning: the
/// name is shown on the other device.
const maximumNameBytes = 256;

// Controls, and the format characters that reorder or hide text (bidi
// overrides, zero-width joiners), can make a name read as another one.
final _unprintable = RegExp(r'[\p{Cc}\p{Cf}\p{Zl}\p{Zp}\s]+', unicode: true);

/// A device's name as it is shown: unprintable characters and runs of
/// whitespace become one space, the ends are trimmed, and it is cut to
/// [maximumNameCharacters]. A name is the peer's word, so the same cleaning
/// reads what arrives. May be empty.
String cleanLinkName(String name) {
  final cleaned = name.replaceAll(_unprintable, ' ').trim();
  final characters = cleaned.runes.toList();
  if (characters.length <= maximumNameCharacters) return cleaned;
  return String.fromCharCodes(characters.take(maximumNameCharacters)).trim();
}

/// Sends this end's name inside the encrypted channel under [purpose].
Future<void> sendLinkName(
  LinkWire wire,
  LinkSession session,
  LinkKeyPurpose purpose,
  String name,
) async => wire.write(
  await session.sealFrame(
    purpose,
    Uint8List.fromList(utf8.encode(cleanLinkName(name))),
    limit: maximumNameBytes,
  ),
);

/// Reads the peer's name. One over [maximumNameBytes] is a peer out of turn.
Future<String> readLinkName(
  LinkWire wire,
  LinkSession session,
  LinkKeyPurpose purpose,
) async {
  try {
    final bytes = await session.readFrame(
      wire,
      purpose,
      limit: maximumNameBytes,
    );
    return cleanLinkName(utf8.decode(bytes, allowMalformed: true));
  } on LinkPayloadTooLarge {
    throw const LinkClosed();
  }
}

// The same name is `DEVICE_CHANNEL` in `MainActivity.kt`.
const _channel = MethodChannel('io.github.glitchvpn/device');

/// The name the platform holds for this device: Android's device name, the
/// one a user sets in Settings (the model when there is none), and a
/// computer's own name elsewhere. Empty when the platform cannot say.
Future<String> platformDeviceName({
  String Function() computerName = _computerName,
}) async {
  if (defaultTargetPlatform != TargetPlatform.android) {
    return cleanLinkName(computerName());
  }
  try {
    return cleanLinkName(
      await _channel.invokeMethod<String>('deviceName') ?? '',
    );
  } on PlatformException {
    return '';
  } on MissingPluginException {
    return '';
  }
}

String _computerName() =>
    Platform.environment['COMPUTERNAME'] ?? Platform.localHostname;
