// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

typedef LinkInterface = ({String name, List<InternetAddress> addresses});

/// The address a listener binds to: this device's private IPv4 address on an
/// interface that is not a tunnel, or null when it has none or the platform
/// will not list its interfaces.
///
/// The TV's listener is the only user, so the names are Android's. A tunnel's
/// interface holds a private address too, so "a private address" alone would
/// let the listener sit inside the tunnel.
Future<InternetAddress?> findLinkAddress({
  Future<List<LinkInterface>> Function() listInterfaces = _listInterfaces,
}) async {
  final List<LinkInterface> interfaces;
  try {
    interfaces = await listInterfaces();
  } on Object {
    return null;
  }
  InternetAddress? other;
  for (final interface in interfaces) {
    final name = interface.name.toLowerCase();
    if (_tunnel.hasMatch(name)) continue;
    for (final address in interface.addresses) {
      if (!_isPrivate(address)) continue;
      if (_wifiOrEthernet.hasMatch(name)) return address;
      other ??= address;
    }
  }
  return other;
}

Future<List<LinkInterface>> _listInterfaces() async => [
  for (final interface in await NetworkInterface.list(
    type: InternetAddressType.IPv4,
  ))
    (name: interface.name, addresses: interface.addresses),
];

/// Wi-Fi and Ethernet by Android's names. A hotspot, tethering or Wi-Fi Direct
/// interface (`ap0`, `p2p0`) also holds a private address and comes after.
final _wifiOrEthernet = RegExp(r'^(wlan|eth)\d');

/// The names Android and the VPN engines give tunnels, and the cellular
/// interfaces whose private addresses are the carrier's.
final _tunnel = RegExp(r'tun|tap|wg|ppp|ipsec|rmnet|ccmni|dummy');

bool _isPrivate(InternetAddress address) {
  final bytes = address.rawAddress;
  if (address.type != InternetAddressType.IPv4) return false;
  return bytes[0] == 10 ||
      (bytes[0] == 172 && bytes[1] >= 16 && bytes[1] <= 31) ||
      (bytes[0] == 192 && bytes[1] == 168);
}

/// Whether a link may bind to or connect to [address]: a private IPv4 address
/// (10/8, 172.16/12, 192.168/16). Loopback is not one, and an IPv4-mapped IPv6
/// address is not IPv4 here (`::ffff:0.0.0.0` binds every interface).
bool isLinkAddress(InternetAddress address) => _isPrivate(address);

/// What decides whether a link may use an address; `isLinkAddress` outside
/// tests.
typedef LinkAddressRule = bool Function(InternetAddress address);

/// The addresses of every interface of this device, loopback and link-local
/// included, read when called.
typedef LinkOwnAddresses = Future<Iterable<InternetAddress>> Function();

Future<Iterable<InternetAddress>> listOwnAddresses() async => [
  for (final interface in await NetworkInterface.list(
    includeLoopback: true,
    includeLinkLocal: true,
  ))
    ...interface.addresses,
];
