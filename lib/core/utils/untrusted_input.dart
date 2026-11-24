// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// The only schemes the app dials or opens on its own. A subscription is free
/// to deliver `file:` or `data:`, and every other check here takes them.
///
/// Interior whitespace and control characters are refused before parsing:
/// `Uri.parse` folds a space, tab or bare CR into the path instead of failing,
/// so `https://host/a vless://…` parses with host `host` and would carry the
/// pasted config — key material — into the dialled address.
bool isFetchableUrl(String value) {
  final address = value.trim();
  if (_urlUnsafe.hasMatch(address)) return false;
  final url = Uri.tryParse(address);
  return url != null &&
      (url.scheme == 'http' || url.scheme == 'https') &&
      url.host.isNotEmpty;
}

final _urlUnsafe = RegExp(
  r'[\u0000-\u0020\u007f-\u00a0\u061c\u1680\u2000-\u200f\u2028-\u202f\u205f-\u2064\u2066-\u2069\u3000\ufeff]',
);

/// Whether [value] names a host on the machine the app runs on or on the network
/// that machine sits in.
///
/// Addresses are read as literals. A public name resolving to a private address
/// still passes, and closing that needs the resolver rather than the string. What
/// the resolver *does* read as a literal is matched though, `inet_aton` forms
/// included: bionic resolves `2130706433` and `0177.0.0.1` to loopback, so a
/// predicate that only understood dotted quads would disagree with the platform
/// about the same text.
///
/// A name that only means something on a LAN is local too: one label (`nas`,
/// which a resolver completes with the network's search domain) and the
/// suffixes in [_lanOnlySuffixes]. A server elsewhere would look such a name up
/// on its own network, or on the public DNS, which is what no caller can allow.
/// A trailing dot and an IPv6 zone id are read past.
bool isLocalHost(String value) {
  final host = _lowercasedHost(value);
  if (host.isEmpty) return false;

  final name = host.endsWith('.') ? host.substring(0, host.length - 1) : host;
  if (name.isEmpty) return false;
  if (_loopbackNames.contains(name)) return true;

  final address = _ipv4Bytes(name) ?? _ipv6Bytes(name);
  if (address != null) return _isLocalAddressBytes(address);
  return _isLanOnlyName(name);
}

bool _isLanOnlyName(String name) {
  if (name.contains(':')) return false;
  if (!name.contains('.')) return true;
  return _lanOnlySuffixes.any(name.endsWith) || name == 'home.arpa';
}

/// The suffixes no public name carries: the ones reserved for local use
/// (`.localhost`, `.local`, `.internal`, `home.arpa`) and the ones routers and
/// corporate networks hand out by habit.
const _lanOnlySuffixes = [
  '.localhost',
  '.local',
  '.localdomain',
  '.lan',
  '.home',
  '.home.arpa',
  '.internal',
  '.intranet',
  '.corp',
  '.private',
];

/// The two spellings that name no address at all and ask for whichever resolvers
/// this network hands out — `dhcp://` by an interface, `system` by the host OS's
/// own set. Both are the user's network by definition, so neither is a resolver
/// a subscription gets to choose.
bool _networkOwned(String value) => switch (value.toLowerCase()) {
  'dhcp' || 'system' || 'system://' || 'dhcp://' => true,
  _ => false,
};

String _unescapedHost(String value) =>
    value.contains('%') ? percentDecoded(value) : value;

String _lowercasedHost(String value) => _unescapedHost(value).toLowerCase();

/// Whether [value] is written in ASCII once its escapes are resolved. The
/// engines map an internationalised host to ASCII before they dial it, and
/// that mapping turns many spellings — circled digits, fullwidth forms, soft
/// hyphens, variation selectors — into the digits of an address. This reads
/// none of them, so a host outside ASCII is one it cannot judge.
///
/// Read before lowering: `İ` and the Kelvin sign lower to plain ASCII letters.
bool isAsciiHost(String value) =>
    !_unescapedHost(value).codeUnits.any((unit) => unit > 0x7f);

bool _isLocalAddressBytes(List<int> address) {
  if (address.length == 4) {
    return switch (address) {
      [0, ...] || [127, ...] || [10, ...] => true,
      [172, final second, ...] when second >= 16 && second <= 31 => true,
      [100, final second, ...] when second >= 64 && second <= 127 => true,
      [192, 168, ...] || [169, 254, ...] => true,
      // The benchmarking block: a TUN adapter's own address and the pools a
      // fake-ip resolver hands out live here.
      [198, 18 || 19, ...] => true,
      _ => false,
    };
  }

  // The NAT64 prefix carries an IPv4 address in its last four bytes, which is
  // the one a gateway dials; its local-use prefix is the user's own network.
  if (address[0] == 0 &&
      address[1] == 0x64 &&
      address[2] == 0xff &&
      address[3] == 0x9b) {
    if (address[4] == 0 && address[5] == 1) return true;
    if (address.getRange(4, 12).every((byte) => byte == 0)) {
      return _isLocalAddressBytes(address.sublist(12));
    }
  }

  // `::ffff:a.b.c.d` and `::a.b.c.d` reach the v4 address they embed, so they
  // are judged as that address rather than as a v6 one.
  final mapped = address.take(10).every((byte) => byte == 0);
  if (mapped && (address[10] == 0xff && address[11] == 0xff)) {
    return _isLocalAddressBytes(address.sublist(12));
  }

  if (address.every((byte) => byte == 0)) return true;
  if (mapped && address[11] == 0 && _isLocalAddressBytes(address.sublist(12))) {
    return true;
  }

  final first = address[0];
  final second = address[1];
  // `fe80::/10` link-local and the deprecated `fec0::/10` site-local.
  return (first == 0xfe && second >= 0x80) || (first & 0xfe) == 0xfc;
}

/// The four forms `inet_aton` takes — `a.b.c.d`, `a.b.c`, `a.b`, `a` — with a
/// part written in decimal, octal or hex, which is what makes `0177.0.0.1` and
/// `0x7f.1` addresses rather than names.
List<int>? _ipv4Bytes(String host) {
  final parts = host.split('.');
  if (parts.isEmpty || parts.length > 4) return null;

  final numbers = <int>[];
  for (final part in parts) {
    final number = _inetNumber(part);
    if (number == null) return null;
    numbers.add(number);
  }

  final last = numbers.removeLast();
  if (numbers.any((number) => number > 0xff)) return null;
  if (last >= 1 << (8 * (4 - numbers.length))) return null;

  final bytes = [...numbers];
  for (var shift = 3 - numbers.length; shift >= 0; shift--) {
    bytes.add((last >> (8 * shift)) & 0xff);
  }
  return bytes;
}

int? _inetNumber(String part) {
  if (part.isEmpty) return null;
  if (part.length > 1 && (part.startsWith('0x'))) {
    return _digitsOnly(part.substring(2), _hexDigits)
        ? int.tryParse(part.substring(2), radix: 16)
        : null;
  }
  if (part.length > 1 && part.startsWith('0')) {
    return _digitsOnly(part.substring(1), _octalDigits)
        ? int.tryParse(part.substring(1), radix: 8)
        : null;
  }
  return _digitsOnly(part, _decimalDigits) ? int.tryParse(part) : null;
}

bool _digitsOnly(String value, String allowed) =>
    value.isNotEmpty && value.split('').every(allowed.contains);

/// Sixteen bytes out of any spelling: `::` expanded wherever it sits, and a
/// trailing dotted quad taken as the last four bytes. The zone id is cut because
/// it names an interface rather than part of the address, and hex is matched in
/// lower case only, which holds because the caller has already lowercased.
List<int>? _ipv6Bytes(String host) {
  final zone = host.indexOf('%');
  final address = zone < 0 ? host : host.substring(0, zone);
  if (!address.contains(':')) return null;

  final halves = address.split('::');
  if (halves.length > 2) return null;

  final head = _hextetBytes(halves.first);
  final tail = halves.length == 2 ? _hextetBytes(halves.last) : const <int>[];
  if (head == null || tail == null) return null;

  final filled = head.length + tail.length;
  if (halves.length == 1) return filled == 16 ? head : null;
  if (filled > 14) return null;
  return [...head, ...List.filled(16 - filled, 0), ...tail];
}

List<int>? _hextetBytes(String half) {
  if (half.isEmpty) return const [];

  final groups = half.split(':');
  final bytes = <int>[];
  for (var index = 0; index < groups.length; index++) {
    final group = groups[index];
    if (index == groups.length - 1 && group.contains('.')) {
      final tail = _ipv4Bytes(group);
      if (tail == null) return null;
      bytes.addAll(tail);
      continue;
    }
    if (group.isEmpty || group.length > 4 || !_digitsOnly(group, _hexDigits)) {
      return null;
    }
    final hextet = int.parse(group, radix: 16);
    bytes.addAll([hextet >> 8, hextet & 0xff]);
  }
  return bytes;
}

/// `ip6-localhost` is mapped to `::1` by AOSP's own `/system/etc/hosts` and
/// `ip6-loopback` by glibc's, which makes them as built in as `localhost`.
const _loopbackNames = {'localhost', 'ip6-localhost', 'ip6-loopback'};

const _decimalDigits = '0123456789';
const _octalDigits = '01234567';
const _hexDigits = '0123456789abcdef';

/// Whether [entry] — a DNS resolver in any of the forms the engines take one —
/// names a host on the user's own network, or null when it is not a shape this
/// can read.
///
/// Null is the answer that matters: a caller filtering an untrusted list has to
/// refuse what it could not judge, and every legitimate spelling is readable
/// here — a bare address or name, either with a port, an IPv6 literal with or
/// without brackets, and a URL carrying a scheme. Anything else is a form no
/// engine documents, and dropping it costs a resolver that would not have
/// resolved.
bool? resolverIsLocal(String entry) {
  var rest = entry.trim();
  if (rest.isEmpty || _urlUnsafe.hasMatch(rest)) return null;
  if (_networkOwned(rest)) return true;

  if (rest.contains('://')) {
    final url = Uri.tryParse(rest);
    if (url == null) return null;
    if (_networkOwned(url.scheme)) return true;
    return url.host.isEmpty || !isAsciiHost(url.host)
        ? null
        : isLocalHost(url.host);
  }

  // Bare forms `Uri` cannot take: an unbracketed IPv6 literal reads as a host
  // and a port, and bracketing a `host:port` to get around that produces
  // `dns://[10.0.0.53:53]`, which parses to null. The authority still ends where
  // a URI's does, and a client is free to append to it — mihomo writes the
  // interface or proxy to dial a resolver through as `10.0.0.1#DIRECT`.
  rest = rest.split(_authorityEnd).first;
  // Split at the last `@`, which is where an authority's userinfo ends and
  // where Go's parser splits: without it `8.8.8.8@192.168.1.1:53` reads as a
  // name nothing recognises, and a name is not a local address.
  rest = rest.substring(rest.lastIndexOf('@') + 1);
  if (rest.isEmpty) return null;

  if (rest.startsWith('[')) {
    final close = rest.indexOf(']');
    if (close < 0 || !_portOrNothing(rest.substring(close + 1))) return null;
    final literal = rest.substring(1, close);
    return isAsciiHost(literal) ? _literalIsLocal(literal) : null;
  }

  final colon = rest.indexOf(':');
  if (!isAsciiHost(rest)) return null;
  if (colon < 0) return isLocalHost(rest);

  // One colon is a port; more than one is an IPv6 literal written bare.
  if (!rest.contains(':', colon + 1)) {
    return _portOrNothing(rest.substring(colon))
        ? isLocalHost(rest.substring(0, colon))
        : null;
  }
  return _literalIsLocal(rest);
}

/// [host] with its escapes resolved, or as it arrived when one cannot be.
///
/// Both failures are real and they are different types: a malformed escape
/// (`%z`) raises `ArgumentError`, while one that is well formed and not valid
/// UTF-8 (`%FF`, an overlong form, an encoded surrogate) raises
/// `FormatException`. The second is the range Go leaves in a host as raw bytes,
/// so it is the one an engine carries and the one that must not escape here.
String percentDecoded(String host) {
  if (!host.contains('%')) return host;
  try {
    return Uri.decodeComponent(host);
  } on FormatException {
    return host;
  } on ArgumentError {
    return host;
  }
}

final _authorityEnd = RegExp(r'[/?#]');

bool? _literalIsLocal(String literal) {
  final host = _lowercasedHost(literal);
  final address = _ipv6Bytes(host) ?? _ipv4Bytes(host);
  return address == null ? null : _isLocalAddressBytes(address);
}

bool _portOrNothing(String tail) =>
    tail.isEmpty ||
    (tail.startsWith(':') &&
        _digitsOnly(tail.substring(1), _decimalDigits) &&
        tail.length <= 6);

/// Text the app did not write, made safe to draw beside text it did: the format
/// characters (the bidi overrides reorder the words around whatever they land
/// in, the zero-width ones make a name read as one it is not) are dropped, and
/// the control characters, which break a single-line box into several, become
/// spaces.
///
/// A lone surrogate stays, unlike in [holdsUnsafeCharacter]: it draws as a
/// replacement glyph and acts on nothing, and a word that must be free of it is
/// read through that check.
///
/// [maximum] counts code units rather than characters, because that is what
/// sqlite's own length check counts.
String clampedForDisplay(String value, {required int maximum}) {
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    if (_isFormat(rune)) continue;
    buffer.writeCharCode(_isControl(rune) ? _space : rune);
  }

  return clippedToLength(
    buffer.toString().replaceAll(_whitespaceRun, ' ').trim(),
    maximum: maximum,
  );
}

/// [value] cut to at most [maximum] code units, ending in `…` when it was cut.
/// A cut between the halves of a surrogate pair leaves behind a code unit that
/// is not a character, so the pair goes whole.
String clippedToLength(String value, {required int maximum}) {
  if (value.length <= maximum) return value;
  final end = maximum - 1;
  final kept = _isHighSurrogate(value.codeUnitAt(end - 1)) ? end - 1 : end;
  return '${value.substring(0, kept)}…';
}

/// The longest one line of a shared document is, in code units: a log line's
/// message in a report as much as a line of logs or connections. A report's
/// writer clips to it and its reader refuses a line over it. Laying out a line
/// with no place to break grows faster than its length, so it is bounded where
/// the document is drawn as text. A component is held to
/// [maximumDisplayedText] by both.
const maximumDocumentLine = 4096;

/// The longest a name, a host or a field of a link is drawn. One cut for all of
/// them, wider than a provider's stored name (`Providers.nameLimit`), so a value
/// drawn from a link is never cut shorter than the same value drawn stored.
const maximumDisplayedText = 256;

String displayedText(String value) =>
    clampedForDisplay(value, maximum: maximumDisplayedText);

const _space = 0x20;

bool _isControl(int rune) => rune <= 0x1f || (rune >= 0x7f && rune <= 0x9f);

/// Whether [value] holds a character that must not be shown or saved as
/// itself: a control, a format character, a line or paragraph separator, or
/// half of a surrogate pair. A string a JSON document decoded can hold any of
/// them, since the escapes are resolved after the text was read.
bool holdsUnsafeCharacter(String value) => value.runes.any(_isUnsafe);

/// [value] with each unsafe character spelled as `\uXXXX` (`\u{XXXXX}` above
/// the basic plane), so the text shows what it holds and none of it acts. The
/// line feed and the tab stay: they are how a text is laid out.
String spellUnsafeCharacters(String value) {
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    if (rune == 0x0a || rune == 0x09 || !_isUnsafe(rune)) {
      buffer.writeCharCode(rune);
      continue;
    }
    final hex = rune.toRadixString(16).toUpperCase().padLeft(4, '0');
    buffer.write(rune <= 0xffff ? '\\u$hex' : '\\u{$hex}');
  }
  return buffer.toString();
}

bool _isUnsafe(int rune) =>
    _isControl(rune) ||
    _isFormat(rune) ||
    rune == 0x2028 ||
    rune == 0x2029 ||
    _isSurrogate(rune);

/// Unicode general category Cf, as of Unicode 16.
bool _isFormat(int rune) =>
    rune == 0x00ad ||
    (rune >= 0x0600 && rune <= 0x0605) ||
    rune == 0x061c ||
    rune == 0x06dd ||
    rune == 0x070f ||
    (rune >= 0x0890 && rune <= 0x0891) ||
    rune == 0x08e2 ||
    rune == 0x180e ||
    (rune >= 0x200b && rune <= 0x200f) ||
    (rune >= 0x202a && rune <= 0x202e) ||
    (rune >= 0x2060 && rune <= 0x2064) ||
    (rune >= 0x2066 && rune <= 0x206f) ||
    rune == 0xfeff ||
    (rune >= 0xfff9 && rune <= 0xfffb) ||
    rune == 0x110bd ||
    rune == 0x110cd ||
    (rune >= 0x13430 && rune <= 0x1343f) ||
    (rune >= 0x1bca0 && rune <= 0x1bca3) ||
    (rune >= 0x1d173 && rune <= 0x1d17a) ||
    rune == 0xe0001 ||
    (rune >= 0xe0020 && rune <= 0xe007f);

bool _isHighSurrogate(int unit) => unit >= 0xd800 && unit <= 0xdbff;

bool _isLowSurrogate(int unit) => unit >= 0xdc00 && unit <= 0xdfff;

bool _isSurrogate(int unit) => _isHighSurrogate(unit) || _isLowSurrogate(unit);

final _whitespaceRun = RegExp(r'\s+');

/// Whether a link inside a provider's announcement may be opened: it has to be
/// an `http` or `https` address on the subscription's own host, or the very
/// address the provider gave as its support or web page. A link on the own host
/// does not leave TLS when the subscription is `https`. A link carrying
/// credentials is never live, and any other link is shown as text.
bool announceLinkIsLive(
  String link, {
  required String subscriptionScheme,
  required String subscriptionHost,
  String? supportUrl,
  String? webPageUrl,
}) {
  final target = Uri.tryParse(link.trim());
  if (target == null || !_isWebAddress(target) || target.userInfo.isNotEmpty) {
    return false;
  }

  final host = subscriptionHost.toLowerCase();
  final leavesTls = subscriptionScheme == 'https' && target.scheme == 'http';
  if (host.isNotEmpty && target.host.toLowerCase() == host && !leavesTls) {
    return true;
  }

  return [supportUrl, webPageUrl].any(
    (named) =>
        named != null && _sameAddress(target, Uri.tryParse(named.trim())),
  );
}

bool _isWebAddress(Uri uri) =>
    (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;

bool _sameAddress(Uri a, Uri? b) =>
    b != null &&
    _isWebAddress(b) &&
    a.scheme == b.scheme &&
    a.host.toLowerCase() == b.host.toLowerCase() &&
    a.port == b.port &&
    _withoutTrailingSlash(a.path) == _withoutTrailingSlash(b.path) &&
    a.query == b.query;

String _withoutTrailingSlash(String path) =>
    path.endsWith('/') ? path.substring(0, path.length - 1) : path;

/// What a subscription address earns a warning for, wherever it is added: any
/// http address, or one on the user's own network over https.
enum SubscriptionAddressWarning {
  insecure,
  local;

  static SubscriptionAddressWarning? of(Uri address) {
    if (address.scheme == 'http') return insecure;
    return isLocalHost(address.host) ? local : null;
  }
}
