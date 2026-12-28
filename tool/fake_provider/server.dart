// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'scenarios.dart';

const int defaultFakeProviderPort = 18580;

/// Longer than `HttpSubscriptionTransport`'s 10-second stall timeout.
const Duration defaultSlowResponseDelay = Duration(seconds: 15);

/// Cap on `POST /control` request bodies so a stray or hostile caller cannot
/// exhaust memory.
const int maximumControlBodyBytes = 16 * 1024;

/// What the provider of the `live` subscription is called.
const liveProviderTitle = 'Fake Live';

class FakeProviderServer {
  FakeProviderServer._(
    this._server, {
    required FakeServerFixtures fixtures,
    required DateTime Function() nowUtc,
    required Duration slowDelay,
    required List<String> liveLinks,
    required bool isSecure,
    required void Function(String line)? onLog,
  }) : _fixtures = fixtures,
       _nowUtc = nowUtc,
       _slowDelay = slowDelay,
       _liveLinks = liveLinks,
       _isSecure = isSecure,
       _onLog = onLog,
       _lastModifiedAt = _truncateToSeconds(nowUtc()) {
    _server.listen(_handleRequest);
  }

  /// [liveLinks] are servers that run, which the `live` scenario hands out.
  /// With [security] the provider speaks https and shows its certificate.
  static Future<FakeProviderServer> start({
    int port = defaultFakeProviderPort,
    Random? random,
    DateTime Function()? nowUtc,
    Duration slowDelay = defaultSlowResponseDelay,
    List<String> liveLinks = const [],
    SecurityContext? security,
    void Function(String line)? onLog,
  }) async {
    final address = InternetAddress.loopbackIPv4;
    final server =
        security == null
            ? await HttpServer.bind(address, port)
            : await HttpServer.bindSecure(address, port, security);
    return FakeProviderServer._(
      server,
      fixtures: FakeServerFixtures(random ?? Random.secure()),
      nowUtc: nowUtc ?? () => DateTime.now().toUtc(),
      slowDelay: slowDelay,
      liveLinks: liveLinks,
      isSecure: security != null,
      onLog: onLog,
    );
  }

  final HttpServer _server;
  final FakeServerFixtures _fixtures;
  final DateTime Function() _nowUtc;
  final Duration _slowDelay;
  final List<String> _liveLinks;
  final bool _isSecure;
  final void Function(String line)? _onLog;

  final LiveControlState control = LiveControlState();
  int _revision = 1;
  DateTime _lastModifiedAt;

  /// The file the rules of [giveRules] read, at [ruleFileUri]: a request waits
  /// for it. Null while there is none, which answers 404.
  Future<List<int>>? ruleFile;

  Uri get ruleFileUri => baseUri.replace(path: _ruleFilePath);

  static const _ruleFilePath = '/routing/rules.dat';

  /// Has the `live` subscription carry the routing [profile].
  void giveRules(Map<String, Object?> profile) =>
      control.byScenario['live'] =
          ControlOverrides()
            ..hasRouting = true
            ..routing = base64.encode(utf8.encode(jsonEncode(profile)));

  /// The address the `live` subscription says it has moved to.
  Uri? movedTo;

  /// While this is false, a request for `live` is cut off with no answer.
  var answers = true;

  /// Every request for `live` waits for it.
  Future<void>? answersAfter;

  /// How many times `live` was asked for, answered or not.
  var timesAsked = 0;

  Uri get liveUri => baseUri.replace(path: '/sub/live');

  int get port => _server.port;

  String get host => _server.address.address;

  Uri get baseUri => Uri(scheme: _scheme, host: host, port: port);

  String get _scheme => _isSecure ? 'https' : 'http';

  Future<void> close({bool force = true}) => _server.close(force: force);

  Future<void> _handleRequest(HttpRequest request) async {
    final path = request.uri.path;
    final hasHwid = request.headers.value('x-hwid') != null;

    try {
      if (path == '/' || path.isEmpty) {
        await _sendIndex(request, hasHwid: hasHwid);
        return;
      }

      if (path == '/control') {
        await _handleControl(request, hasHwid: hasHwid);
        return;
      }

      if (path == '/routing/profile') {
        await _sendJson(
          request,
          HttpStatus.ok,
          nativeRoutingProfileJson,
          detail: 'routing profile (native)',
          hasHwid: hasHwid,
        );
        return;
      }

      if (path == '/routing/legacy') {
        await _sendJson(
          request,
          HttpStatus.ok,
          legacyRoutingProfileJson,
          detail: 'routing profile (legacy)',
          hasHwid: hasHwid,
        );
        return;
      }

      if ((path, ruleFile) case (_ruleFilePath, final file?)) {
        final bytes = await file;
        request.response.contentLength = bytes.length;
        request.response.add(bytes);
        _log(request, HttpStatus.ok, detail: 'rule file', hasHwid: hasHwid);
        await request.response.close();
        return;
      }

      if (path.startsWith('/sub/')) {
        await _handleSubscription(
          request,
          path.substring('/sub/'.length),
          hasHwid: hasHwid,
        );
        return;
      }

      await _sendText(
        request,
        HttpStatus.notFound,
        'Not found: $path\n',
        detail: 'unknown route',
        hasHwid: hasHwid,
      );
    } on SocketException {
      // Client closed the connection mid-response.
    } on HttpException {
      // Client aborted while headers or body were still flushing.
    } on Object catch (error) {
      _log(
        request,
        HttpStatus.internalServerError,
        detail: 'handler error: ${error.runtimeType}',
        hasHwid: hasHwid,
      );
      try {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
      } on Object {
        // Response was already committed or the socket is gone.
      }
    }
  }

  Future<void> _sendIndex(HttpRequest request, {required bool hasHwid}) {
    final origin = _originOf(request);
    final text = [
      'Example VPN fake subscription provider ($origin)',
      '',
      'Subscriptions: $origin/sub/<scenario>',
      '  Working:   plain, base64, clash, wireguard, hash-meta, live',
      '  Traffic:   traffic, traffic-ms, expiring-3d, expiring-1d, expired, traffic-hidden',
      '  Announce:  announce, announce/markdown, announce/lookalike,',
      '             announce/long, announce/one-word, announce/base64, announce/none',
      '  Links:     links, links-non-http, aliases, disposition, interval',
      '  Routing:   routing, autorouting, routing-inline, routing-off, routing-disable, per-app',
      '  Move:      move, move-domain, fallback, cached, redirect',
      '  Providers: provider-a, provider-b, provider-c',
      '  Failures:  402, 403, 404, 408, 410, 429, 429-date, 500, slow, truncated, empty, 204, 204-unsigned',
      '',
      'Routing JSON: $origin/routing/profile, $origin/routing/legacy',
      'Live control: GET/POST $origin/control',
    ].join('\n');
    return _sendText(
      request,
      HttpStatus.ok,
      '$text\n',
      detail: 'index',
      hasHwid: hasHwid,
    );
  }

  Future<void> _handleControl(
    HttpRequest request, {
    required bool hasHwid,
  }) async {
    if (request.method == 'GET') {
      await _sendJson(
        request,
        HttpStatus.ok,
        const JsonEncoder.withIndent('  ').convert(control.toJson()),
        detail: 'control state',
        hasHwid: hasHwid,
      );
      return;
    }

    if (request.method != 'POST') {
      await _sendText(
        request,
        HttpStatus.methodNotAllowed,
        'Use GET or POST on /control.\n',
        detail: 'method not allowed',
        hasHwid: hasHwid,
      );
      return;
    }

    final bodyBytes = await _readBoundedBody(
      request,
      limit: maximumControlBodyBytes,
    );
    if (bodyBytes == null) {
      request.response.persistentConnection = false;
      await _sendText(
        request,
        HttpStatus.requestEntityTooLarge,
        'Control payload exceeds $maximumControlBodyBytes bytes.\n',
        detail: 'payload too large',
        hasHwid: hasHwid,
      );
      return;
    }

    final String rawBody;
    try {
      rawBody = utf8.decode(bodyBytes);
    } on FormatException {
      await _sendText(
        request,
        HttpStatus.badRequest,
        'Control payload must be valid UTF-8.\n',
        detail: 'invalid utf-8',
        hasHwid: hasHwid,
      );
      return;
    }

    final Object? decoded;
    try {
      decoded =
          rawBody.trim().isEmpty ? <String, Object?>{} : jsonDecode(rawBody);
    } on FormatException {
      await _sendText(
        request,
        HttpStatus.badRequest,
        'Control payload must be valid JSON.\n',
        detail: 'invalid json',
        hasHwid: hasHwid,
      );
      return;
    }

    if (decoded is! Map<String, Object?>) {
      await _sendText(
        request,
        HttpStatus.badRequest,
        'Control payload must be a JSON object.\n',
        detail: 'non-object json',
        hasHwid: hasHwid,
      );
      return;
    }

    final rawScenario = decoded['scenario'];
    if (rawScenario != null && rawScenario is! String) {
      await _sendText(
        request,
        HttpStatus.badRequest,
        'scenario must be a string or null.\n',
        detail: 'invalid control field',
        hasHwid: hasHwid,
      );
      return;
    }
    final scenario = _optionalString(rawScenario);

    final rawReset = decoded['reset'];
    if (rawReset != null && rawReset is! bool) {
      await _sendText(
        request,
        HttpStatus.badRequest,
        'reset must be a boolean.\n',
        detail: 'invalid control field',
        hasHwid: hasHwid,
      );
      return;
    }
    final reset = rawReset == true;

    final hasUpdates = decoded.keys.any(
      (key) => key != 'scenario' && key != 'reset',
    );
    final staged =
        reset
            ? ControlOverrides()
            : (scenario == null
                ? control.global.copy()
                : (control.byScenario[scenario]?.copy() ?? ControlOverrides()));

    if (hasUpdates) {
      final error = _applyControlUpdate(staged, decoded);
      if (error != null) {
        await _sendText(
          request,
          HttpStatus.badRequest,
          '$error\n',
          detail: 'invalid control field',
          hasHwid: hasHwid,
        );
        return;
      }
    }

    if (reset) {
      if (scenario == null) {
        control.resetAll();
      } else {
        control.byScenario.remove(scenario);
      }
    }
    if (hasUpdates) {
      if (scenario == null) {
        control.global = staged;
      } else {
        control.byScenario[scenario] = staged;
      }
    }
    if (reset || hasUpdates) {
      _advanceValidators();
    }

    final scopeLabel = scenario == null ? 'global' : 'scenario=$scenario';
    await _sendJson(
      request,
      HttpStatus.ok,
      const JsonEncoder.withIndent('  ').convert(control.toJson()),
      detail: reset ? 'reset $scopeLabel' : 'updated $scopeLabel',
      hasHwid: hasHwid,
    );
  }

  Future<Uint8List?> _readBoundedBody(
    HttpRequest request, {
    required int limit,
  }) async {
    final declared = request.headers.contentLength;
    if (declared > limit) return null;

    final bytes = BytesBuilder(copy: false);
    await for (final chunk in request) {
      if (bytes.length + chunk.length > limit) return null;
      bytes.add(chunk);
    }
    return bytes.takeBytes();
  }

  String? _applyControlUpdate(
    ControlOverrides target,
    Map<String, Object?> payload,
  ) {
    if (payload.containsKey('announcePreset')) {
      final preset = payload['announcePreset'];
      if (preset == null) {
        target.hasAnnounce = true;
        target.announce = null;
        target.announceBase64 = false;
      } else if (preset is String && preset == 'none') {
        target.hasAnnounce = true;
        target.announce = null;
        target.announceBase64 = false;
      } else if (preset is String && announcePresets.containsKey(preset)) {
        target.hasAnnounce = true;
        target.announce = announcePresets[preset];
        target.announceBase64 = preset == 'base64';
      } else {
        return 'Unknown announcePreset: $preset';
      }
    }

    if (payload.containsKey('announceBase64')) {
      final value = payload['announceBase64'];
      if (value != null && value is! bool) {
        return 'announceBase64 must be a boolean or null';
      }
    }

    if (payload.containsKey('announce')) {
      final value = payload['announce'];
      if (value == null || (value is String && value.isEmpty)) {
        target.hasAnnounce = true;
        target.announce = null;
        target.announceBase64 = false;
      } else if (value is String) {
        target.hasAnnounce = true;
        target.announce = value;
        target.announceBase64 = payload['announceBase64'] == true;
      } else {
        return 'announce must be a string or null';
      }
    }

    if (payload.containsKey('expire')) {
      final value = payload['expire'];
      if (value == null) {
        target.hasExpire = true;
        target.expireAbsolute = null;
        target.expireOffset = null;
      } else if (value is num) {
        target.hasExpire = true;
        target.expireAbsolute = DateTime.fromMillisecondsSinceEpoch(
          value.round() * 1000,
          isUtc: true,
        );
        target.expireOffset = null;
      } else {
        return 'expire must be epoch seconds or null';
      }
    }

    if (payload.containsKey('expireEpoch')) {
      final value = payload['expireEpoch'];
      if (value == null) {
        target.hasExpire = true;
        target.expireAbsolute = null;
        target.expireOffset = null;
      } else if (value is num) {
        target.hasExpire = true;
        target.expireAbsolute = DateTime.fromMillisecondsSinceEpoch(
          value.round() * 1000,
          isUtc: true,
        );
        target.expireOffset = null;
      } else {
        return 'expireEpoch must be a number or null';
      }
    }

    if (payload.containsKey('expireDays')) {
      final value = payload['expireDays'];
      if (value == null) {
        target.hasExpire = true;
        target.expireAbsolute = null;
        target.expireOffset = null;
      } else if (value is num) {
        target.hasExpire = true;
        target.expireAbsolute = null;
        target.expireOffset = Duration(
          seconds: (value.toDouble() * Duration.secondsPerDay).round(),
        );
      } else {
        return 'expireDays must be a number or null';
      }
    }

    if (payload.containsKey('expireHours')) {
      final value = payload['expireHours'];
      if (value == null) {
        target.hasExpire = true;
        target.expireAbsolute = null;
        target.expireOffset = null;
      } else if (value is num) {
        target.hasExpire = true;
        target.expireAbsolute = null;
        target.expireOffset = Duration(
          seconds: (value.toDouble() * Duration.secondsPerHour).round(),
        );
      } else {
        return 'expireHours must be a number or null';
      }
    }

    if (payload.containsKey('expireSeconds')) {
      final value = payload['expireSeconds'];
      if (value == null) {
        target.hasExpire = true;
        target.expireAbsolute = null;
        target.expireOffset = null;
      } else if (value is num) {
        target.hasExpire = true;
        target.expireAbsolute = null;
        target.expireOffset = Duration(seconds: value.round());
      } else {
        return 'expireSeconds must be a number or null';
      }
    }

    if (payload.containsKey('status')) {
      final value = payload['status'];
      if (value == null) {
        target.hasStatus = false;
        target.status = null;
      } else if (value is int && value >= 100 && value <= 599) {
        target.hasStatus = true;
        target.status = value;
      } else {
        return 'status must be an HTTP status code (100-599) or null';
      }
    }

    if (payload.containsKey('responseText')) {
      final value = payload['responseText'];
      if (value == null) {
        target.hasResponseText = false;
        target.responseText = null;
      } else if (value is String) {
        target.hasResponseText = true;
        target.responseText = value;
      } else {
        return 'responseText must be a string or null';
      }
    }

    if (payload.containsKey('retryAfter')) {
      final value = payload['retryAfter'];
      if (value == null) {
        target.hasRetryAfter = false;
        target.retryAfterSeconds = null;
      } else if (value is int && value >= 0) {
        target.hasRetryAfter = true;
        target.retryAfterSeconds = value;
      } else {
        return 'retryAfter must be non-negative seconds or null';
      }
    }

    if (payload.containsKey('retryAfterFormat')) {
      final value = payload['retryAfterFormat'];
      if (value == null) {
        target.hasRetryAfterDate = false;
        target.retryAfterAsHttpDate = false;
      } else if (value == 'date' || value == 'seconds') {
        target.hasRetryAfterDate = true;
        target.retryAfterAsHttpDate = value == 'date';
      } else {
        return 'retryAfterFormat must be "seconds", "date" or null';
      }
    }

    if (payload.containsKey('title')) {
      final value = payload['title'];
      if (value == null) {
        target.hasTitle = false;
        target.title = null;
      } else if (value is String) {
        target.hasTitle = true;
        target.title = value;
      } else {
        return 'title must be a string or null';
      }
    }

    if (payload.containsKey('updateIntervalHours')) {
      final value = payload['updateIntervalHours'];
      if (value == null) {
        target.hasUpdateInterval = false;
        target.updateIntervalHours = null;
      } else if (value is int && value > 0) {
        target.hasUpdateInterval = true;
        target.updateIntervalHours = value;
      } else {
        return 'updateIntervalHours must be a positive integer or null';
      }
    }

    if (payload.containsKey('routing')) {
      final value = payload['routing'];
      if (value == null) {
        target.hasRouting = true;
        target.routing = null;
      } else if (value is String) {
        target.hasRouting = true;
        target.routing = value;
      } else {
        return 'routing must be a string or null';
      }
    }

    if (payload.containsKey('routingEnabled')) {
      final value = payload['routingEnabled'];
      if (value == null) {
        target.hasRoutingEnabled = true;
        target.routingEnabled = null;
      } else if (value is bool) {
        target.hasRoutingEnabled = true;
        target.routingEnabled = value;
      } else {
        return 'routingEnabled must be a boolean or null';
      }
    }

    if (payload.containsKey('delayMs')) {
      final value = payload['delayMs'];
      if (value == null) {
        target.hasDelay = false;
        target.delayMs = null;
      } else if (value is int && value >= 0) {
        target.hasDelay = true;
        target.delayMs = value;
      } else {
        return 'delayMs must be non-negative milliseconds or null';
      }
    }

    return null;
  }

  void _advanceValidators() {
    _revision++;
    final nowSeconds = _truncateToSeconds(_nowUtc());
    _lastModifiedAt =
        nowSeconds.isAfter(_lastModifiedAt)
            ? nowSeconds
            : _lastModifiedAt.add(const Duration(seconds: 1));
  }

  String _cachedEtagFor(String query) =>
      query.isEmpty
          ? '"fake-provider-v$_revision"'
          : '"fake-provider-v$_revision-${query.hashCode.toRadixString(16)}"';

  String get _cachedLastModified => HttpDate.format(_lastModifiedAt);

  Future<void> _handleSubscription(
    HttpRequest request,
    String rawScenario, {
    required bool hasHwid,
  }) async {
    await request.drain<void>();

    final scenario = rawScenario.replaceFirst(RegExp(r'/+$'), '');
    if (scenario == 'live') {
      timesAsked++;
      await answersAfter;
      if (!answers) {
        final connection = await request.response.detachSocket(
          writeHeaders: false,
        );
        connection.destroy();
        return;
      }
    }
    final query = request.uri.queryParameters;
    final origin = _originOf(request);
    final now = _nowUtc();
    final scenarioOverride = control.byScenario[scenario];
    final globalOverride = control.global;

    final delayMs = _pickDelay(
      scenario,
      query,
      scenarioOverride,
      globalOverride,
    );
    if (delayMs != null && delayMs > 0) {
      await Future<void>.delayed(Duration(milliseconds: delayMs));
    }

    final statusOverride = _pickStatus(query, scenarioOverride, globalOverride);

    if (scenario == 'truncated' && statusOverride == null) {
      await _sendTruncated(request, hasHwid: hasHwid);
      return;
    }

    if (scenario == 'redirect' && statusOverride == null) {
      final location = query['location'] ?? '/sub/plain';
      request.response.statusCode = HttpStatus.found;
      request.response.headers.set(HttpHeaders.locationHeader, location);
      _log(
        request,
        HttpStatus.found,
        detail: 'location=$location',
        hasHwid: hasHwid,
      );
      await request.response.close();
      return;
    }

    if (scenario == 'cached' && statusOverride == null) {
      final etag = _cachedEtagFor(request.uri.query);
      final lastModified = _cachedLastModified;
      final ifNoneMatch = request.headers.value(HttpHeaders.ifNoneMatchHeader);
      final ifModifiedSince = request.headers.value(
        HttpHeaders.ifModifiedSinceHeader,
      );
      if (ifNoneMatch == etag || ifModifiedSince == lastModified) {
        request.response.statusCode = HttpStatus.notModified;
        request.response.headers.set(HttpHeaders.etagHeader, etag);
        request.response.headers.set(
          HttpHeaders.lastModifiedHeader,
          lastModified,
        );
        _log(
          request,
          HttpStatus.notModified,
          detail: 'not modified',
          hasHwid: hasHwid,
        );
        await request.response.close();
        return;
      }
    }

    final failureStatus = statusOverride ?? _fixedFailureStatus(scenario);
    if (failureStatus != null && failureStatus != HttpStatus.ok) {
      await _sendFailureScenario(
        request,
        scenario: scenario,
        origin: origin,
        status: failureStatus,
        now: now,
        query: query,
        scenarioOverride: scenarioOverride,
        globalOverride: globalOverride,
        hasHwid: hasHwid,
      );
      return;
    }

    if (scenario == 'empty') {
      final signed = query['signed'] == '1' || query['signed'] == 'true';
      final headers = <String, String>{
        if (signed) 'profile-title': 'Fake Empty',
      };
      _applyHeaderOverrides(
        headers,
        origin: origin,
        now: now,
        query: query,
        scenarioOverride: scenarioOverride,
        globalOverride: globalOverride,
        inMilliseconds: _useMilliseconds(scenario, query),
      );
      await _sendSubscriptionResponse(
        request,
        status: HttpStatus.ok,
        headers: headers,
        body: '',
        detail: signed ? 'empty (signed)' : 'empty (unsigned)',
        hasHwid: hasHwid,
      );
      return;
    }

    final built = _buildWorkingScenario(
      scenario: scenario,
      origin: origin,
      now: now,
      rawQuery: request.uri.query,
      query: query,
      scenarioOverride: scenarioOverride,
      globalOverride: globalOverride,
    );
    if (built == null) {
      await _sendText(
        request,
        HttpStatus.notFound,
        'Unknown fake provider scenario: $scenario\n',
        detail: 'unknown scenario',
        hasHwid: hasHwid,
      );
      return;
    }

    await _sendSubscriptionResponse(
      request,
      status: HttpStatus.ok,
      headers: built.headers,
      body: built.body,
      detail: built.detail,
      hasHwid: hasHwid,
    );
  }

  _BuiltResponse? _buildWorkingScenario({
    required String scenario,
    required String origin,
    required DateTime now,
    required String rawQuery,
    required Map<String, String> query,
    required ControlOverrides? scenarioOverride,
    required ControlOverrides globalOverride,
  }) {
    final headers = <String, String>{};
    var fixtureSet = _fixtures.defaultSet;
    var encoding = query['encoding']?.toLowerCase() ?? 'plain';
    var useHashMetadata = false;
    final inMilliseconds = _useMilliseconds(scenario, query);

    switch (scenario) {
      case 'plain':
      case 'slow':
        headers['profile-title'] = 'Fake Provider';
      case 'live':
        headers['profile-title'] = liveProviderTitle;
        if (movedTo case final address?) headers['new-url'] = '$address';
      case 'base64':
        headers['profile-title'] = 'Fake Provider (Base64)';
        encoding = query['encoding']?.toLowerCase() ?? 'base64';
      case 'clash':
        headers['profile-title'] = 'Fake Provider (Clash)';
        encoding = query['encoding']?.toLowerCase() ?? 'clash';
      case 'wireguard':
        headers['profile-title'] = 'Fake Provider (WireGuard)';
        encoding = query['encoding']?.toLowerCase() ?? 'wireguard';
      case 'hash-meta':
        useHashMetadata = true;
      case 'traffic':
      case 'traffic-ms':
        headers['profile-title'] =
            scenario == 'traffic-ms' ? 'Fake Traffic (ms)' : 'Fake Traffic';
        headers['subscription-userinfo'] = _userinfoHeader(
          expire: now.add(const Duration(days: 30)),
          inMilliseconds: inMilliseconds,
        );
        headers['subscription-refill-date'] = _epochValue(
          now.add(const Duration(days: 14)),
          inMilliseconds: inMilliseconds,
        );
      case 'expiring-3d':
        headers['profile-title'] = 'Fake Expiring 3d';
        headers['subscription-userinfo'] = _userinfoHeader(
          expire: now.add(const Duration(hours: 71)),
          inMilliseconds: inMilliseconds,
        );
      case 'expiring-1d':
        headers['profile-title'] = 'Fake Expiring 1d';
        headers['subscription-userinfo'] = _userinfoHeader(
          expire: now.add(const Duration(hours: 23)),
          inMilliseconds: inMilliseconds,
        );
      case 'expired':
        headers['profile-title'] = 'Fake Expired';
        headers['subscription-userinfo'] = _userinfoHeader(
          expire: now.subtract(const Duration(hours: 2)),
          inMilliseconds: inMilliseconds,
        );
      case 'traffic-hidden':
        headers['profile-title'] = 'Fake Hidden Traffic';
        headers['subscription-userinfo'] = '0';
      case 'announce':
      case 'announce/markdown':
        headers['profile-title'] = 'Fake Announce';
        headers['announce'] = announcePresets['markdown']!;
      case 'announce/lookalike':
        headers['profile-title'] = 'Fake Announce (Lookalike)';
        headers['announce'] = announcePresets['lookalike']!;
      case 'announce/long':
        headers['profile-title'] = 'Fake Announce (Long)';
        headers['announce'] = announcePresets['long']!;
      case 'announce/one-word':
        headers['profile-title'] = 'Fake Announce (Short)';
        headers['announce'] = announcePresets['one-word']!;
      case 'announce/base64':
        headers['profile-title'] = 'Fake Announce (Base64)';
        headers['announce'] = encodeHeaderText(
          announcePresets['base64']!,
          forceBase64: true,
        );
      case 'announce/none':
        headers['profile-title'] = 'Fake Announce';
      case 'links':
        headers['profile-title'] = 'Fake Links';
        headers['profile-web-page-url'] = 'https://portal.example.invalid/';
        headers['support-url'] = 'https://support.example.invalid/help';
      case 'links-non-http':
        headers['profile-title'] = 'Fake Non-HTTP Links';
        headers['profile-web-page-url'] =
            'ftp://portal.example.invalid/account';
        headers['support-url'] = 'custom://support.example.invalid/help';
      case 'aliases':
        headers['subscription-name'] = 'Fake Alias Provider';
        headers['homepage'] = 'https://home.example.invalid/';
      case 'disposition':
        headers['content-disposition'] =
            'attachment; filename="Fallback Disposition.txt"; '
            "filename*=UTF-8''Disposition%20Fake%20UTF8.txt";
      case 'interval':
        headers['profile-title'] = 'Fake Interval';
        headers['profile-update-interval'] = '6';
      case 'cached':
        headers['profile-title'] = 'Fake Cached';
        headers['etag'] = _cachedEtagFor(rawQuery);
        headers['last-modified'] = _cachedLastModified;
      case 'routing':
      case 'autorouting':
        headers['profile-title'] = 'Fake Routing';
        headers['routing'] = 'glitch://autorouting/add/$origin/routing/profile';
      case 'routing-inline':
        headers['profile-title'] = 'Fake Inline Routing';
        headers['routing'] = base64.encode(
          utf8.encode(nativeRoutingProfileJson),
        );
        headers['routing-enable'] = '1';
      case 'routing-off':
        headers['profile-title'] = 'Fake Routing Off';
        headers['routing'] = 'off';
      case 'routing-disable':
        headers['profile-title'] = 'Fake Routing Disabled';
        headers['routing-enable'] = '0';
      case 'per-app':
        headers['profile-title'] = 'Fake Per-App';
        headers['per-app-proxy-mode'] = 'bypass';
        headers['per-app-proxy-list'] =
            'org.example.banking, org.example.localapp';
      case 'move':
        headers['profile-title'] = 'Fake Move';
        headers['new-url'] = '$origin/sub/provider-b';
      case 'move-domain':
        headers['profile-title'] = 'Fake Move Domain';
        headers['new-domain'] = 'localhost';
      case 'fallback':
        headers['profile-title'] = 'Fake Fallback';
        headers['fallback-url'] = '$origin/sub/provider-b';
      case 'provider-a':
        headers['profile-title'] = 'Northwind Fake';
        headers['profile-update-interval'] = '12';
        headers['profile-web-page-url'] = 'https://northwind.example.invalid/';
        headers['support-url'] = 'https://northwind.example.invalid/support';
        headers['subscription-userinfo'] = _userinfoHeader(
          upload: 4 * 1024 * 1024 * 1024,
          download: 18 * 1024 * 1024 * 1024,
          total: 100 * 1024 * 1024 * 1024,
          expire: now.add(const Duration(days: 20)),
          inMilliseconds: inMilliseconds,
        );
        fixtureSet = _fixtures.providerA;
      case 'provider-b':
        headers['profile-title'] = 'Southstar Fake';
        headers['profile-update-interval'] = '24';
        headers['profile-web-page-url'] = 'https://southstar.example.invalid/';
        headers['support-url'] = 'https://southstar.example.invalid/support';
        headers['subscription-userinfo'] = _userinfoHeader(
          upload: 20 * 1024 * 1024 * 1024,
          download: 45 * 1024 * 1024 * 1024,
          total: 100 * 1024 * 1024 * 1024,
          expire: now.add(const Duration(days: 5)),
          inMilliseconds: inMilliseconds,
        );
        fixtureSet = _fixtures.providerB;
      case 'provider-c':
        headers['profile-title'] = 'Westgate Fake';
        headers['profile-update-interval'] = '6';
        headers['profile-web-page-url'] = 'https://westgate.example.invalid/';
        headers['support-url'] = 'https://westgate.example.invalid/support';
        headers['subscription-userinfo'] = _userinfoHeader(
          upload: 2 * 1024 * 1024 * 1024,
          download: 7 * 1024 * 1024 * 1024,
          total: 0,
          expire: now.add(const Duration(days: 60)),
          inMilliseconds: inMilliseconds,
        );
        fixtureSet = _fixtures.providerC;
      default:
        return null;
    }

    _applyHeaderOverrides(
      headers,
      origin: origin,
      now: now,
      query: query,
      scenarioOverride: scenarioOverride,
      globalOverride: globalOverride,
      inMilliseconds: inMilliseconds,
    );

    final links = scenario == 'live' ? _liveLinks : fixtureSet.links;
    if (useHashMetadata) {
      final expire = now.add(const Duration(days: 30));
      final metadataLines = [
        '#profile-title: Fake Body Metadata',
        '#subscription-userinfo: ${_userinfoHeader(expire: expire, inMilliseconds: inMilliseconds)}',
        '#profile-update-interval: 4',
        '#profile-web-page-url: https://portal.example.invalid/',
        '#support-url: https://support.example.invalid/help',
        '#announce: Delivered in *body* **metadata** lines.',
      ];
      final rawText = '${[...metadataLines, ...links].join('\n')}\n';
      if (encoding == 'base64') {
        return _BuiltResponse(
          headers: headers,
          body: base64.encode(utf8.encode(rawText)),
          detail: '${links.length} servers, hash-meta base64',
        );
      }
      return _BuiltResponse(
        headers: headers,
        body: rawText,
        detail: '${links.length} servers, hash-meta',
      );
    }

    final String body;
    final String formatLabel;
    switch (encoding) {
      case 'base64':
        body = base64.encode(utf8.encode('${links.join('\n')}\n'));
        formatLabel = '${links.length} servers, base64';
      case 'clash':
        body = fixtureSet.clashYaml;
        formatLabel = 'clash yaml';
      case 'wireguard':
      case 'ini':
        body = fixtureSet.wireguardIni;
        formatLabel = 'wireguard ini';
      default:
        body = '${links.join('\n')}\n';
        formatLabel = '${links.length} servers, plain';
    }

    return _BuiltResponse(headers: headers, body: body, detail: formatLabel);
  }

  void _applyHeaderOverrides(
    Map<String, String> headers, {
    required String origin,
    required DateTime now,
    required Map<String, String> query,
    required ControlOverrides? scenarioOverride,
    required ControlOverrides globalOverride,
    required bool inMilliseconds,
  }) {
    final queryTitle = query['title'];
    if (queryTitle != null && queryTitle.isNotEmpty) {
      headers['profile-title'] = encodeHeaderText(
        queryTitle,
        forceBase64: query['title_base64'] == '1',
      );
    } else if (query['title_base64'] == '1' &&
        headers.containsKey('profile-title')) {
      headers['profile-title'] = encodeHeaderText(
        headers['profile-title']!,
        forceBase64: true,
      );
    }

    final queryInterval = int.tryParse(query['interval'] ?? '');
    if (queryInterval != null && queryInterval > 0) {
      headers['profile-update-interval'] = '$queryInterval';
    }

    final queryWebPage = query['web_page_url'];
    if (queryWebPage != null && queryWebPage.isNotEmpty) {
      headers['profile-web-page-url'] = queryWebPage;
    }

    final querySupport = query['support_url'];
    if (querySupport != null && querySupport.isNotEmpty) {
      headers['support-url'] = querySupport;
    }

    final queryRouting = query['routing'];
    if (queryRouting != null && queryRouting.isNotEmpty) {
      switch (queryRouting) {
        case 'inline':
          headers['routing'] = base64.encode(
            utf8.encode(nativeRoutingProfileJson),
          );
          headers['routing-enable'] = '1';
        case 'autorouting':
          headers['routing'] =
              'glitch://autorouting/add/$origin/routing/profile';
        case 'off':
          headers['routing'] = 'off';
        case 'disable':
          headers.remove('routing');
          headers['routing-enable'] = '0';
        default:
          headers['routing'] = queryRouting;
      }
    }

    final queryPerAppMode = query['per_app_mode'];
    if (queryPerAppMode != null && queryPerAppMode.isNotEmpty) {
      headers['per-app-proxy-mode'] = queryPerAppMode;
      headers.putIfAbsent(
        'per-app-proxy-list',
        () => 'org.example.banking, org.example.localapp',
      );
    }
    final queryPerAppList = query['per_app_list'];
    if (queryPerAppList != null && queryPerAppList.isNotEmpty) {
      headers['per-app-proxy-list'] = queryPerAppList;
    }

    final queryNewUrl = query['new_url'];
    if (queryNewUrl != null && queryNewUrl.isNotEmpty) {
      headers['new-url'] = queryNewUrl;
    }
    final queryNewDomain = query['new_domain'];
    if (queryNewDomain != null && queryNewDomain.isNotEmpty) {
      headers['new-domain'] = queryNewDomain;
    }
    final queryFallbackUrl = query['fallback_url'];
    if (queryFallbackUrl != null && queryFallbackUrl.isNotEmpty) {
      headers['fallback-url'] = queryFallbackUrl;
    }

    final queryAnnounce = query['announce'];
    if (queryAnnounce != null) {
      if (queryAnnounce.isEmpty || queryAnnounce == 'none') {
        headers.remove('announce');
      } else if (announcePresets.containsKey(queryAnnounce)) {
        headers['announce'] = encodeHeaderText(
          announcePresets[queryAnnounce]!,
          forceBase64: queryAnnounce == 'base64',
        );
      } else {
        headers['announce'] = encodeHeaderText(queryAnnounce);
      }
    }

    _applyTrafficQuery(
      headers,
      now: now,
      query: query,
      inMilliseconds: inMilliseconds,
    );
    _applyRefillQuery(
      headers,
      now: now,
      query: query,
      inMilliseconds: inMilliseconds,
    );

    for (final override in [
      globalOverride,
      if (scenarioOverride != null) scenarioOverride,
    ]) {
      if (override.hasTitle) {
        if (override.title == null || override.title!.isEmpty) {
          headers.remove('profile-title');
        } else {
          headers['profile-title'] = encodeHeaderText(override.title!);
        }
      }
      if (override.hasUpdateInterval) {
        if (override.updateIntervalHours == null) {
          headers.remove('profile-update-interval');
        } else {
          headers['profile-update-interval'] =
              '${override.updateIntervalHours}';
        }
      }
      if (override.hasAnnounce) {
        if (override.announce == null) {
          headers.remove('announce');
        } else {
          headers['announce'] = encodeHeaderText(
            override.announce!,
            forceBase64: override.announceBase64,
          );
        }
      }
      if (override.hasExpire) {
        final DateTime? expire =
            override.expireAbsolute ??
            (override.expireOffset == null
                ? null
                : now.add(override.expireOffset!));
        if (expire == null) {
          headers.remove('subscription-userinfo');
        } else {
          headers['subscription-userinfo'] = _userinfoWithExpire(
            headers['subscription-userinfo'],
            expire: expire,
            inMilliseconds: inMilliseconds,
          );
        }
      }
      if (override.hasRouting) {
        if (override.routing == null) {
          headers.remove('routing');
        } else {
          headers['routing'] = override.routing!;
        }
      }
      if (override.hasRoutingEnabled) {
        if (override.routingEnabled == null) {
          headers.remove('routing-enable');
        } else {
          headers['routing-enable'] = override.routingEnabled! ? '1' : '0';
        }
      }
    }
  }

  void _applyTrafficQuery(
    Map<String, String> headers, {
    required DateTime now,
    required Map<String, String> query,
    required bool inMilliseconds,
  }) {
    if (query['hide_traffic'] == '1' || query['hide_traffic'] == 'true') {
      headers['subscription-userinfo'] = '0';
      return;
    }

    final hasUpload = query.containsKey('upload');
    final hasDownload = query.containsKey('download');
    final hasTotal = query.containsKey('total');
    final expire = _parseExpireQuery(now, query);
    if (!hasUpload && !hasDownload && !hasTotal && expire == null) return;

    final upload = int.tryParse(query['upload'] ?? '') ?? defaultTrafficUpload;
    final download =
        int.tryParse(query['download'] ?? '') ?? defaultTrafficDownload;
    final total = int.tryParse(query['total'] ?? '') ?? defaultTrafficTotal;
    headers['subscription-userinfo'] = _userinfoHeader(
      upload: upload,
      download: download,
      total: total,
      expire: expire,
      inMilliseconds: inMilliseconds,
    );
  }

  void _applyRefillQuery(
    Map<String, String> headers, {
    required DateTime now,
    required Map<String, String> query,
    required bool inMilliseconds,
  }) {
    final days = double.tryParse(query['refill_days'] ?? '');
    if (days != null) {
      headers['subscription-refill-date'] = _epochValue(
        now.add(Duration(seconds: (days * Duration.secondsPerDay).round())),
        inMilliseconds: inMilliseconds,
      );
      return;
    }
    final hours = double.tryParse(query['refill_hours'] ?? '');
    if (hours != null) {
      headers['subscription-refill-date'] = _epochValue(
        now.add(Duration(seconds: (hours * Duration.secondsPerHour).round())),
        inMilliseconds: inMilliseconds,
      );
    }
  }

  DateTime? _parseExpireQuery(DateTime now, Map<String, String> query) {
    final epoch = int.tryParse(query['expire'] ?? '');
    if (epoch != null && epoch > 0) {
      return DateTime.fromMillisecondsSinceEpoch(epoch * 1000, isUtc: true);
    }
    final days = double.tryParse(query['expire_days'] ?? '');
    if (days != null) {
      return now.add(
        Duration(seconds: (days * Duration.secondsPerDay).round()),
      );
    }
    final hours = double.tryParse(query['expire_hours'] ?? '');
    if (hours != null) {
      return now.add(
        Duration(seconds: (hours * Duration.secondsPerHour).round()),
      );
    }
    final seconds = int.tryParse(query['expire_seconds'] ?? '');
    if (seconds != null) {
      return now.add(Duration(seconds: seconds));
    }
    return null;
  }

  Future<void> _sendFailureScenario(
    HttpRequest request, {
    required String scenario,
    required String origin,
    required int status,
    required DateTime now,
    required Map<String, String> query,
    required ControlOverrides? scenarioOverride,
    required ControlOverrides globalOverride,
    required bool hasHwid,
  }) async {
    final headers = <String, String>{};
    String body = '';
    final inMilliseconds = _useMilliseconds(scenario, query);

    final customText =
        scenarioOverride?.hasResponseText == true
            ? scenarioOverride!.responseText
            : globalOverride.hasResponseText
            ? globalOverride.responseText
            : query['text'];

    final retryAfter =
        scenarioOverride?.hasRetryAfter == true
            ? scenarioOverride!.retryAfterSeconds
            : globalOverride.hasRetryAfter
            ? globalOverride.retryAfterSeconds
            : int.tryParse(query['retry_after'] ?? '');

    final retryAfterAsDate =
        scenarioOverride?.hasRetryAfterDate == true
            ? scenarioOverride!.retryAfterAsHttpDate
            : globalOverride.hasRetryAfterDate
            ? globalOverride.retryAfterAsHttpDate
            : scenario == '429-date' || query['retry_after_format'] == 'date';

    String formatRetryAfter(int seconds) =>
        retryAfterAsDate
            ? HttpDate.format(now.add(Duration(seconds: seconds)))
            : '$seconds';

    switch (status) {
      case HttpStatus.noContent:
        final unsigned =
            scenario == '204-unsigned' ||
            query['signed'] == '0' ||
            query['signed'] == 'false';
        if (!unsigned) {
          headers['profile-title'] = 'Fake Empty 204';
        }
      case HttpStatus.paymentRequired:
        headers['profile-title'] = 'Fake Ended';
        headers['subscription-userinfo'] = _userinfoHeader(
          expire: now.subtract(const Duration(hours: 1)),
          inMilliseconds: inMilliseconds,
        );
        _applyHeaderOverrides(
          headers,
          origin: origin,
          now: now,
          query: query,
          scenarioOverride: scenarioOverride,
          globalOverride: globalOverride,
          inMilliseconds: inMilliseconds,
        );
        body = customText ?? '';
      case HttpStatus.forbidden:
        body =
            customText ??
            'Access denied: subscription token suspended by fake provider.';
      case HttpStatus.notFound:
        body = customText ?? 'Subscription not found on fake provider.';
      case HttpStatus.requestTimeout:
        body = customText ?? 'Request timeout simulated by fake provider.';
      case HttpStatus.gone:
        body =
            customText ?? 'Subscription permanently removed by fake provider.';
      case HttpStatus.tooManyRequests:
        headers['retry-after'] = formatRetryAfter(retryAfter ?? 3);
        body = customText ?? 'Too many requests; retry later.';
      case HttpStatus.internalServerError:
        body =
            customText ?? 'Internal server error simulated by fake provider.';
      default:
        if (retryAfter != null) {
          headers['retry-after'] = formatRetryAfter(retryAfter);
        }
        body = customText ?? 'HTTP $status from fake provider ($scenario).';
    }

    await _sendSubscriptionResponse(
      request,
      status: status,
      headers: headers,
      body: body,
      detail: 'status $status',
      hasHwid: hasHwid,
    );
  }

  Future<void> _sendTruncated(
    HttpRequest request, {
    required bool hasHwid,
  }) async {
    final partial = _fixtures.defaultSet.links.first.substring(0, 48);
    final bytes = utf8.encode(partial);
    final declaredLength = bytes.length + 4096;

    final response = request.response;
    response.statusCode = HttpStatus.ok;
    response.headers.contentType = ContentType.text;
    response.headers.set('profile-title', 'Fake Truncated');
    response.contentLength = declaredLength;

    final socket = await response.detachSocket(writeHeaders: true);
    _log(
      request,
      HttpStatus.ok,
      detail: 'truncated ${bytes.length}/$declaredLength B',
      hasHwid: hasHwid,
    );
    try {
      socket.add(bytes);
      await socket.flush();
    } on SocketException {
      // Client disconnected before flush completed.
    } finally {
      socket.destroy();
    }
  }

  Future<void> _sendSubscriptionResponse(
    HttpRequest request, {
    required int status,
    required Map<String, String> headers,
    required String body,
    required String detail,
    required bool hasHwid,
  }) async {
    final response = request.response;
    response.statusCode = status;
    response.headers.contentType = ContentType.text;
    headers.forEach((name, value) {
      response.headers.set(name, value, preserveHeaderCase: false);
    });
    final bytes = utf8.encode(body);
    if (status != HttpStatus.noContent && status != HttpStatus.notModified) {
      response.contentLength = bytes.length;
      response.add(bytes);
    }
    _log(
      request,
      status,
      detail: '$detail, ${bytes.length} B',
      hasHwid: hasHwid,
    );
    await response.close();
  }

  Future<void> _sendJson(
    HttpRequest request,
    int status,
    String body, {
    required String detail,
    required bool hasHwid,
  }) async {
    final bytes = utf8.encode(body);
    final response = request.response;
    response.statusCode = status;
    response.headers.contentType = ContentType.json;
    response.contentLength = bytes.length;
    response.add(bytes);
    _log(request, status, detail: detail, hasHwid: hasHwid);
    await response.close();
  }

  Future<void> _sendText(
    HttpRequest request,
    int status,
    String body, {
    required String detail,
    required bool hasHwid,
  }) async {
    final bytes = utf8.encode(body);
    final response = request.response;
    response.statusCode = status;
    response.headers.contentType = ContentType.text;
    response.contentLength = bytes.length;
    response.add(bytes);
    _log(request, status, detail: detail, hasHwid: hasHwid);
    await response.close();
  }

  int? _pickDelay(
    String scenario,
    Map<String, String> query,
    ControlOverrides? scenarioOverride,
    ControlOverrides globalOverride,
  ) {
    if (scenarioOverride?.hasDelay == true) return scenarioOverride!.delayMs;
    if (globalOverride.hasDelay) return globalOverride.delayMs;
    final queryDelay = int.tryParse(query['delay_ms'] ?? '');
    if (queryDelay != null && queryDelay >= 0) return queryDelay;
    if (scenario == 'slow') return _slowDelay.inMilliseconds;
    return null;
  }

  int? _pickStatus(
    Map<String, String> query,
    ControlOverrides? scenarioOverride,
    ControlOverrides globalOverride,
  ) {
    if (scenarioOverride?.hasStatus == true) return scenarioOverride!.status;
    if (globalOverride.hasStatus) return globalOverride.status;
    final queryStatus = int.tryParse(query['status'] ?? '');
    if (queryStatus != null && queryStatus >= 100 && queryStatus <= 599) {
      return queryStatus;
    }
    return null;
  }

  int? _fixedFailureStatus(String scenario) => switch (scenario) {
    '204' || '204-unsigned' => HttpStatus.noContent,
    '402' => HttpStatus.paymentRequired,
    '403' => HttpStatus.forbidden,
    '404' => HttpStatus.notFound,
    '408' => HttpStatus.requestTimeout,
    '410' => HttpStatus.gone,
    '429' || '429-date' => HttpStatus.tooManyRequests,
    '500' => HttpStatus.internalServerError,
    _ => null,
  };

  bool _useMilliseconds(String scenario, Map<String, String> query) =>
      scenario == 'traffic-ms' || query['epoch_unit']?.toLowerCase() == 'ms';

  String _originOf(HttpRequest request) {
    final hostHeader = request.headers.value(HttpHeaders.hostHeader)?.trim();
    if (hostHeader != null && hostHeader.isNotEmpty) {
      return '$_scheme://$hostHeader';
    }
    return '$baseUri';
  }

  String _userinfoHeader({
    int upload = defaultTrafficUpload,
    int download = defaultTrafficDownload,
    int total = defaultTrafficTotal,
    DateTime? expire,
    bool inMilliseconds = false,
  }) => [
    'upload=$upload',
    'download=$download',
    'total=$total',
    if (expire != null)
      'expire=${_epochValue(expire, inMilliseconds: inMilliseconds)}',
  ].join('; ');

  String _userinfoWithExpire(
    String? existing, {
    required DateTime expire,
    bool inMilliseconds = false,
  }) {
    if (existing == null || existing == '0') {
      return _userinfoHeader(expire: expire, inMilliseconds: inMilliseconds);
    }
    final pairs = <String, String>{};
    for (final entry in existing.split(';')) {
      final equals = entry.indexOf('=');
      if (equals <= 0) continue;
      pairs[entry.substring(0, equals).trim().toLowerCase()] =
          entry.substring(equals + 1).trim();
    }
    pairs['expire'] = _epochValue(expire, inMilliseconds: inMilliseconds);
    return [
      for (final entry in pairs.entries) '${entry.key}=${entry.value}',
    ].join('; ');
  }

  String _epochValue(DateTime instant, {required bool inMilliseconds}) {
    final seconds = instant.toUtc().millisecondsSinceEpoch ~/ 1000;
    return inMilliseconds ? '${seconds * 1000}' : '$seconds';
  }

  static DateTime _truncateToSeconds(DateTime instant) =>
      DateTime.fromMillisecondsSinceEpoch(
        (instant.toUtc().millisecondsSinceEpoch ~/ 1000) * 1000,
        isUtc: true,
      );

  String? _optionalString(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  void _log(
    HttpRequest request,
    int status, {
    required String detail,
    required bool hasHwid,
  }) {
    final timestamp = _nowUtc().toIso8601String();
    final target =
        request.uri.hasQuery
            ? '${request.uri.path}?${request.uri.query}'
            : request.uri.path;
    final hwidNote = hasHwid ? ' hwid=yes' : '';
    final line =
        '$timestamp ${request.method} $target -> $status ($detail)$hwidNote';
    _onLog?.call(line);
  }
}

class _BuiltResponse {
  const _BuiltResponse({
    required this.headers,
    required this.body,
    required this.detail,
  });

  final Map<String, String> headers;
  final String body;
  final String detail;
}
