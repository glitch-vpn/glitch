// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/net/device_link/link_client.dart';
import '../../data/net/device_link/link_name.dart';

part 'tv_payload_opener.g.dart';

/// Opens the link to a TV that sends, naming this device to it. It is the seam
/// a test overrides, since opening a link connects a socket.
typedef TvPayloadOpener = ReceivingLinkOpener;

@Riverpod(keepAlive: true)
TvPayloadOpener tvPayloadOpener(Ref ref) =>
    ({required address, required port, required code}) async =>
        openLinkToReceive(
          address: address,
          port: port,
          code: code,
          ownName: await platformDeviceName(),
        );
