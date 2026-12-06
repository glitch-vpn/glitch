// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import '../sources/link_syntax.dart';

/// A second copy of the core's `parseXHTTPExtra`, `validateXHTTPDownload` and
/// `validateEnvironment` (`internal/xrayconfig`), before xray builds the transport.
bool xrayTakesXhttpExtra(String? extra) {
  final written = trimLikeGo(extra ?? '');
  if (written.isEmpty) return true;
  try {
    final Object? document;
    try {
      document = _decodeKeepingMembers(written);
    } on FormatException {
      final decoded = unescapeShareText(written, plusIsSpace: true);
      if (decoded == null) return false;
      return _validDownload(_decodeKeepingMembers(decoded));
    }
    return _validDownload(document);
  } on FormatException {
    return false;
  }
}

bool _validDownload(Object? document) {
  final extra = _readObject(document, null, _XhttpObject.extra);
  final download = extra?['downloadsettings'] as Map<String, Object?>?;
  if (download == null) return true;
  final address = download['address'] as String?;
  final transport = (download['method'] ?? download['network']) as String?;
  if (address == null ||
      trimLikeGo(_withoutBrackets(address)).isEmpty ||
      (download['port'] ?? 0) == 0 ||
      !const {'xhttp', 'splithttp'}.contains(transport?.toLowerCase())) {
    return false;
  }
  return !_hasEnvironmentPort(download);
}

String _withoutBrackets(String address) =>
    address.startsWith('[') && address.endsWith(']')
        ? address.substring(1, address.length - 1)
        : address;

bool _hasEnvironmentPort(_Fields? download) {
  while (download != null) {
    final mask = download['finalmask'] as _Fields?;
    final udp = mask?['udp'] as _Masks?;
    for (final entry in udp?.active ?? const <_Fields?>[]) {
      final type = entry?['type'] as String?;
      final settings = entry?['settings'];
      if (type?.toLowerCase() != 'udphop' ||
          settings is! Map<String, Object?>) {
        continue;
      }
      for (final (name, value) in _members(settings)) {
        if (name == 'remoteports' &&
            value is String &&
            value
                .split(',')
                .any((port) => trimLikeGo(port).startsWith('env:'))) {
          return true;
        }
      }
    }
    final transport =
        (download['xhttpsettings'] ?? download['splithttpsettings'])
            as _Fields?;
    final settings =
        transport != null && transport.containsKey('extra')
            ? _readObject(transport['extra'], null, _XhttpObject.extra)
            : transport;
    download = settings?['downloadsettings'] as _Fields?;
  }
  return false;
}

enum _XhttpObject { extra, download, finalMask, mask }

typedef _Fields = Map<String, Object?>;

class _Masks {
  final _entries = <_Fields?>[];
  var _count = 0;

  Iterable<_Fields?> get active => _entries.take(_count);

  void read(List<Object?> masks) {
    if (masks.isEmpty) _entries.clear();
    for (final (index, mask) in masks.indexed) {
      if (index == _entries.length) _entries.add(null);
      // Go reuses slice elements and leaves a struct untouched by null.
      if (mask != null) {
        _entries[index] = _readObject(mask, _entries[index], _XhttpObject.mask);
      }
    }
    _count = masks.length;
  }
}

const _invalid = FormatException('Invalid XHTTP download settings');

_Fields? _readObject(Object? object, _Fields? previous, _XhttpObject rootKind) {
  if (object == null) return null;
  if (object is! _Fields) throw _invalid;
  final rootFields = previous ?? <String, Object?>{};
  final pendingObjects = [(rootKind, rootFields, _members(object).iterator)];
  while (pendingObjects.isNotEmpty) {
    final (kind, fields, members) = pendingObjects.last;
    if (!members.moveNext()) {
      pendingObjects.removeLast();
      continue;
    }
    final (name, member) = members.current;
    final previousMember = fields[name];
    final nestedKind = switch ((kind, name)) {
      (_XhttpObject.extra, 'downloadsettings') => _XhttpObject.download,
      (_XhttpObject.download, 'xhttpsettings' || 'splithttpsettings') =>
        _XhttpObject.extra,
      (_XhttpObject.download, 'finalmask') => _XhttpObject.finalMask,
      _ => null,
    };
    if (nestedKind != null) {
      if (member == null) {
        fields[name] = null;
      } else if (member is _Fields) {
        final nestedFields = previousMember as _Fields? ?? <String, Object?>{};
        fields[name] = nestedFields;
        pendingObjects.add((
          nestedKind,
          nestedFields,
          _members(member).iterator,
        ));
      } else {
        throw _invalid;
      }
      continue;
    }
    switch ((kind, name)) {
      case (_XhttpObject.download, 'address' || 'network' || 'method'):
        if (member != null && member is! String) throw _invalid;
        if (name == 'address' &&
            member is String &&
            member.startsWith('env:')) {
          throw _invalid;
        }
        fields[name] = member;
      case (_XhttpObject.download, 'port'):
        if (member == null) break;
        final port = member is _JsonInteger ? member.unsignedPort : null;
        if (port == null || (port != 0 && !isValidPort(port))) {
          throw _invalid;
        }
        fields[name] = port;
      case (_XhttpObject.finalMask, 'tcp' || 'udp'):
        if (member == null) {
          fields[name] = null;
        } else if (member is List<Object?>) {
          fields[name] = (previousMember as _Masks? ?? _Masks())..read(member);
        } else {
          throw _invalid;
        }
      case (_XhttpObject.finalMask, 'quicparams'):
        _checkQuicParams(member);
      case (_XhttpObject.mask, 'type'):
        if (member != null && member is! String) throw _invalid;
        if (member != null) fields[name] = member;
      case (_XhttpObject.extra, 'extra'):
      case (_XhttpObject.mask, 'settings'):
        fields[name] = member;
    }
  }
  return rootFields;
}

void _checkQuicParams(Object? object) {
  if (object == null) return;
  if (object is! _Fields) throw _invalid;
  for (final (name, member) in _members(object)) {
    if (member == null) continue;
    final matches = switch (name) {
      'congestion' ||
      'bbrprofile' ||
      'brutalup' ||
      'brutaldown' => member is String,
      'debug' ||
      'brutaldisablelosscompensation' ||
      'disablepathmtudiscovery' ||
      'disablechromeparrot' ||
      'disablegso' ||
      'disablestatelessreset' => member is bool,
      'initstreamreceivewindow' ||
      'maxstreamreceivewindow' ||
      'initconnectionreceivewindow' ||
      'maxconnectionreceivewindow' =>
        member is _JsonInteger && member.fits64Bits(signed: false),
      'maxidletimeout' || 'keepaliveperiod' || 'maxincomingstreams' =>
        member is _JsonInteger && member.fits64Bits(signed: true),
      _ => true,
    };
    if (!matches) throw _invalid;
  }
}

Iterable<(String, Object?)> _members(_Fields object) sync* {
  for (final MapEntry(:key, :value) in object.entries) {
    final name = key
        .substring(0, key.lastIndexOf('#'))
        .replaceAll('\u017f', 's')
        .replaceAll('\u212a', 'k');
    if (name.codeUnits.every((unit) => unit < 128)) {
      yield (name.toLowerCase(), value);
    }
  }
}

class _JsonInteger {
  const _JsonInteger(this.literal);

  final String literal;

  bool get _hasMinus => literal.startsWith('-');

  int? get unsignedPort =>
      !_hasMinus && literal.length <= 5 ? int.parse(literal) : null;

  bool fits64Bits({required bool signed}) {
    if (literal.length > 20 || (!signed && _hasMinus)) return false;
    final bits = BigInt.parse(literal).bitLength;
    return signed ? bits < 64 : bits <= 64;
  }
}

final _jsonMember = RegExp(r'[ \t\r\n]*:');
final _jsonNumber = RegExp(r'-?(?:0|[1-9][0-9]*)(\.[0-9]+)?([eE][+-]?[0-9]+)?');

// A second copy of Go's encoding/json scanner.maxNestingDepth.
const _maximumJsonDepth = 10000;

// Go decodes struct fields in source order, even a member later overwritten.
// Make keys unique and reserve the unsuffixed empty key for exact integers.
Object? _decodeKeepingMembers(String json) {
  final unique = StringBuffer();
  var copied = 0;
  var depth = 0;
  for (var index = 0; index < json.length; index++) {
    final character = json.codeUnitAt(index);
    if (character != 0x22) {
      switch (character) {
        case 0x7b || 0x5b: // { [
          depth++;
          if (depth > _maximumJsonDepth) throw _invalid;
        case 0x7d || 0x5d: // } ]
          depth--;
      }
      if (character == 0x2d || (character >= 0x30 && character <= 0x39)) {
        final number = _jsonNumber.matchAsPrefix(json, index);
        if (number == null) continue;
        if (number[1] == null && number[2] == null) {
          unique.write(json.substring(copied, index));
          unique.write('{"":"${number[0]}"}');
          copied = number.end;
        }
        index = number.end - 1;
      }
      continue;
    }
    index++;
    while (index < json.length && json.codeUnitAt(index) != 0x22) {
      index += json.codeUnitAt(index) == 0x5c ? 2 : 1;
    }
    if (index >= json.length) throw _invalid;
    if (_jsonMember.matchAsPrefix(json, index + 1) != null) {
      unique.write(json.substring(copied, index));
      unique.write('#$index');
      copied = index;
    }
  }
  unique.write(json.substring(copied));
  return jsonDecode(
    unique.toString(),
    reviver:
        (_, member) => switch (member) {
          {'': final String literal} => _JsonInteger(literal),
          _ => member,
        },
  );
}
