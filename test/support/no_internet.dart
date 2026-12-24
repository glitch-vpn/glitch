// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

/// Closes https to the app, whose own calls to the internet are all https. The
/// day a release is out, its window would lie over Home.
class NoInternet extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)
        ..connectionFactory =
            (address, _, _) async =>
                address.isScheme('https')
                    ? throw const SocketException('No internet in a scenario')
                    : Socket.startConnect(address.host, address.port);
}
