// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/net/update_route.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../i18n/translations.g.dart';
import 'standard_routing_rows.dart';

/// The schemes a proxy address may carry, shown as the field's message line.
/// They are protocol names, not words, so they have no translation.
const _proxySchemes = 'http://, https://, socks5://';

/// The address's own shape as the placeholder, for the same reason.
const _proxyPlaceholder = 'socks5://host:port';

/// The row's value: the route in force.
String updateRouteLabel(Translations translations, AppPreferences preferences) {
  final labels = translations.settings.updates;
  return switch (preferences.updateRoute) {
    UpdateRouteChoice.directly => labels.direct,
    UpdateRouteChoice.proxy => labels.proxy,
  };
}

/// K15's «Download updates»: a sheet on the phone (NM17, NM18) and a drawer on
/// the desktop (NP15). A choice applies at once; there is no footer.
Future<void> showUpdatesPanel(BuildContext context) => showGlitchPanel<void>(
  context,
  mode: context.shellMode,
  builder:
      (panel) => GlitchPanelContent(
        title: panel.t.settings.updates.title,
        icon: panel.tokens.icons.download,
        body: UpdatesChoices(
          // The description is the desktop row's own, so its drawer has none.
          describes: context.shellMode == ShellMode.mobile,
        ),
      ),
);

/// The choices: Directly and Through my proxy, the proxy's field under its row
/// once it is picked.
class UpdatesChoices extends ConsumerStatefulWidget {
  const UpdatesChoices({required this.describes, super.key});

  final bool describes;

  @override
  ConsumerState<UpdatesChoices> createState() => _UpdatesChoicesState();
}

class _UpdatesChoicesState extends ConsumerState<UpdatesChoices> {
  final TextEditingController _controller = TextEditingController();
  late final FocusNode _focus = FocusNode()..addListener(_onFocusChange);

  /// The proxy row is picked in this panel, whether or not an address that
  /// reads is stored yet: a choice the engine can dial is written only with one.
  bool _proxyPicked = false;
  bool _invalid = false;
  bool _seeded = false;

  void _onFocusChange() {
    if (!_focus.hasFocus) _judge();
  }

  bool get _reads =>
      _controller.text.trim().isEmpty ||
      ProxyAddress.parse(_controller.text) is Ok;

  void _judge() {
    final invalid = !_reads;
    if (invalid != _invalid) setState(() => _invalid = invalid);
  }

  Future<void> _store(String text) async {
    final cleared = text.trim().isEmpty;
    if (!cleared && ProxyAddress.parse(text) is! Ok) return;
    final report = repositoryFailureReporter(context);
    report(
      await ref
          .read(settingsRepositoryProvider)
          .setUpdateRoute(UpdateRouteChoice.proxy, proxy: text.trim()),
    );
  }

  Future<void> _chooseDirectly() async {
    setState(() {
      _proxyPicked = false;
      _invalid = false;
    });
    final report = repositoryFailureReporter(context);
    report(
      await ref
          .read(settingsRepositoryProvider)
          .setUpdateRoute(UpdateRouteChoice.directly),
    );
  }

  void _chooseProxy() {
    setState(() => _proxyPicked = true);
    if (_controller.text.trim().isNotEmpty) _store(_controller.text);
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final t = context.t.settings;
    final preferences = ref.watch(preferencesProvider).value;
    final stored = preferences?.updateRoute ?? UpdateRouteChoice.directly;

    if (!_seeded && preferences != null) {
      _seeded = true;
      _controller.text = preferences.updateProxy ?? '';
      _proxyPicked = stored == UpdateRouteChoice.proxy;
    }

    final proxy = _proxyPicked || stored == UpdateRouteChoice.proxy;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingSm,
      children: [
        if (widget.describes)
          Text(
            t.updates.description,
            style: tokens.typography.bodyS.copyWith(
              color: tokens.colors.mutedFg,
            ),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: metrics.listGap,
          children: [
            StandardChoiceRow(
              label: t.updates.direct,
              selected: !proxy,
              onTap: _chooseDirectly,
            ),
            StandardChoiceRow(
              label: t.updates.proxy,
              selected: proxy,
              onTap: _chooseProxy,
            ),
            if (proxy)
              // Indented to the label: the row's padding, the radio and the gap.
              Padding(
                padding: EdgeInsets.only(
                  left:
                      metrics.spacingSm +
                      16 * metrics.scale +
                      metrics.spacingSm,
                ),
                child: GlitchField(
                  type: GlitchFieldType.config,
                  controller: _controller,
                  focusNode: _focus,
                  minLines: 1,
                  placeholder: _proxyPlaceholder,
                  tone: _invalid ? GlitchFieldTone.error : GlitchFieldTone.none,
                  message: _invalid ? t.updates.proxyInvalid : _proxySchemes,
                  onChanged: (text) {
                    if (_invalid && _reads) setState(() => _invalid = false);
                    _store(text);
                  },
                  onSubmitted: (_) => _judge(),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
