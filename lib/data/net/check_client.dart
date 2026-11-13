// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart';
import '../vpn/diagnostics.dart';
import '../vpn/server_relay.dart';
import 'routed_http_client.dart';
import 'socks5_connector.dart';
import 'update_route.dart';

/// What one check came to: the [result] a report holds, and the [exitAddress]
/// the response named when its whole body was an IP literal.
final class CheckOutcome {
  const CheckOutcome({required this.result, this.exitAddress});

  final CheckResult result;
  final String? exitAddress;
}

/// Requests the user's check addresses through a relay a server of the run
/// opened, and through nothing else: no address is dialled directly, and an
/// address that names this device or its network is refused unrequested.
///
/// A response is never followed to another address, and its body is thrown away
/// unless it is an IP literal of [maximumAddressBytes] or fewer, which is how an
/// echo service names the exit.
class CheckClient {
  CheckClient({Duration timeout = const Duration(seconds: 10)})
    : _timeout = timeout,
      _clients = RoutedHttpClient(
        userAgent: userAgent,
        connectionTimeout: timeout,
      );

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
    if (url == null ||
        !(url.scheme == 'http' || url.scheme == 'https') ||
        url.host.isEmpty ||
        url.userInfo.isNotEmpty ||
        !isAsciiHost(url.host)) {
      return _failed(address, FailureCode.address);
    }
    if (isLocalHost(url.host)) {
      return _failed(address, FailureCode.localAddress);
    }

    final proxy = switch (ProxyAddress.parse(through.address)) {
      Ok(:final value) => value,
      Err() => null,
    };
    if (proxy == null) return _failed(address, FailureCode.relay);

    final stopwatch = Stopwatch()..start();
    try {
      final client = _clients.obtain(RelayedUpdates(proxy));
      return await _request(client, url, address, stopwatch).timeout(_timeout);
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
        milliseconds: stopwatch.elapsedMilliseconds,
      ),
      exitAddress: kept ? _literalOf(body) : null,
    );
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
      code: FailureCode.relay,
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

/// The codes a check's own refusals carry.
abstract final class FailureCode {
  static const address = 'address';
  static const localAddress = 'local_address';
  static const relay = 'relay';
}
