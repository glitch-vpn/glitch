// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// The text a phone's camera reads to join the network: the standard Wi-Fi
/// code, WPA with the name and the password, a backslash before every
/// `\ ; , : "` in either.
String wifiJoinPayload({required String name, required String passphrase}) {
  String escaped(String text) =>
      text.replaceAllMapped(RegExp(r'[\\;,:"]'), (match) => '\\${match[0]}');
  return 'WIFI:T:WPA;S:${escaped(name)};P:${escaped(passphrase)};;';
}
