// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/net/device_link/link_address.dart';

LinkInterface _interface(String name, List<String> addresses) => (
  name: name,
  addresses: [for (final address in addresses) InternetAddress(address)],
);

Future<String?> _find(List<LinkInterface> interfaces) async =>
    (await findLinkAddress(listInterfaces: () async => interfaces))?.address;

void main() {
  group('isLinkAddress', () {
    test('takes private IPv4 and loopback', () {
      for (final text in [
        '10.1.2.3',
        '172.16.0.1',
        '172.31.255.254',
        '192.168.0.9',
        '127.0.0.1',
      ]) {
        expect(isLinkAddress(InternetAddress(text)), isTrue, reason: text);
      }
    });

    test('refuses everything else', () {
      for (final text in [
        '8.8.8.8',
        '172.32.0.1',
        '172.15.0.1',
        '169.254.1.1',
        '100.64.0.1',
        '0.0.0.0',
        '::',
        '::1',
        '::ffff:0.0.0.0',
        '::ffff:192.168.1.5',
        'fe80::1',
      ]) {
        expect(isLinkAddress(InternetAddress(text)), isFalse, reason: text);
      }
    });
  });

  test('the Wi-Fi address is taken', () async {
    expect(
      await _find([
        _interface('lo', ['127.0.0.1']),
        _interface('wlan0', ['192.168.50.7']),
      ]),
      '192.168.50.7',
    );
  });

  test('the tunnel holds a private address too and is never taken', () async {
    expect(
      await _find([
        _interface('tun0', ['10.0.0.2']),
        _interface('wlan0', ['192.168.50.7']),
      ]),
      '192.168.50.7',
    );
    expect(
      await _find([
        _interface('tun0', ['10.0.0.2']),
      ]),
      isNull,
    );
    expect(
      await _find([
        _interface('Glitch VPN', ['10.0.0.2']),
      ]),
      isNull,
    );
  });

  test('a LAN interface by name comes before another', () async {
    expect(
      await _find([
        _interface('Local Area Connection* 3', ['192.168.137.1']),
        _interface('Wi-Fi', ['172.20.1.9']),
      ]),
      '172.20.1.9',
    );
  });

  test(
    'containers, virtual machines, public and link-local are skipped',
    () async {
      expect(
        await _find([
          _interface('docker0', ['172.17.0.1']),
          _interface('vEthernet (WSL)', ['172.28.0.1']),
          _interface('eth0', ['169.254.3.4']),
          _interface('rmnet_data0', ['100.64.1.2']),
          _interface('wlan0', ['8.8.8.8']),
          _interface('wlan1', ['fe80::1']),
        ]),
        isNull,
      );
    },
  );

  test('no interface, no address', () async {
    expect(await _find(const []), isNull);
  });
}
