// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../test/support/localhost_certificate.dart';
import '../../tool/fake_provider/vless_server.dart';

/// Nobody answers there.
const _falseAddress = '192.0.2.1';

/// A VPN server whose link names it, and two DNS servers that know that name
/// alone: the PC's own gives the server's address, the network's a false one.
/// For installed.Tests.ps1, which gives the PC the addresses first.
///
/// Arguments: the name, the server's address, which DNS over HTTPS gives for
/// that name too, and the address of the network's DNS server.
Future<void> main(List<String> arguments) async {
  final [name, address, networkDns] = arguments;
  final server = await FakeVlessServer.start(
    name: 'Named 03',
    address: InternetAddress(address),
    certificate: (context: localhostServerContext(), pem: localhostCertificate),
  );
  await _answerFor(name, address, at: InternetAddress.loopbackIPv4);
  await _answerFor(name, _falseAddress, at: InternetAddress(networkDns));
  stdout
    ..writeln('Named 03 answers: ${server.page}')
    ..writeln('Named 03 is ${Uri.parse(server.link).replace(host: name)}');
}

/// Silent for every other name, so that the VPN's own DNS answers Windows for
/// those.
Future<void> _answerFor(
  String name,
  String address, {
  required InternetAddress at,
}) async {
  final socket = await RawDatagramSocket.bind(at, 53);
  socket.listen(
    (event) {
      if (event != RawSocketEvent.read) return;
      final question = socket.receive();
      if (question == null) return;
      final answer = _answer(question.data, name, InternetAddress(address));
      if (answer == null) return;
      stdout.writeln('${DateTime.now()} ${at.address} was asked for $name');
      socket.send(answer, question.address, question.port);
    },
    // Windows reports here that an earlier asker is gone.
    onError: (Object _) {},
  );
}

/// The answer to [query] when it asks for [name]: its only record is [address].
Uint8List? _answer(Uint8List query, String name, InternetAddress address) {
  final asked = [
    for (final label in name.split('.')) ...[
      label.length,
      ...ascii.encode(label),
    ],
    0,
  ];
  const header = 12;
  final typeAt = header + asked.length;
  if (query.length < typeAt + 4) return null;
  final question = ascii.decode(
    query.sublist(header, typeAt),
    allowInvalid: true,
  );
  if (question.toLowerCase() != ascii.decode(asked)) return null;
  final isForIPv4 = query[typeAt] == 0 && query[typeAt + 1] == 1;
  return Uint8List.fromList([
    ...query.take(2),
    ...[0x81, 0x80, 0, 1, 0, if (isForIPv4) 1 else 0, 0, 0, 0, 0],
    ...query.sublist(header, typeAt + 4),
    // The name of the question, type A, class IN, 10 minutes, 4 bytes.
    if (isForIPv4) ...[0xc0, header, 0, 1, 0, 1, 0, 0, 2, 88, 0, 4],
    if (isForIPv4) ...address.rawAddress,
  ]);
}
