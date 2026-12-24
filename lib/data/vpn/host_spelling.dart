// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart' show percentDecoded;

/// [host] in the one spelling its others compare by: lower case, percent
/// escapes read, each label outside ASCII in punycode. An IPv6 literal, whose
/// `%` starts a zone, is only lowered.
String asciiHost(String host) {
  final lowered = host.toLowerCase();
  if (!_outsidePlainHost.hasMatch(lowered) || lowered.contains(':')) {
    return lowered;
  }
  return percentDecoded(
    lowered,
  ).toLowerCase().split('.').map(_asciiLabel).join('.');
}

final _outsidePlainHost = RegExp(r'[%\u0080-\uFFFF]');
final _outsideAscii = RegExp(r'[\u0080-\uFFFF]');

/// The most characters DNS carries in a label. A longer one names no host and
/// stays as written, which also bounds the encoding's quadratic cost.
const _longestLabel = 63;

String _asciiLabel(String label) {
  if (!_outsideAscii.hasMatch(label) || label.length > 2 * _longestLabel) {
    return label;
  }
  return 'xn--${_punycode(label.runes.toList())}';
}

/// RFC 3492's encoder, with its parameters for host names.
String _punycode(List<int> runes) {
  const base = 36, lowestThreshold = 1, highestThreshold = 26;
  final encoded = StringBuffer();
  final basicRunes = runes.where((rune) => rune < 0x80);
  encoded.write(String.fromCharCodes(basicRunes));
  final basicCount = basicRunes.length;
  if (basicCount > 0) encoded.write('-');

  var handledCount = basicCount;
  var threshold = 0x80;
  var delta = 0;
  var bias = 72;
  while (handledCount < runes.length) {
    final nextRune = runes
        .where((rune) => rune >= threshold)
        .reduce((lowest, rune) => rune < lowest ? rune : lowest);
    delta += (nextRune - threshold) * (handledCount + 1);
    threshold = nextRune;
    for (final rune in runes) {
      if (rune < threshold) delta++;
      if (rune != threshold) continue;
      var remainder = delta;
      for (var position = base; ; position += base) {
        final digitThreshold = (position - bias).clamp(
          lowestThreshold,
          highestThreshold,
        );
        if (remainder < digitThreshold) break;
        final digitRange = base - digitThreshold;
        encoded.writeCharCode(
          _digit(digitThreshold + (remainder - digitThreshold) % digitRange),
        );
        remainder = (remainder - digitThreshold) ~/ digitRange;
      }
      encoded.writeCharCode(_digit(remainder));
      bias = _adaptedBias(
        delta,
        handledCount + 1,
        isFirst: handledCount == basicCount,
      );
      delta = 0;
      handledCount++;
    }
    delta++;
    threshold++;
  }
  return encoded.toString();
}

int _digit(int value) => value < 26 ? 0x61 + value : 0x30 + value - 26;

int _adaptedBias(int delta, int handledCount, {required bool isFirst}) {
  var scaled = isFirst ? delta ~/ 700 : delta ~/ 2;
  scaled += scaled ~/ handledCount;
  var bias = 0;
  while (scaled > 455) {
    scaled ~/= 35;
    bias += 36;
  }
  return bias + 36 * scaled ~/ (scaled + 38);
}
