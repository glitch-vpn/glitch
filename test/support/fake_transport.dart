// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/update_routes.dart';

import 'ended_leave.dart';

extension FetchResponseTestText on FetchResponse {
  String get text => utf8.decode(body, allowMalformed: true);
}

typedef FetchCall =
    ({
      Uri url,
      UpdateOwner owner,
      String? etag,
      String? lastModified,
      String? hwid,
      FetchLeave? letThrough,
    });

/// Hands back queued responses in order and records how it was asked. The last
/// queued response answers any call past the end, so a test that only cares
/// about the first fetch need not pad the list.
class FakeSubscriptionTransport implements SubscriptionTransport {
  FakeSubscriptionTransport(this.responses);

  final List<FetchResponse> responses;
  final List<FetchCall> calls = [];
  int _index = 0;

  @override
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
    FetchLeave? letThrough,
    bool sharesTime = false,
    Duration spent = Duration.zero,
  }) async {
    calls.add((
      url: url,
      owner: owner,
      etag: etag,
      lastModified: lastModified,
      hwid: hwid,
      letThrough: letThrough,
    ));
    final at = _index < responses.length ? _index : responses.length - 1;
    _index++;
    endLeave(letThrough, responses[at]);
    return responses[at];
  }
}

/// Throws for one host and answers normally for the rest, so a test can put a
/// defect in the middle of a sweep.
class ThrowingSubscriptionTransport extends FakeSubscriptionTransport {
  ThrowingSubscriptionTransport(super.responses, {required this.throwingHost});

  final String throwingHost;

  @override
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
    FetchLeave? letThrough,
    bool sharesTime = false,
    Duration spent = Duration.zero,
  }) {
    if (url.host == throwingHost) {
      throw const FormatException('Invalid UTF-8 byte');
    }
    return super.get(
      url,
      owner: owner,
      etag: etag,
      lastModified: lastModified,
      hwid: hwid,
      letThrough: letThrough,
    );
  }
}

/// Answers [failingHost] with a 404 and the rest normally, so a test can fail
/// one subscription in a sweep of several.
class FailingSubscriptionTransport extends FakeSubscriptionTransport {
  FailingSubscriptionTransport(super.responses, {required this.failingHost});

  final String failingHost;

  @override
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
    FetchLeave? letThrough,
    bool sharesTime = false,
    Duration spent = Duration.zero,
  }) {
    if (url.host != failingHost) {
      return super.get(
        url,
        owner: owner,
        etag: etag,
        lastModified: lastModified,
        hwid: hwid,
        letThrough: letThrough,
      );
    }
    calls.add((
      url: url,
      owner: owner,
      etag: etag,
      lastModified: lastModified,
      hwid: hwid,
      letThrough: letThrough,
    ));
    return Future.value(fetchResponse(404));
  }
}

/// Holds every fetch until [release], so a caller can be caught mid-request
/// while a second call is made. [entered] completes as the first one arrives.
class HeldSubscriptionTransport extends FakeSubscriptionTransport {
  HeldSubscriptionTransport(super.responses);

  final Completer<void> _hold = Completer<void>();
  final Completer<void> entered = Completer<void>();

  void release() => _hold.complete();

  @override
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
    FetchLeave? letThrough,
    bool sharesTime = false,
    Duration spent = Duration.zero,
  }) async {
    if (!entered.isCompleted) entered.complete();
    await _hold.future;
    return super.get(
      url,
      owner: owner,
      etag: etag,
      lastModified: lastModified,
      hwid: hwid,
      letThrough: letThrough,
    );
  }
}

FetchResponse fetchResponse(
  int status, {
  String body = '',
  String? etag,
  String? lastModified,
  Duration? retryAfter,
  Map<String, String> headers = const {},
  bool everyHopOnUsersNetwork = true,
  bool anyHopHttps = false,
  List<Uri> asked = const [],
}) => FetchResponse(
  status: StatusCode(status),
  asked: asked,
  everyHopOnUsersNetwork: everyHopOnUsersNetwork,
  anyHopHttps: anyHopHttps,
  etag: etag,
  lastModified: lastModified,
  retryAfter: retryAfter,
  headers: headers,
  body: Uint8List.fromList(utf8.encode(body)),
);

/// Runs [onRequest] as a request to [host] arrives, so a test can change the
/// store while a fetch is in flight.
class InterceptingSubscriptionTransport extends FakeSubscriptionTransport {
  InterceptingSubscriptionTransport(
    super.responses, {
    required this.host,
    required this.onRequest,
  });

  final String host;
  final Future<void> Function() onRequest;

  @override
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
    FetchLeave? letThrough,
    bool sharesTime = false,
    Duration spent = Duration.zero,
  }) async {
    if (url.host == host) await onRequest();
    return super.get(
      url,
      owner: owner,
      etag: etag,
      lastModified: lastModified,
      hwid: hwid,
      letThrough: letThrough,
    );
  }
}

/// A download of the user's own, for a suite that is not about whose servers carry it.
extension UserDownload on SubscriptionTransport {
  Future<FetchResponse> getForUser(
    Uri url, {
    String? etag,
    String? lastModified,
    String? hwid,
    FetchLeave? letThrough,
  }) => get(
    url,
    owner: const UserOwner(),
    etag: etag,
    lastModified: lastModified,
    hwid: hwid,
    letThrough: letThrough,
  );
}
