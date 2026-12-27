// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart';
import '../sources/link_syntax.dart' show isValidPort;
import '../vpn/diagnostics.dart';
import '../vpn/server_relay.dart';
import 'address_policy.dart' show isFollowedRedirect;
import 'check_addresses.dart' show isDefaultCheck, isValidCheckAddress;
import 'routed_http_client.dart';
import 'socks5_connector.dart';
import 'update_route.dart';

/// What one check came to: the [result] a report holds, and the [exitAddress]
/// the response named when its whole body was an IP literal. [connectMilliseconds]
/// is the time from the request to the response's headers: the first connection
/// through the server, its handshake included. Null when no response came.
final class CheckOutcome {
  const CheckOutcome({
    required this.result,
    this.exitAddress,
    this.connectMilliseconds,
  });

  final CheckResult result;
  final String? exitAddress;
  final int? connectMilliseconds;
}

/// Requests the user's check addresses through a relay a server of the run
/// opened, and through nothing else: no address is dialled directly, and an
/// address that names this device or its network is refused unrequested.
///
/// A response is never followed to another address, and its body is thrown away
/// unless it is an IP literal of [maximumAddressBytes] or fewer, which is how an
/// echo service names the exit.
class CheckClient {
  CheckClient({Duration timeout = defaultTimeout})
    : _timeout = timeout,
      _clients = RoutedHttpClient(
        userAgent: userAgent,
        connectionTimeout: timeout,
      );

  /// How long a request waits for a server that stays silent.
  static const defaultTimeout = Duration(seconds: 10);

  /// The same on every request, so a provider can tell a check from a user.
  static const userAgent = 'GlitchVPN-Diagnostics/1';

  static const maximumAddressBytes = 64;

  final Duration _timeout;
  final RoutedHttpClient _clients;

  /// A GET of [address] through [through], timed from the request to the end of
  /// the body that was read. It never throws: a failure is the outcome's.
  Future<CheckOutcome> get(
    String address, {
    required ServerRelay through,
  }) async {
    final url = Uri.tryParse(address.trim());
    if (url == null || !isValidCheckAddress(address)) {
      final local =
          url != null && isFetchableUrl(address) && isLocalHost(url.host);
      return _failed(
        address,
        local
            ? DiagnosticFailureCode.localAddress
            : DiagnosticFailureCode.address,
      );
    }

    final proxy = switch (ProxyAddress.parse(through.address)) {
      Ok(:final value) => value,
      Err() => null,
    };
    if (proxy == null) return _failed(address, DiagnosticFailureCode.relay);

    final stopwatch = Stopwatch()..start();
    try {
      final client = _clients.obtain(RelayedUpdates(proxy));
      final outcome = await _request(
        client,
        url,
        address,
        stopwatch,
      ).timeout(_timeout);
      return outcome;
    } on Object catch (error) {
      return CheckOutcome(
        result: CheckResult(address: address, failure: _failureOf(error)),
      );
    }
  }

  Future<CheckOutcome> _request(
    HttpClient client,
    Uri url,
    String address,
    Stopwatch stopwatch,
  ) async {
    final request = await client.getUrl(url);
    request
      ..followRedirects = false
      ..headers.set(HttpHeaders.acceptHeader, '*/*');
    final response = await request.close();
    final connectMilliseconds = stopwatch.elapsedMilliseconds;

    final body = <int>[];
    var kept = true;
    await for (final chunk in response) {
      body.addAll(chunk);
      if (body.length > maximumAddressBytes) {
        kept = false;
        break;
      }
    }
    stopwatch.stop();

    return CheckOutcome(
      result: CheckResult(
        address: address,
        status: response.statusCode,
        isSentOn: _isSentOn(url, response),
        milliseconds: stopwatch.elapsedMilliseconds,
      ),
      exitAddress: kept ? _literalOf(body) : null,
      connectMilliseconds: connectMilliseconds,
    );
  }

  /// Whether the site at [url], an address the user added, answered with a
  /// redirect to one address the relay could be asked for. That address is only
  /// read, never requested.
  bool _isSentOn(Uri url, HttpClientResponse response) {
    if (!isFollowedRedirect(response.statusCode) || isDefaultCheck(url)) {
      return false;
    }
    final locations = response.headers[HttpHeaders.locationHeader];
    if (locations == null || locations.length != 1) return false;
    // `HttpClient` reads a header a byte to a character, and a site may write
    // its path in UTF-8 unescaped.
    final value =
        utf8
            .decode(latin1.encode(locations.single), allowMalformed: true)
            .trim();
    if (value.isEmpty || holdsUrlUnsafe(value)) return false;
    final location = Uri.tryParse(value);
    if (location == null) return false;
    final target = url.resolveUri(location);
    return isValidCheckAddress(target.toString()) &&
        isValidPort(target.port) &&
        fitsSocks5Name(target.host);
  }

  /// Ends every request in flight and the connections behind them.
  void close() => _clients.close();

  String? _literalOf(List<int> body) {
    final String text;
    try {
      text = const SystemEncoding().decode(body).trim();
    } on Object {
      return null;
    }
    final literal = InternetAddress.tryParse(text);
    return literal == null || literal.isLoopback ? null : literal.address;
  }

  CheckOutcome _failed(String address, String code) => CheckOutcome(
    result: CheckResult(
      address: address,
      failure: DiagnosticFailure(kind: DiagnosticFailureKind.other, code: code),
    ),
  );

  /// Only the type of what was thrown, and a SOCKS reply's number: the message
  /// of a socket error can quote the relay's address and its login.
  DiagnosticFailure _failureOf(Object error) => switch (error) {
    TimeoutException() => const DiagnosticFailure(
      kind: DiagnosticFailureKind.timedOut,
    ),
    Socks5Refused(:final reason) => _socksFailure(reason),
    TlsException() => const DiagnosticFailure(
      kind: DiagnosticFailureKind.tlsHandshake,
    ),
    HttpException() => const DiagnosticFailure(
      kind: DiagnosticFailureKind.closed,
    ),
    SocketException(address: null) => const DiagnosticFailure(
      kind: DiagnosticFailureKind.nameNotResolved,
    ),
    SocketException() => const DiagnosticFailure(
      kind: DiagnosticFailureKind.refused,
      code: DiagnosticFailureCode.relay,
    ),
    _ => DiagnosticFailure(
      kind: DiagnosticFailureKind.other,
      code: error.runtimeType.toString(),
    ),
  };

  /// RFC 1928's reply codes: 3 and 4 are no route and no host, 5 a refused
  /// connection, 6 an expired TTL.
  DiagnosticFailure _socksFailure(String reason) => switch (reason) {
    'code 3' || 'code 4' => DiagnosticFailure(
      kind: DiagnosticFailureKind.unreachable,
      code: reason,
    ),
    'code 5' => DiagnosticFailure(
      kind: DiagnosticFailureKind.refused,
      code: reason,
    ),
    'code 6' => DiagnosticFailure(
      kind: DiagnosticFailureKind.timedOut,
      code: reason,
    ),
    'closed' => DiagnosticFailure(
      kind: DiagnosticFailureKind.closed,
      code: reason,
    ),
    _ => DiagnosticFailure(kind: DiagnosticFailureKind.other, code: reason),
  };
}
