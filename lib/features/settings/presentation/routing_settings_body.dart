// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/data_providers.dart';
import 'advanced_routing.dart';
import 'standard_routing_body.dart';

/// What Routing holds: Standard's column, or in Advanced the ordered groups and
/// the selected group's content. The desktop's Routing tab and the phone's
/// Routing screen draw the same body; this is the one place the depth is
/// chosen.
class RoutingSettingsBody extends ConsumerWidget {
  const RoutingSettingsBody({required this.onOpenMode, super.key});

  /// Shows the Mode setting, which Standard's «more rules» link points to.
  final VoidCallback onOpenMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final advanced = ref.watch(
      preferencesProvider.select((value) => value.value?.desktopAdvanced),
    );
    if (advanced != true) return StandardRoutingBody(onOpenMode: onOpenMode);

    return const AdvancedRouting();
  }
}
