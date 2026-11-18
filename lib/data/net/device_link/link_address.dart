// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

typedef LinkInterface = ({String name, List<InternetAddress> addresses});

/// The address a listener binds to: the device's own IPv4 address on its Wi-Fi
/// or Ethernet LAN, or null when it has none.
///
/// The tunnel's interface also holds a private address,
/// so "a private address" would let the listener sit inside the tunnel. A
/// candidate must be private and on an interface that is not a tunnel,
/// virtual machine or container bridge by its name, and a LAN interface by
/// name comes before any other.
Future<InternetAddress?> findLinkAddress({
  Future<List<LinkInterface>> Function() listInterfaces = _listInterfaces,
}) async {
  final candidates = <(int, InternetAddress)>[];
  for (final interface in await listInterfaces()) {
    final name = interface.name.toLowerCase();
    if (_excluded.hasMatch(name)) continue;
    for (final address in interface.addresses) {
      if (!_isPrivate(address)) continue;
      candidates.add((_lan.hasMatch(name) ? 0 : 1, address));
    }
  }
  if (candidates.isEmpty) return null;
  candidates.sort((first, second) => first.$1.compareTo(second.$1));
  return candidates.first.$2;
}

Future<List<LinkInterface>> _listInterfaces() async => [
  for (final interface in await NetworkInterface.list(
    type: InternetAddressType.IPv4,
  ))
    (name: interface.name, addresses: interface.addresses),
];

/// Tunnels and virtual adapters, by the names the platforms give them.
final _excluded = RegExp(
  r'tun|tap|wg|wireguard|ppp|ipsec|vpn|glitch|amnezia|awg|mihomo|xray|'
  r'docker|veth|vethernet|vmware|virtualbox|vbox|hyper-v|wsl|br-|virbr|'
  r'bluetooth|loopback|dummy|rmnet|ccmni',
);

/// The names of the interfaces a LAN lives on: Android's wlan and eth, Linux
/// and macOS's en and eth, Windows's Wi-Fi and Ethernet.
final _lan = RegExp(r'^(wlan|eth|en\d|wi-fi|wifi|ethernet|wl)');

bool _isPrivate(InternetAddress address) {
  final bytes = address.rawAddress;
  if (address.type != InternetAddressType.IPv4) return false;
  return bytes[0] == 10 ||
      (bytes[0] == 172 && bytes[1] >= 16 && bytes[1] <= 31) ||
      (bytes[0] == 192 && bytes[1] == 168);
}

/// Whether a link may bind to or connect to [address]: a private IPv4 address
/// (10/8, 172.16/12, 192.168/16). Loopback is not one: a scanned code could
/// aim the device at any of its own local ports.
///
/// The link is a LAN protocol. A listener on another address would answer from
/// beyond the LAN, and a client sent to one by a scanned code would leave from
/// the device's real address while a tunnel reads connected, since on Android
/// the app's own package is outside its tunnel. An IPv4-mapped IPv6 address is
/// not IPv4 here: `::ffff:0.0.0.0` binds every interface.
bool isLinkAddress(InternetAddress address) => _isPrivate(address);

/// What decides whether a link may use an address; `isLinkAddress` outside
/// tests.
typedef LinkAddressRule = bool Function(InternetAddress address);
