// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';

Future<void> readShownNotices(
  BuildContext context,
  WidgetRef ref,
  Iterable<int> unread,
) async {
  final report = repositoryFailureReporter(context);
  final repository = ref.read(noticeRepositoryProvider);
  report(await repository.readMany(unread));
}

Future<void> clearNotices(
  BuildContext context,
  WidgetRef ref,
  Set<int> ids, {
  VoidCallback? onCleared,
}) async {
  final report = repositoryFailureReporter(context);
  final toasts = GlitchToastMessenger.maybeOf(context);
  final translations = context.t;
  final repository = ref.read(noticeRepositoryProvider);
  final result = await repository.dismiss(ids);
  report(result);
  switch (result) {
    case Err():
      return;
    case Ok():
      onCleared?.call();
      toasts?.show(
        type: GlitchToastType.success,
        message: translations.notificationCentre.cleared,
        actionLabel: translations.common.undo,
        onAction: () async => report(await repository.restore(ids)),
      );
  }
}
