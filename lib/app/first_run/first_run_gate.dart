// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/glitch_tokens.dart';
import '../../data/data_providers.dart';
import 'first_run_stepper.dart';

/// Shows the first run in place of [child] until it is done or skipped, once
/// per install. While the stored fact loads nothing but the page's `bg` shows,
/// so a person who has finished it never sees the steps flash. A store that
/// does not answer shows [child], which says so and offers the retry.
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
    null => ColoredBox(color: context.tokens.colors.bg),
  };
}
