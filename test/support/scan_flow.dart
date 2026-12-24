// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart' show fail;
import 'package:glitch/core/result.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/config_sender.dart';
import 'package:glitch/features/home/application/qr_scan_flow.dart';
import 'package:glitch/features/home/application/qr_scanner.dart';

/// Reads the text the way the stepper's own reader does for these inputs,
/// without the worker isolate, which the test clock never completes.
Future<ImportedLink> stubLinkReader(String text) async {
  final trimmed = text.trim();
  if (trimmed.startsWith('http')) return ImportedSubscription(trimmed);
  if (trimmed.startsWith('vless://')) return ImportedConfigs(trimmed);
  return const ImportedUnreadable();
}

/// A flow that stores nothing: adding anything is a test's mistake. It scans
/// with [scanner], where there is one, and opens a link to send over with
/// [openSender], where there is one.
AddConfigFlow stubFlow({
  QrScanner? scanner,
  QrScanHost? scanHost,
  ConfigSenderOpener? openSender,
}) => AddConfigFlow(
  replaceSubscriptionLink:
      (_, _, {onCreated, cancelled, letThrough}) => fail('no link is replaced'),
  addSubscription:
      (_, {onCreated, cancelled, letThrough}) async =>
          throw StateError('a stub flow adds nothing'),
  deleteSubscription: (_) async => const Ok(null),
  addConfigs:
      (_, {wireguardConfigName}) async =>
          throw StateError('a stub flow adds nothing'),
  readLink: stubLinkReader,
  scanner: scanner,
  scanHost: scanHost,
  openSender: openSender,
);
