// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/layout/shell_mode.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch_loader.dart';
import '../../data/data_providers.dart';
import '../desktop_window.dart';
import '../shell/glitch_top_bar.dart';
import 'first_run_stepper.dart';

/// How long a start keeps its window back for the stored settings, whose key can
/// take up to `databaseKeyReadTimeout` to unseal.
const firstPagePatience = Duration(seconds: 3);

/// Completes once [FirstRunGate] knows its page, or after [firstPagePatience],
/// when it draws that it is loading. Not the provider's `future`: that waits on
/// through the retries of a store that does not answer.
Future<void> firstPageKnown(ProviderContainer container) async {
  final known = Completer<void>();
  final settings = container.listen(preferencesProvider, (_, next) {
    if ((next.hasValue || next.hasError) && !known.isCompleted) {
      known.complete();
    }
  }, fireImmediately: true);
  await known.future.timeout(firstPagePatience, onTimeout: () {});
  settings.close();
}

/// Shows the first run in place of [child] until it is done or skipped, once
/// per install. While the stored fact loads nothing but the page's `bg` shows,
/// so a person who has finished it never sees the steps flash; a desktop window
/// is shown that early only where the store is slow, and has the loader. A store
/// that does not answer shows [child], which says so and offers the retry.
class FirstRunGate extends ConsumerWidget {
  const FirstRunGate({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(
    firstRunDoneProvider,
  )) {
    true => child,
    false => const FirstRunStepper(),
    null when ref.watch(preferencesProvider).hasError => child,
    null
        when context.shellMode.isDesktopScope &&
            !context.shellMode.isTelevision =>
      const _LoadingWindow(),
    null => ColoredBox(color: context.tokens.colors.bg),
  };
}

/// The window's header with its controls, over the loader.
class _LoadingWindow extends StatelessWidget {
  const _LoadingWindow();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.tokens.colors.bg,
    child: Column(
      children: [
        GlitchTopBar(
          mode: context.shellMode,
          hasRail: false,
          onDragWindow: startWindowDrag,
          onMinimize: minimizeWindow,
          onClose: closeWindow,
        ),
        const Expanded(child: Center(child: GlitchLoader())),
      ],
    ),
  );
}
