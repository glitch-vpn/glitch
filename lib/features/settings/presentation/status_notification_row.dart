// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';

/// OM13: the status notification as Android holds it, On or Off, and a tap opens
/// the app's notification settings there: the permission is the system's, and
/// after a second refusal that page is the only way to change it. The value is
/// read again whenever the app returns from there.
class StatusNotificationRow extends ConsumerStatefulWidget {
  const StatusNotificationRow({super.key});

  @override
  ConsumerState<StatusNotificationRow> createState() =>
      _StatusNotificationRowState();
}

class _StatusNotificationRowState extends ConsumerState<StatusNotificationRow>
    with WidgetsBindingObserver {
  bool? _allowed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_read());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_read());
  }

  Future<void> _read() async {
    final allowed =
        await ref.read(systemConsentsProvider).notificationsAllowed();
    if (mounted) setState(() => _allowed = allowed);
  }

  @override
  Widget build(BuildContext context) {
    final labels = context.t.settings.statusNotification;
    final allowed = _allowed;
    return GlitchSettingsRow(
      icon: context.tokens.icons.notifications,
      label: labels.title,
      value:
          allowed == null
              ? null
              : allowed
              ? labels.on
              : labels.off,
      trail: GlitchRowTrail.external,
      onTap: ref.read(systemConsentsProvider).openNotificationSettings,
    );
  }
}
