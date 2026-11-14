// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../data/db/tables.dart';
import '../../../data/vpn/installed_apps_source.dart';
import '../../../i18n/translations.g.dart';
import '../application/app_picker_controller.dart';
import 'app_choice_row.dart';

/// Opens the routing app/process picker and calls [onSelected] with the chosen
/// entry: a sheet on the phone, a drawer on the desktop. Single-select: a tap
/// picks and closes.
Future<void> showAppPickerBody(
  BuildContext context, {
  required RuleKind kind,
  required ValueChanged<PickableApp> onSelected,
}) {
  final labels = context.t.settings.routing;

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    builder:
        (panelContext) => GlitchPanelContent(
          title:
              kind == RuleKind.app ? labels.chooseApps : labels.chooseProcesses,
          icon: panelContext.tokens.icons.selectApp,
          body: AppPickerBody(
            onSelected: (app) {
              onSelected(app);
              closeGlitchPanel(panelContext);
            },
          ),
        ),
  );
}

/// The routing app/process picker's body: a search field over the list.
class AppPickerBody extends ConsumerWidget {
  const AppPickerBody({required this.onSelected, super.key});

  static const visibleRows = 5.5;

  final ValueChanged<PickableApp> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final labels = context.t.settings.routing;
    final state = ref.watch(appPickerControllerProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlitchSearchField(
          placeholder: labels.appPicker.search,
          onChanged:
              (query) =>
                  ref.read(appPickerControllerProvider.notifier).search(query),
        ),
        SizedBox(height: metrics.spacingSm),
        // A fixed list area — not one that grows with the result count — so
        // narrowing the search does not resize the container.
        SizedBox(
          height: metrics.listRowTall * visibleRows,
          child: _Body(state: state, onSelected: onSelected),
        ),
      ],
    );
  }
}

/// The picker's body per state: a spinner while loading, the failure worded when
/// unavailable, an empty note when the listing has no rows, and otherwise the
/// scrollable rows under the design's left rail.
class _Body extends StatelessWidget {
  const _Body({required this.state, required this.onSelected});

  final AppPickerState state;
  final ValueChanged<PickableApp> onSelected;

  @override
  Widget build(BuildContext context) {
    final labels = context.t.settings.routing;

    return switch (state) {
      AppPickerLoading() => const _Centered(child: GlitchLoader()),
      AppPickerUnavailable(:final failure) => _Note(
        failure.localized(context.t),
      ),
      AppPickerReady(:final apps) when apps.isEmpty => _Note(
        labels.appPicker.empty,
      ),
      AppPickerReady(:final apps, :final icons) => _AppList(
        apps: apps,
        icons: icons,
        onSelected: onSelected,
      ),
    };
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: context.tokens.metrics.spacingLg),
    child: Center(child: child),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.metrics.spacingSm,
        vertical: tokens.metrics.spacingLg,
      ),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
        ),
      ),
    );
  }
}

class _AppList extends StatelessWidget {
  const _AppList({
    required this.apps,
    required this.icons,
    required this.onSelected,
  });

  final List<PickableApp> apps;
  final Map<String, Uint8List> icons;
  final ValueChanged<PickableApp> onSelected;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: metrics.listGap,
        children: [
          for (final app in apps)
            AppChoiceRow(
              app: app,
              checked: null,
              icon: icons[app.iconKey],
              onTap: () => onSelected(app),
            ),
        ],
      ),
    );
  }
}
