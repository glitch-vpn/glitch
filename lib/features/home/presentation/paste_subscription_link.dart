// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../data/sources/import_link.dart';
import '../../../data/sources/incoming_link.dart';
import '../application/home_notifier.dart';
import '../application/pasted_link_reader.dart';
import 'add_config_panel.dart';

/// Puts the subscription link on the clipboard in place of the one the provider
/// of [providerId] refused, and fetches it. An address the add steps warn of,
/// or any while the kill switch holds, opens them on it, and Add puts it in the
/// same place. Anything else
/// opens the add stepper with the text in its field, which says what it is; so
/// does the link of another saved subscription, which is never written over.
Future<void> pasteSubscriptionLink(
  BuildContext context,
  WidgetRef ref,
  int providerId,
) async {
  final report = repositoryFailureReporter(context);
  final controller = ref.read(homeControllerProvider.notifier);
  final subscriptions = ref.read(subscriptionRepositoryProvider);
  final readLink = ref.read(pastedLinkReaderProvider);

  final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
  final text = clipboard?.text?.trim() ?? '';
  String? questioned;
  if (text.isNotEmpty) {
    if (await readLink(text) case ImportedSubscription(:final url)) {
      try {
        final stored = await subscriptions.storedAt(url);
        final address = Uri.tryParse(url);
        if (stored == null &&
            address != null &&
            SubscriptionAddressWarning.of(address) != null) {
          questioned = url;
        } else if (stored == null || stored.providerId == providerId) {
          final replaced = await controller.replaceSubscriptionLink(
            providerId,
            url,
          );
          if (replaced case Err(failure: KillSwitchHolding())) {
            questioned = url;
          } else {
            report(replaced);
            return;
          }
        }
      } on StoreFailure catch (failure) {
        report(Err(StoreUnavailable(failure)));
        return;
      }
    }
  }
  if (!context.mounted) return;
  unawaited(
    showAddConfig(
      context,
      ref,
      incomingServers:
          text.isEmpty
              ? null
              : IncomingConfigs(questioned ?? text, servers: const []),
      replacedProviderId: questioned == null ? null : providerId,
    ),
  );
}
