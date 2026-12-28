// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'localhost_certificate.dart';

/// Closes https to the app, bar a server on this device that shows
/// [localhostCertificate]: all the app's own calls to the internet use it.
class NoInternet extends HttpOverrides {
  final _onThisDevice = SecurityContext(withTrustedRoots: false)
    ..setTrustedCertificatesBytes(utf8.encode(localhostCertificate));

  @override
  HttpClient createHttpClient(SecurityContext? context) => super
      .createHttpClient(context)
    ..connectionFactory =
        (address, _, _) async => switch (address) {
          Uri(scheme: 'https', host: '127.0.0.1') => SecureSocket.startConnect(
            address.host,
            address.port,
            context: _onThisDevice,
          ),
          Uri(scheme: 'https') =>
            throw const SocketException('No internet in a scenario'),
          _ => Socket.startConnect(address.host, address.port),
        };
}
