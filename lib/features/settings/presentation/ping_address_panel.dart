// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../data/data_providers.dart';
import '../../../data/net/check_addresses.dart';
import '../../../i18n/translations.g.dart';
import 'standard_routing_rows.dart';

/// K15's «Ping address»: a sheet on the phone (NM37–NM39) and a drawer on the
/// desktop (NP27–NP29). A pick applies only on Save, and closing without it
/// keeps the stored address. [stored] is the user's own address, null for the
/// default.
Future<void> showPingAddressPanel(
  BuildContext context,
  WidgetRef ref, {
  required String? stored,
}) {
  final draft = _PingAddressDraft(stored);

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    builder: (panel) {
      final labels = panel.t.settings.pingAddress;

      return GlitchPanelContent(
        title: labels.title,
        icon: panel.tokens.icons.measurePing,
        body: _PingAddressChoices(draft: draft),
        footer: _DisposesWith(
          draft: draft,
          child: ListenableBuilder(
            listenable: draft,
            builder:
                (_, _) => GlitchButton.secondary(
                  label: panel.t.common.save,
                  block: true,
                  onPressed:
                      draft.canSave
                          ? () async {
                            final report = repositoryFailureReporter(context);
                            final repository = ref.read(
                              settingsRepositoryProvider,
                            );
                            closeGlitchPanel(panel);
                            report(
                              await repository.setProbeAddress(draft.address),
                            );
                          }
                          : null,
                ),
          ),
        ),
      );
    },
  );
}

/// What the panel holds before Save: which choice is picked and the text of
/// Custom, which is kept while Default is picked.
class _PingAddressDraft extends ChangeNotifier {
  _PingAddressDraft(String? stored)
    : _custom = stored != null,
      controller = TextEditingController(text: stored) {
    controller.addListener(notifyListeners);
  }

  final TextEditingController controller;
  bool _custom;

  bool get custom => _custom;

  set custom(bool value) {
    if (value == _custom) return;
    _custom = value;
    notifyListeners();
  }

  bool get reads => isValidCheckAddress(controller.text);

  bool get canSave => !_custom || reads;

  /// What Save writes: null for Default.
  String? get address => _custom ? controller.text.trim() : null;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

/// Disposes the draft with the footer, which leaves the tree after the
/// container has finished closing: the body still reads the draft while it
/// fades out.
class _DisposesWith extends StatefulWidget {
  const _DisposesWith({required this.draft, required this.child});

  final _PingAddressDraft draft;
  final Widget child;

  @override
  State<_DisposesWith> createState() => _DisposesWithState();
}

class _DisposesWithState extends State<_DisposesWith> {
  @override
  void dispose() {
    widget.draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Default, which carries the default address at its end, and Custom, which
/// carries the address field under it once picked.
class _PingAddressChoices extends StatefulWidget {
  const _PingAddressChoices({required this.draft});

  final _PingAddressDraft draft;

  @override
  State<_PingAddressChoices> createState() => _PingAddressChoicesState();
}

class _PingAddressChoicesState extends State<_PingAddressChoices> {
  late final FocusNode _focus = FocusNode()..addListener(_onFocusChange);

  bool _judged = false;

  void _onFocusChange() {
    if (!_focus.hasFocus) _judge();
  }

  void _judge() {
    final text = widget.draft.controller.text.trim();
    final judged = text.isNotEmpty && !widget.draft.reads;
    if (judged != _judged) setState(() => _judged = judged);
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final labels = context.t.settings.pingAddress;
    final draft = widget.draft;

    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final invalid = _judged && !draft.reads;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: metrics.listGap,
          children: [
            StandardChoiceRow(
              label: labels.kDefault,
              hint: defaultProbeAddress,
              selected: !draft.custom,
              onTap: () => draft.custom = false,
            ),
            StandardChoiceRow(
              label: labels.custom,
              selected: draft.custom,
              onTap: () => draft.custom = true,
            ),
            if (draft.custom)
              Padding(
                // Indented to the label: the row's padding, the radio and the gap.
                padding: EdgeInsets.only(
                  left:
                      metrics.spacingSm +
                      16 * metrics.scale +
                      metrics.spacingSm,
                  right: metrics.spacingSm,
                ),
                child: GlitchField(
                  type: GlitchFieldType.config,
                  controller: draft.controller,
                  focusNode: _focus,
                  minLines: 1,
                  placeholder: 'https://',
                  tone: invalid ? GlitchFieldTone.error : GlitchFieldTone.none,
                  message: invalid ? context.t.url.schemeUnsupported : '',
                  onChanged: (_) {
                    if (_judged && draft.reads) setState(() => _judged = false);
                  },
                  onSubmitted: (_) => _judge(),
                ),
              ),
          ],
        );
      },
    );
  }
}
