// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/config_editor/budgeted_column.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_panel_body_budget.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/live_session.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import 'add_config_stepper.dart';

/// The editor open on one server the user added. The field starts as the
/// server's config, and Save stays off until the text differs from it: a save
/// of the same text would replace the row with itself. The name stays the
/// user's; Rename is its own action, and a name the text carries is not taken.
class EditConfigSession extends ChangeNotifier {
  EditConfigSession(this.server)
    : input = TextEditingController(text: server.rawLink) {
    input.addListener(_onInput);
  }

  final SavedServer server;
  final TextEditingController input;

  ReplaceServerConfigResult? _refusal;
  var _saving = false;
  var _disposed = false;

  ReplaceServerConfigResult? get refusal => _refusal;

  bool get saving => _saving;

  bool get changed => input.text != server.rawLink;

  bool get canSave => changed && !_saving;

  /// ×, Esc, the scrim, a swipe and system back ask before dropping a text
  /// that is not the server's config.
  bool get asksBeforeClosing => changed && !_saving;

  /// Closing is refused while a save runs, so its outcome is still shown, and
  /// asked about while the text is not the server's config.
  bool get holdsClose => _saving || changed;

  void beginSave() {
    _saving = true;
    notifyListeners();
  }

  void endSave() {
    _saving = false;
    notifyListeners();
  }

  /// A refused save keeps the editor open with [result] under the field, and
  /// Save stays on: the next change is the person's.
  void refuse(ReplaceServerConfigResult result) {
    _saving = false;
    _refusal = result;
    notifyListeners();
  }

  Future<void> paste() async {
    if (_saving) return;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (_disposed || text == null || text.trim().isEmpty) return;
    input.text = text;
  }

  void _onInput() {
    if (_disposed) return;
    if (_refusal != null) _refusal = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    input.dispose();
    super.dispose();
  }
}

/// The edit the picker's container is showing in place of its list. A session
/// that was left stays alive until the picker is gone: the sheet crossfades,
/// and the field it is leaving still reads the controller.
class OpenEditConfig extends ChangeNotifier {
  EditConfigSession? _session;
  final List<EditConfigSession> _retired = [];

  EditConfigSession? get session => _session;

  void open(SavedServer server) {
    final current = _session;
    if (current != null) {
      current.removeListener(notifyListeners);
      _retired.add(current);
    }
    _session = EditConfigSession(server)..addListener(notifyListeners);
    notifyListeners();
  }

  void leave() {
    final session = _session;
    if (session == null) return;
    session.removeListener(notifyListeners);
    _session = null;
    _retired.add(session);
    notifyListeners();
  }

  @override
  void dispose() {
    _session?.dispose();
    for (final retired in _retired) {
      retired.dispose();
    }
    super.dispose();
  }
}

/// Opens the editor in a container of its own, without ←: a drawer on the
/// desktop and the tablet, a sheet on the phone. The picker shows the same
/// body in its own container, with ← back to the list.
Future<void> showEditConfig(BuildContext context, SavedServer server) {
  final session = EditConfigSession(server);
  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: session,
    builder: (panelContext) => editConfigPanelContent(panelContext, session),
    onGone: session.dispose,
  );
}

/// K7's editor filled with [session], Save where Add stands. [onBack] is ← to
/// the list the options were opened from; null leaves the container's own
/// close, which a drawer draws as ×.
GlitchPanelContent editConfigPanelContent(
  BuildContext context,
  EditConfigSession session, {
  VoidCallback? onBack,
}) {
  return GlitchPanelContent(
    title: context.t.editConfig.title,
    bodyKey: 'edit-config',
    onBack:
        onBack == null
            ? null
            : () => unawaited(_leave(context, session, onBack)),
    body: _EditConfigBody(session: session),
    footer: _ExitGuard(session: session, child: _SaveButton(session: session)),
  );
}

Future<void> _leave(
  BuildContext context,
  EditConfigSession session,
  VoidCallback onBack,
) async {
  if (session.saving) return;
  if (session.asksBeforeClosing) {
    final discard = await _confirmDiscard(context);
    if (!discard || !context.mounted) return;
  }
  onBack();
}

/// F13 when the editor closes on a text that is not the server's config. The
/// dialog is the add flow's, with this case's words and icon (SM53).
Future<bool> _confirmDiscard(BuildContext context) {
  final translations = context.t;
  return showGlitchDialog(
    context,
    title: translations.editConfig.discard.title,
    body: translations.editConfig.discard.body,
    cancel: translations.common.cancel,
    verb: translations.editConfig.discard.verb,
    icon: context.tokens.icons.editConfig,
    mode: context.shellMode,
  );
}

/// The line an edit shows when [result] cannot replace the server, or null
/// when the text replaced it or nothing has been saved.
String? editConfigRefusalText(
  Translations translations,
  ReplaceServerConfigResult? result,
) => switch (result) {
  null || ServerConfigReplaced() => null,
  ServerConfigUnreadable() => translations.addConfig.unsupportedFormat,
  ServerConfigSeveral(:final count) => translations.editConfig.severalServers(
    n: count,
  ),
  ServerConfigDuplicate() => translations.editConfig.duplicate,
};

/// The tunnel is carrying [serverId], so a saved edit of it applies on the
/// next connection.
bool tunnelCarriesServer(LiveConnection? live, int serverId) => switch (live) {
  LiveSavedServer(:final server) => server.id == serverId,
  LiveUnsavedServer() ||
  LiveBalancedPool() ||
  LiveUnreported() ||
  null => false,
};

/// The stored ping is the previous endpoint's. A new host or port is measured
/// again; the write has cleared the old one. A run that does not answer leaves
/// the row unmeasured.
void measureServerWhenAddressMoved(
  HomeController home,
  SavedServer previous,
  SavedServer current,
) {
  if (previous.host == current.host && previous.port == current.port) return;
  unawaited(home.measureServerPing(current));
}

class _EditConfigBody extends StatelessWidget {
  const _EditConfigBody({required this.session});

  final EditConfigSession session;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final message = editConfigRefusalText(context.t, session.refusal);
    final wide = context.shellMode.isWide;
    final saveHeight = GlitchMetrics(density: metrics.density).control;
    final minHeight =
        wide ? 0.0 : AddConfigStepperBody.minimumSheetBodyHeight(saveHeight);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight * metrics.scale),
      child: BudgetedColumn(
        budget: GlitchPanelBodyBudget.maybeOf(context),
        minimumHeight: GlitchField.minimumCodeFieldHeight * metrics.scale,
        stretching: GlitchField.configEditor(
          controller: session.input,
          tone: message == null ? GlitchFieldTone.none : GlitchFieldTone.error,
          message: message,
          messageLine: message != null,
          enabled: !session.saving,
        ),
        fixed: Padding(
          padding: EdgeInsets.only(top: metrics.spacingMd),
          child: Align(
            alignment: Alignment.centerLeft,
            child: GlitchButton.secondary(
              label: context.t.accessibility.paste,
              icon: tokens.icons.paste,
              onPressed:
                  session.saving ? null : () => unawaited(session.paste()),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExitGuard extends StatelessWidget {
  const _ExitGuard({required this.session, required this.child});

  final EditConfigSession session;
  final Widget child;

  Future<void> _ask(BuildContext context, bool didPop) async {
    if (didPop || session.saving) return;
    if (await _confirmDiscard(context) && context.mounted) {
      closeGlitchPanel(context);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !session.holdsClose,
    onPopInvokedWithResult: (didPop, _) => unawaited(_ask(context, didPop)),
    child: child,
  );
}

class _SaveButton extends ConsumerWidget {
  const _SaveButton({required this.session});

  final EditConfigSession session;

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final report = repositoryFailureReporter(context);
    final connectReport = connectFailureReporter(context);
    final messenger = GlitchToastMessenger.maybeOf(context);
    final translations = context.t;
    final home = ref.read(homeControllerProvider.notifier);
    final reconnect = home.reconnect;
    final live = ref.read(liveConnectionProvider);
    final tunnelRunsHere = tunnelCarriesServer(live, session.server.id);
    final repository = ref.read(configRepositoryProvider);

    session.beginSave();
    final result = await repository.replaceServerConfig(
      session.server.id,
      session.input.text,
    );
    if (!context.mounted) return;

    switch (result) {
      case Err():
        session.endSave();
        report(result);
      case Ok(value: ServerConfigReplaced(:final server)):
        closeGlitchPanel(context);
        measureServerWhenAddressMoved(home, session.server, server);
        if (!tunnelRunsHere) return;
        messenger?.show(
          type: GlitchToastType.warning,
          message: translations.settings.routing.appliesOnNextConnection,
          actionLabel: translations.settings.routing.reconnect,
          onAction: () async => connectReport(await reconnect()),
        );
      case Ok(:final value):
        session.refuse(value);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    return GlitchButton.secondary(
      label: context.t.common.save,
      icon: tokens.icons.check,
      block: true,
      loading: session.saving,
      onPressed: session.canSave ? () => unawaited(_save(context, ref)) : null,
    );
  }
}
