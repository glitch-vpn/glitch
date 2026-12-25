// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/connect_look_provider.dart';
import '../../../app/home_style.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/own_route.dart';
import '../../../core/ui/thumbnails/connect_look_thumbnail.dart';
import '../../../core/ui/thumbnails/home_style_thumbnail.dart';
import '../../../core/ui/thumbnails/thumbnail_tile.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../i18n/translations.g.dart';

String homeStyleName(Translations translations, HomeStyle style) {
  final labels = translations.settings.homeStyle;
  return switch (style) {
    HomeStyle.button => labels.button,
    HomeStyle.list => labels.list,
    HomeStyle.table => labels.table,
  };
}

String connectLookName(Translations translations, ConnectLookChoice look) {
  final labels = translations.settings.connectButton;
  return switch (look) {
    ConnectLookChoice.glitchDog => labels.glitchDog,
    ConnectLookChoice.powerComet => labels.powerComet,
  };
}

List<HomeStyle> homeStylesFor(ShellMode mode) => [
  for (final style in HomeStyle.values)
    if (homeStyleOffered(style, mode)) style,
];

/// The two rows of one settings group: Home style, and the Connect button
/// under it where the Home has the large button. Under List, Play in the bottom
/// bar is the Connect, so there is no look to choose.
List<Widget> homeStyleRows(HomeStyle style) => [
  const HomeStyleRow(),
  if (style != HomeStyle.list) const ConnectButtonRow(),
];

/// K43's Home style row of Settings › Interface and the desktop's General: the
/// Home in force under the label and its thumbnails in a sheet on a touch
/// shell, the thumbnails themselves in the row on the desktop.
class HomeStyleRow extends ConsumerWidget {
  const HomeStyleRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(homeStyleProvider);
    final mode = context.shellMode;
    final label = context.t.settings.homeStyle.title;
    final icon = context.tokens.icons.home;

    if (mode.isDesktopScope) {
      final repository = ref.read(settingsRepositoryProvider);
      final report = repositoryFailureReporter(context);
      return GlitchSettingsRow(
        icon: icon,
        label: label,
        child: ThumbnailTiles(
          children: [
            for (final option in homeStylesFor(mode))
              ThumbnailTile(
                label: homeStyleName(context.t, option),
                selected: option == style,
                thumbnail: HomeStyleThumbnail.window(style: option),
                onTap: () async {
                  if (option == style) return;
                  report(await repository.setHomeStyle(option));
                },
              ),
          ],
        ),
      );
    }

    return GlitchSettingsRow(
      icon: icon,
      label: label,
      value: homeStyleName(context.t, style),
      trail: GlitchRowTrail.link,
      onTap: () => showHomeStylePanel(context, ref, current: style),
    );
  }
}

/// K43's Connect button row, beside Home style where the Home has the large
/// button.
class ConnectButtonRow extends ConsumerWidget {
  const ConnectButtonRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = ref.watch(connectLookChoiceProvider);
    final label = context.t.settings.connectButton.title;
    final icon = context.tokens.icons.power;

    if (context.shellMode.isDesktopScope) {
      final repository = ref.read(settingsRepositoryProvider);
      final report = repositoryFailureReporter(context);
      return GlitchSettingsRow(
        icon: icon,
        label: label,
        child: ThumbnailTiles(
          children: [
            for (final option in ConnectLookChoice.values)
              ThumbnailTile(
                label: connectLookName(context.t, option),
                selected: option == look,
                thumbnail: ConnectLookThumbnail(look: option),
                onTap: () async {
                  if (option == look) return;
                  report(await repository.setConnectLook(option));
                },
              ),
          ],
        ),
      );
    }

    return GlitchSettingsRow(
      icon: icon,
      label: label,
      value: connectLookName(context.t, look),
      trail: GlitchRowTrail.link,
      onTap: () => showConnectLookPanel(context, ref, current: look),
    );
  }
}

/// NM54: the Homes as thumbnails in a sheet on a touch shell. A pick applies
/// and closes; the current one only closes.
Future<void> showHomeStylePanel(
  BuildContext context,
  WidgetRef ref, {
  required HomeStyle current,
}) {
  final repository = ref.read(settingsRepositoryProvider);
  final report = repositoryFailureReporter(context);
  final mode = context.shellMode;

  return showGlitchSheet<void>(
    context,
    builder:
        (panel) => GlitchPanelContent(
          title: panel.t.settings.homeStyle.title,
          icon: panel.tokens.icons.home,
          body: ThumbnailTiles(
            children: [
              for (final style in homeStylesFor(mode))
                ThumbnailTile(
                  label: homeStyleName(panel.t, style),
                  selected: style == current,
                  thumbnail: HomeStyleThumbnail.phone(style: style),
                  onTap: () async {
                    closeOwnRoute(panel);
                    if (style == current) return;
                    report(await repository.setHomeStyle(style));
                  },
                ),
            ],
          ),
        ),
  );
}

/// NM55: the Connect looks as thumbnails, in the same sheet.
Future<void> showConnectLookPanel(
  BuildContext context,
  WidgetRef ref, {
  required ConnectLookChoice current,
}) {
  final repository = ref.read(settingsRepositoryProvider);
  final report = repositoryFailureReporter(context);

  return showGlitchSheet<void>(
    context,
    builder:
        (panel) => GlitchPanelContent(
          title: panel.t.settings.connectButton.title,
          icon: panel.tokens.icons.power,
          body: ThumbnailTiles(
            children: [
              for (final look in ConnectLookChoice.values)
                ThumbnailTile(
                  label: connectLookName(panel.t, look),
                  selected: look == current,
                  thumbnail: ConnectLookThumbnail(look: look),
                  onTap: () async {
                    closeOwnRoute(panel);
                    if (look == current) return;
                    report(await repository.setConnectLook(look));
                  },
                ),
            ],
          ),
        ),
  );
}
