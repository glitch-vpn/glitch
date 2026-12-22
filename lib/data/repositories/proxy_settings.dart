// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../db/tables.dart';
import 'hotspot_repository.dart' show mintReadableSecret;

const defaultProxyPort = 10808;
const minimumProxyPort = 1024;
const maximumProxyPort = 65535;

/// SOCKS5 carries the username and the password each behind a length byte.
const maximumProxyCredentialLength = 255;

const _mintedLoginLength = 12;
const _mintedPasswordLength = 16;

/// A port an unprivileged process may listen on.
bool isValidProxyPort(int port) =>
    port >= minimumProxyPort && port <= maximumProxyPort;

/// Whether [unit] is a character a login or a password may hold: the ones a
/// URL leaves as they are (`A-Z a-z 0-9 - . _ ~`). Then the value is its own
/// percent-encoding in every language, no `:` or `&` can split it where a
/// header or a log line joins fields, and none starts like a mark.
bool isProxyCredentialCharacter(int unit) =>
    (unit >= 0x30 && unit <= 0x39) ||
    (unit >= 0x41 && unit <= 0x5A) ||
    (unit >= 0x61 && unit <= 0x7A) ||
    unit == 0x2D ||
    unit == 0x2E ||
    unit == 0x5F ||
    unit == 0x7E;

/// Whether both halves are a login the app can hand to the core.
bool storedProxyCredentials(String? login, String? password) {
  if (login == null || password == null) return false;
  return isValidProxyCredential(login) && isValidProxyCredential(password);
}

/// A login or a password: 1 to 255 of [isProxyCredentialCharacter], so one
/// character is one byte under SOCKS5's length byte.
bool isValidProxyCredential(String value) =>
    value.isNotEmpty &&
    value.length <= maximumProxyCredentialLength &&
    value.codeUnits.every(isProxyCredentialCharacter);

/// A login and a password, which exist together or not at all. Its text names
/// no value: a log line or an error that prints it leaks nothing.
class ProxyCredentials {
  const ProxyCredentials({required this.login, required this.password});

  final String login;
  final String password;

  /// Tells this pair from another without holding it. No `:` can stand in
  /// either half ([isProxyCredentialCharacter]).
  String get digest =>
      sha256.convert(utf8.encode('$login:$password')).toString();

  @override
  bool operator ==(Object other) =>
      other is ProxyCredentials &&
      other.login == login &&
      other.password == password;

  @override
  int get hashCode => Object.hash(login, password);

  @override
  String toString() => 'ProxyCredentials';
}

/// A twelve-character login from the hotspot's passphrase alphabet that holds a
/// digit, so it is no ordinary word and cutting it from text cuts nothing else.
String mintProxyLogin({Random? random}) {
  while (true) {
    final login = mintReadableSecret(_mintedLoginLength, random: random);
    if (login.codeUnits.any((unit) => unit >= 0x30 && unit <= 0x39)) {
      return login;
    }
  }
}

String mintProxyPassword({Random? random}) =>
    mintReadableSecret(_mintedPasswordLength, random: random);

/// What the user set for the proxy modes. [login] and [password] are null
/// together until the first choice of a proxy mode mints them.
class ProxySettings {
  const ProxySettings({
    this.port = defaultProxyPort,
    this.auth = true,
    this.login,
    this.password,
  });

  final int port;
  final bool auth;
  final String? login;
  final String? password;

  /// The pair the app stored, or null while none is stored or either half is
  /// blank. A blank half is not a login: the core would mint another and the
  /// app would not know it.
  ProxyCredentials? get credentials {
    final storedLogin = login?.trim();
    final storedPassword = password?.trim();
    if (!storedProxyCredentials(storedLogin, storedPassword)) return null;
    return ProxyCredentials(login: storedLogin!, password: storedPassword!);
  }

  @override
  bool operator ==(Object other) =>
      other is ProxySettings &&
      other.port == port &&
      other.auth == auth &&
      other.login == login &&
      other.password == password;

  @override
  int get hashCode => Object.hash(port, auth, login, password);

  @override
  String toString() => 'ProxySettings(port: $port, auth: $auth)';
}

/// The running session's proxy. A kind-only reattach can leave the port unknown.
/// On disk it is a mode, a port and the digest of the login the plugin reported,
/// by which a later process finds that login in the settings ([withLoginOf]).
class SessionProxy {
  const SessionProxy({required this.mode, required this.port})
    : credentials = null,
      _authenticationReported = false,
      _storedLogin = null,
      assert(mode != ConnectionMode.vpn, 'a tunnel has no proxy');

  const SessionProxy.withReportedLogin({
    required this.mode,
    required int this.port,
    required this.credentials,
  }) : _authenticationReported = true,
       _storedLogin = null,
       assert(mode != ConnectionMode.vpn, 'a tunnel has no proxy');

  /// A System proxy Windows no longer points at. Its listener asks for no login.
  const SessionProxy.leftBySystem({required this.port})
    : mode = ConnectionMode.proxy,
      credentials = null,
      _authenticationReported = true,
      _storedLogin = null;

  const SessionProxy._stored(this.mode, this.port, this._storedLogin)
    : credentials = null,
      _authenticationReported = false;

  final ConnectionMode mode;
  final int? port;
  final ProxyCredentials? credentials;
  final bool _authenticationReported;

  /// What an earlier process stored: the digest, [_noLogin], or null when the
  /// plugin had reported nothing by then.
  final String? _storedLogin;

  static const _noLogin = '';

  String? get _loginRecord =>
      _authenticationReported ? credentials?.digest ?? _noLogin : _storedLogin;

  /// The same proxy with the login it listens with, where [settings] still hold
  /// it. A login changed since is not this listener's, so none is given.
  SessionProxy withLoginOf(ProxySettings settings) {
    final port = this.port;
    final stored = _storedLogin;
    if (port == null || stored == null) return this;
    final credentials = settings.credentials;
    if (stored != _noLogin && stored != credentials?.digest) return this;
    return SessionProxy.withReportedLogin(
      mode: mode,
      port: port,
      credentials: stored == _noLogin ? null : credentials,
    );
  }

  bool get canCopyUrl =>
      port != null &&
      (_authenticationReported || mode == ConnectionMode.systemProxy);

  String? encode() =>
      port == null
          ? null
          : jsonEncode({
            'mode': mode.name,
            'port': port,
            if (_loginRecord case final login?) 'login': login,
          });

  /// Null for a value that is not an object this class writes: it names no
  /// session, and the next connect writes a fresh one.
  static SessionProxy? decode(String? stored) {
    if (stored == null) return null;
    try {
      final decoded = jsonDecode(stored);
      if (decoded is! Map) return null;
      final mode = ConnectionMode.values.asNameMap()[decoded['mode']];
      final port = decoded['port'];
      if (mode == null || mode == ConnectionMode.vpn) return null;
      if (port is! int || !isValidProxyPort(port)) return null;
      final login = decoded['login'];
      return SessionProxy._stored(mode, port, login is String ? login : null);
    } on FormatException {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is SessionProxy &&
      other.mode == mode &&
      other.port == port &&
      other.credentials == credentials &&
      other._authenticationReported == _authenticationReported &&
      other._storedLogin == _storedLogin;

  @override
  int get hashCode => Object.hash(
    mode,
    port,
    credentials,
    _authenticationReported,
    _storedLogin,
  );
}
