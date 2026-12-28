// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'localhost_certificate.dart';

/// One response the test scripts for the next request the client makes. Headers
/// are written raw so a test controls exact casing and can send the parameters
/// panels put on the wire — `subscription-userinfo`, `profile-title`, `ETag`,
/// `Retry-After`, `content-disposition`, `Location`.
class ScriptedResponse {
  const ScriptedResponse({
    this.status = 200,
    this.headers = const {},
    this.body,
    this.chunked = false,
    this.stall = false,
  });

  /// A body carried as UTF-8 bytes.
  factory ScriptedResponse.text(
    int status,
    String body, {
    Map<String, String> headers = const {},
    bool chunked = false,
  }) => ScriptedResponse(
    status: status,
    headers: headers,
    body: utf8.encode(body),
    chunked: chunked,
  );

  /// A status with no body — an empty 200/204, a 4xx/5xx, a bare 304.
  factory ScriptedResponse.empty(
    int status, {
    Map<String, String> headers = const {},
  }) => ScriptedResponse(status: status, headers: headers);

  /// A redirect the client is expected to follow. [location] may be relative
  /// (resolved against the request) or absolute (a hop to another host).
  factory ScriptedResponse.redirect(int status, String location) =>
      ScriptedResponse(status: status, headers: {'location': location});

  /// Accept the socket and never answer, so the client's stall timeout fires.
  factory ScriptedResponse.stalled() => const ScriptedResponse(stall: true);

  final int status;
  final Map<String, String> headers;
  final List<int>? body;

  /// Send the body without a content-length, in real transfer-encoding chunks.
  final bool chunked;
  final bool stall;
}

/// What one request arrived carrying, captured before any response is written.
/// Header names are lowercased, as `dart:io` hands them over, so a lookup is
/// case-insensitive by construction.
class CapturedRequest {
  CapturedRequest({
    required this.method,
    required this.uri,
    required this.headers,
  });

  final String method;
  final Uri uri;
  final Map<String, String> headers;

  String get path => uri.path;

  String? header(String name) => headers[name.toLowerCase()];
}

/// A loopback `HttpServer` that answers scripted responses in order and records
/// what the client sent. It exists so a test can drive the real
/// `HttpSubscriptionTransport` against real header casing, real redirects and
/// real 304 / Retry-After / chunked / empty bodies — the things a fake
/// transport cannot reproduce.
class ScriptedServer {
  ScriptedServer._(this._server, {bool secure = false, String? name})
    : _secure = secure,
      _name = name ?? InternetAddress.loopbackIPv4.address {
    _server.listen(_handle);
  }

  static Future<ScriptedServer> start() async =>
      ScriptedServer._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  static Future<ScriptedServer> secure() async {
    SecurityContext.defaultContext.setTrustedCertificatesBytes(
      utf8.encode(localhostCertificate),
    );
    return ScriptedServer._(
      await HttpServer.bindSecure(
        InternetAddress.loopbackIPv4,
        0,
        localhostServerContext(),
      ),
      secure: true,
    );
  }

  /// One that shows the certificate of `provider.test`, a public name that only
  /// a fetch through a pass resolves.
  static Future<ScriptedServer> provider() async {
    SecurityContext.defaultContext.setTrustedCertificatesBytes(
      utf8.encode(providerCertificate),
    );
    return ScriptedServer._(
      await HttpServer.bindSecure(
        InternetAddress.loopbackIPv4,
        0,
        providerServerContext(),
      ),
      secure: true,
      name: 'provider.test',
    );
  }

  final bool _secure;
  final String _name;
  final HttpServer _server;
  final Queue<ScriptedResponse> _scripted = Queue<ScriptedResponse>();
  final List<CapturedRequest> requests = <CapturedRequest>[];

  /// The answer given once the script runs dry. A 500 makes an unscripted
  /// request visible as a failure rather than silently satisfied.
  ScriptedResponse whenExhausted = ScriptedResponse.empty(500);

  /// How long each answer takes, as one from far away does.
  Duration delay = Duration.zero;

  /// Holds an individual response while another engine refreshes.
  Future<void> Function(String path)? beforeReply;

  int get port => _server.port;

  Uri url([String path = '/sub']) => Uri(
    scheme: _secure ? 'https' : 'http',
    host: _name,
    port: port,
    path: path,
  );

  void script(ScriptedResponse response) => _scripted.add(response);

  void scriptAll(Iterable<ScriptedResponse> responses) =>
      _scripted.addAll(responses);

  Future<void> _handle(HttpRequest request) async {
    final headers = <String, String>{};
    request.headers.forEach(
      (name, values) => headers[name] = values.join(', '),
    );
    requests.add(
      CapturedRequest(
        method: request.method,
        uri: request.uri,
        headers: headers,
      ),
    );

    await request.drain<void>();
    if (delay > Duration.zero) await Future<void>.delayed(delay);

    final response =
        _scripted.isEmpty ? whenExhausted : _scripted.removeFirst();
    await beforeReply?.call(request.uri.path);
    if (response.stall) return;

    final http = request.response;
    http.statusCode = response.status;
    response.headers.forEach(
      (name, value) => http.headers.add(name, value, preserveHeaderCase: true),
    );

    final body = response.body;
    if (body != null) {
      if (response.chunked) {
        http.headers.chunkedTransferEncoding = true;
        final half = (body.length / 2).ceil();
        http.add(body.sublist(0, half));
        await http.flush();
        http.add(body.sublist(half));
      } else {
        http.add(body);
      }
    }
    await http.close();
  }

  Future<void> close() => _server.close(force: true);
}
