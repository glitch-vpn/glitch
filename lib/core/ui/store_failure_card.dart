// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_providers.dart';
import '../../data/repositories/store_failure.dart';
import '../../i18n/translations.g.dart';
import '../l10n/failure_text.dart';
import 'retry_card.dart';

/// What a screen draws when the local store cannot be read: the failure
/// worded, and a retry that reopens the store.
class StoreFailureCard extends ConsumerWidget {
  const StoreFailureCard({
    required this.error,
    this.retryFocus,
    this.onRetryKeyEvent,
    super.key,
  });

  final Object error;

  /// A remote's D-pad, as [RetryCard] takes it.
  final FocusNode? retryFocus;
  final KeyEventResult Function(KeyEvent event)? onRetryKeyEvent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = context.t;

    return RetryCard(
      title: translations.storeFailure.title,
      message: storeFailureOf(error).localized(translations),
      actionLabel: translations.storeFailure.retry,
      retryFocus: retryFocus,
      onRetryKeyEvent: onRetryKeyEvent,
      onRetry: () => ref.invalidate(appDatabaseProvider),
    );
  }
}
