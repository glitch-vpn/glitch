// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sources/deep_link_schemes.dart';
import '../features/home/presentation/add_config_panel.dart';
import 'os_link_source.dart';

/// Opens the add stepper with the field filled when the OS hands over a
/// `glitchvpn://` link, as if it had been pasted. A link arriving while that
/// stepper is open fills its field instead of opening a second one.
class OsLinkListener extends ConsumerStatefulWidget {
  const OsLinkListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<OsLinkListener> createState() => _OsLinkListenerState();
}

class _OsLinkListenerState extends ConsumerState<OsLinkListener> {
  StreamSubscription<String>? _subscription;

  @override
  void initState() {
    super.initState();
    final source = ref.read(osLinkSourceProvider);
    _subscription = source.links.listen(_deliver);
    unawaited(
      source.takeInitialLink().then((link) {
        if (mounted && link != null) _deliver(link);
      }),
    );
  }

  void _deliver(String raw) {
    final link = ownSchemeLinkFrom(raw);
    if (link == null) return;

    unawaited(showAddConfig(context, ref, initialText: link));
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
