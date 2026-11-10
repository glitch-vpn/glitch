// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/provider_name.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/selection_server_button.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/net/update_route.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/server_choice.dart';
import '../../../i18n/translations.g.dart';
import 'server_pick_body.dart';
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
    UpdateRouteChoice.server => labels.server,
  };
}

/// K15's «Download updates»: a sheet on the phone (NM17–NM19) and a drawer on
/// the desktop (NP15, NP16). A choice applies at once; there is no footer. The
/// server button replaces the content with the home's choice of provider and
/// server under ← (NM20, NP17), and a pick returns to the choices.
Future<void> showUpdatesPanel(BuildContext context) {
  final step = ValueNotifier<_Step>(const _Choices());
  final picked = ValueNotifier<UpdateRouteChoice?>(null);
  final describes = context.shellMode == ShellMode.mobile;
  var panelOpen = true;

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: Listenable.merge([step, picked]),
    builder: (panel) {
      final labels = panel.t.settings.updates;

      Future<void> select(WidgetRef ref, ServerSelection selection) async {
        final report = repositoryFailureReporter(panel);
        final repository = ref.read(settingsRepositoryProvider);
        step.value = const _Choices();
        report(await repository.setUpdateServer(selection));
        // The stored choice carries the row from here on.
        if (panelOpen) picked.value = null;
      }

      switch (step.value) {
        case _Choices():
          return GlitchPanelContent(
            title: labels.title,
            icon: panel.tokens.icons.download,
            bodyKey: 'choices',
            body: UpdatesChoices(
              // The description is the desktop row's own, so its drawer has none.
              describes: describes,
              picked: picked.value,
              onPicked: (choice) => picked.value = choice,
              onChooseServer: () => step.value = const _Providers(),
            ),
          );
        case _Providers():
          return GlitchPanelContent(
            title: panel.t.serverSelection.chooseProvider,
            bodyKey: 'providers',
            focusesField: false,
            onBack: () => step.value = const _Choices(),
            body: _Pick(
              builder:
                  (ref, current) => ProviderPickBody(
                    current: current,
                    onPicked: (selection) => select(ref, selection),
                    onOpen:
                        (provider) =>
                            step.value = _Servers(
                              provider.id,
                              providerDisplayName(panel.t, provider),
                            ),
                  ),
            ),
          );
        case _Servers(:final providerId, :final providerName):
          return GlitchPanelContent(
            title: providerName,
            bodyKey: 'servers:$providerId',
            focusesField: false,
            onBack: () => step.value = const _Providers(),
            body: _Pick(
              builder:
                  (ref, current) => ServerPickBody(
                    providerId: providerId,
                    current: current,
                    onPicked: (selection) => select(ref, selection),
                  ),
            ),
          );
      }
    },
  ).whenComplete(() {
    panelOpen = false;
    step.dispose();
    picked.dispose();
  });
}

sealed class _Step {
  const _Step();
}

final class _Choices extends _Step {
  const _Choices();
}

final class _Providers extends _Step {
  const _Providers();
}

final class _Servers extends _Step {
  const _Servers(this.providerId, this.providerName);

  final int providerId;
  final String providerName;
}

/// A picker body handed the selection the stored choice holds, which its rows
/// mark as the current one.
class _Pick extends ConsumerWidget {
  const _Pick({required this.builder});

  final Widget Function(WidgetRef ref, ServerSelection? current) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => builder(
    ref,
    ref.watch(preferencesProvider.select((value) => value.value?.updateServer)),
  );
}

/// The choices: Directly, Through my proxy and Through a server, the proxy's
/// field or the server's button under the row once it is picked.
class UpdatesChoices extends ConsumerStatefulWidget {
  const UpdatesChoices({
    required this.describes,
    required this.picked,
    required this.onPicked,
    required this.onChooseServer,
    super.key,
  });

  final bool describes;

  /// The row picked in this panel, whether or not it is stored yet: a proxy
  /// needs an address and a server needs a pick before the engine can use
  /// either, so the choice is written only with one. Null follows the stored
  /// route.
  final UpdateRouteChoice? picked;
  final ValueChanged<UpdateRouteChoice?> onPicked;

  /// Opens the choice of server in this panel's place.
  final VoidCallback onChooseServer;

  @override
  ConsumerState<UpdatesChoices> createState() => _UpdatesChoicesState();
}

class _UpdatesChoicesState extends ConsumerState<UpdatesChoices> {
  final TextEditingController _controller = TextEditingController();
  late final FocusNode _focus = FocusNode()..addListener(_onFocusChange);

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
    setState(() => _invalid = false);
    widget.onPicked(null);
    final report = repositoryFailureReporter(context);
    report(
      await ref
          .read(settingsRepositoryProvider)
          .setUpdateRoute(UpdateRouteChoice.directly),
    );
  }

  void _chooseProxy() {
    widget.onPicked(UpdateRouteChoice.proxy);
    if (_controller.text.trim().isNotEmpty) _store(_controller.text);
  }

  void _chooseServer() => widget.onPicked(UpdateRouteChoice.server);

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
    }

    final route = widget.picked ?? stored;
    final readsPlainHttp = ref.watch(
      subscriptionsProvider.select(
        (subscriptions) =>
            subscriptions.value?.values.any(
              (subscription) => subscription.insecure,
            ) ??
            false,
      ),
    );

    // Indented to the label: the row's padding, the radio and the gap.
    Widget under(Widget child) => Padding(
      padding: EdgeInsets.only(
        left: metrics.spacingSm + 16 * metrics.scale + metrics.spacingSm,
        right: metrics.spacingSm,
      ),
      child: child,
    );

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
              selected: route == UpdateRouteChoice.directly,
              onTap: _chooseDirectly,
            ),
            StandardChoiceRow(
              label: t.updates.proxy,
              selected: route == UpdateRouteChoice.proxy,
              onTap: _chooseProxy,
            ),
            if (route == UpdateRouteChoice.proxy)
              under(
                GlitchField(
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
            StandardChoiceRow(
              label: t.updates.server,
              selected: route == UpdateRouteChoice.server,
              onTap: _chooseServer,
            ),
            if (route == UpdateRouteChoice.server)
              under(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: metrics.spacingSm,
                  children: [
                    _UpdatesServerButton(
                      selection: preferences?.updateServer,
                      onPressed: widget.onChooseServer,
                    ),
                    if (readsPlainHttp)
                      Text(
                        t.updates.serverInsecure,
                        style: tokens.typography.bodyS.copyWith(
                          color: tokens.colors.accentYellow,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The server the choice goes through, as the home's button on a `surface2`
/// plate. A selection the store no longer holds reads as none chosen.
class _UpdatesServerButton extends ConsumerWidget {
  const _UpdatesServerButton({
    required this.selection,
    required this.onPressed,
  });

  final ServerSelection? selection;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final shown = _describe(
      selection,
      ref.watch(configGroupsProvider).value ?? const <ProviderWithServers>[],
    );

    return SelectionServerButton(
      mode: context.shellMode,
      server: shown.server,
      balancer: shown.balancer,
      providerName:
          shown.group == null
              ? null
              : providerDisplayName(t, shown.group!.provider),
      autoPingMilliseconds: shown.autoPing,
      emptyTitle: t.settings.routing.route.chooseServer,
      plate: true,
      onPressed: onPressed,
    );
  }
}

typedef _Shown =
    ({
      SavedServer? server,
      ProviderWithServers? group,
      bool balancer,
      int? autoPing,
    });

const _Shown _nothingChosen = (
  server: null,
  group: null,
  balancer: false,
  autoPing: null,
);

/// What the button names for [selection]: the server and its provider, a
/// provider's Auto, Auto across every provider, or nothing where the store no
/// longer holds what the selection names.
_Shown _describe(
  ServerSelection? selection,
  List<ProviderWithServers> groups,
) => switch (selection) {
  SelectedServer(:final serverId) =>
    [
          for (final group in groups)
            for (final server in group.servers)
              if (server.id == serverId)
                (server: server, group: group, balancer: false, autoPing: null),
        ].firstOrNull ??
        _nothingChosen,
  SelectedBalancer(:final providerId) =>
    [
          for (final group in groups)
            if (group.provider.id == providerId)
              (
                server: null,
                group: group,
                balancer: true,
                autoPing: bestPingOf(group.servers),
              ),
        ].firstOrNull ??
        _nothingChosen,
  SelectedAllProviders() => (
    server: null,
    group: null,
    balancer: true,
    autoPing: bestPingOf([for (final group in groups) ...group.servers]),
  ),
  null => _nothingChosen,
};
