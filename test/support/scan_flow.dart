// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/sources/import_link.dart';
import 'package:glitch_vpn/features/home/application/add_config_flow.dart';
import 'package:glitch_vpn/features/home/application/config_sender.dart';
import 'package:glitch_vpn/features/home/application/qr_scanner.dart';

/// Reads the text the way the stepper's own reader does for these inputs,
/// without the worker isolate, which the test clock never completes.
Future<ImportedLink> stubLinkReader(String text) async {
  final trimmed = text.trim();
  if (trimmed.startsWith('http')) return ImportedSubscription(trimmed);
  if (trimmed.startsWith('vless://')) return ImportedConfigs(trimmed);
  return const ImportedUnreadable();
}

/// A flow that only scans: adding anything is a test's mistake.
AddConfigFlow scanOnlyFlow(QrScanner? scanner) => AddConfigFlow(
  addSubscription:
      (_, {onCreated, cancelled}) async =>
          throw StateError('a scan adds nothing'),
  deleteSubscription: (_) async => const Ok(null),
  addConfigs: (_) async => throw StateError('a scan adds nothing'),
  readLink: stubLinkReader,
  scanner: scanner,
);

/// A flow that only opens a link to send over: storing anything is a test's
/// mistake.
AddConfigFlow sendOnlyFlow(ConfigSenderOpener openSender) => AddConfigFlow(
  addSubscription:
      (_, {onCreated, cancelled}) async =>
          throw StateError('sending adds nothing'),
  deleteSubscription: (_) async => const Ok(null),
  addConfigs: (_) async => throw StateError('sending adds nothing'),
  readLink: stubLinkReader,
  openSender: openSender,
);
