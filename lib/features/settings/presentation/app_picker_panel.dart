// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_checkbox.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../data/db/tables.dart';
import '../../../data/vpn/installed_apps_source.dart';
import '../../../i18n/translations.g.dart';
import '../application/app_picker_controller.dart';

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
  const AppPickerBody({required this.onSelected, this.checked, super.key});

  /// The height a picker row lays out to: `spacing-xs` of padding above and
  /// below a `label` line of 20, `spacing-2xs`, a `bodyS` line of 16, and the
  /// 1 bottom divider. The list area is pinned to [visibleRows] of these so a
  /// search that narrows the results never resizes the container.
  static const rowHeight = 57.0;
  static const visibleRows = 5.5;

  static const rowIconSize = 24.0;

  /// The design sets 10 between a row's icon and its text, between `spacing-xs`
  /// and `spacing-sm`, with no token.
  static const rowGap = 10.0;

  final ValueChanged<PickableApp> onSelected;

  /// The values already ticked, for a picker that holds a set (split tunneling);
  /// null for a single pick, which draws no checkboxes.
  final Set<String>? checked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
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
        SizedBox(height: tokens.metrics.spacingSm),
        // A fixed list area — not one that grows with the result count — so
        // narrowing the search does not resize the container.
        SizedBox(
          height: rowHeight * visibleRows * scale,
          child: _Body(state: state, onSelected: onSelected, checked: checked),
        ),
      ],
    );
  }
}

/// The picker's body per state: a spinner while loading, the failure worded when
/// unavailable, an empty note when the listing has no rows, and otherwise the
/// scrollable rows under the design's left rail.
class _Body extends StatelessWidget {
  const _Body({
    required this.state,
    required this.onSelected,
    required this.checked,
  });

  final AppPickerState state;
  final ValueChanged<PickableApp> onSelected;
  final Set<String>? checked;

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
        checked: checked,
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
    required this.checked,
  });

  final List<PickableApp> apps;
  final Map<String, Uint8List> icons;
  final ValueChanged<PickableApp> onSelected;
  final Set<String>? checked;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: colors.border, width: scale)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Flush rows: the design puts no gap between apps, only each row's
            // bottom divider against the container's left rail.
            for (final app in apps)
              _AppRow(
                app: app,
                icon: icons[app.iconKey],
                checked: checked?.contains(app.value),
                onTap: () => onSelected(app),
              ),
          ],
        ),
      ),
    );
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow({
    required this.app,
    required this.icon,
    required this.checked,
    required this.onTap,
  });

  final PickableApp app;
  final Uint8List? icon;
  final bool? checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return GlitchSurface(
      calm: colors.surface,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.horizontal(
              right: Radius.circular(tokens.metrics.roundCard),
            ),
            border: Border(
              bottom: BorderSide(color: colors.border, width: scale),
            ),
          ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.metrics.spacingSm,
          vertical: tokens.metrics.spacingXs,
        ),
        child: Row(
          children: [
            _AppIcon(bytes: icon),
            SizedBox(width: AppPickerBody.rowGap * scale),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.rowTitle.copyWith(
                      color: colors.fg,
                    ),
                  ),
                  if (app.subtitle case final subtitle?) ...[
                    SizedBox(height: tokens.metrics.spacing2xs),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.bodyS.copyWith(
                        color: colors.mutedFg,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (checked case final value?) ...[
              SizedBox(width: tokens.metrics.spacingSm),
              GlitchCheckbox(value: value),
            ],
          ],
        ),
      ),
    );
  }
}

/// The 24 circle before an app's name: its artwork when the icon bytes are in,
/// a neutral placeholder circle until then. Runtime bytes, not a font glyph, so
/// it is sized as drawn with no em correction.
class _AppIcon extends StatelessWidget {
  const _AppIcon({required this.bytes});

  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final size = AppPickerBody.rowIconSize * tokens.metrics.scale;

    if (bytes case final bytes?) {
      return ClipOval(
        child: Image.memory(
          bytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tokens.colors.surface3,
        shape: BoxShape.circle,
      ),
    );
  }
}
