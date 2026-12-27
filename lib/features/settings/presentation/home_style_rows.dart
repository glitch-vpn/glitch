// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/connect_look_provider.dart';
import '../../../app/home_style.dart';
import '../../../app/reduce_motion.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_leaving_row.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/thumbnails/connect_look_thumbnail.dart';
import '../../../core/ui/thumbnails/home_style_thumbnail.dart';
import '../../../core/ui/thumbnails/thumbnail_tile.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../i18n/translations.g.dart';
import 'asked_choice.dart';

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

/// The settings block of what Home looks like: Home style, and the Connect
/// button under it where the Home has the large button. Under List, Play in the
/// bottom bar is the Connect, so there is no look to choose and its row closes.
class HomeStyleBlock extends ConsumerWidget {
  const HomeStyleBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => GlitchLeavingRow(
    shown: ref.watch(homeStyleProvider) != HomeStyle.list,
    still: ref.watch(reduceMotionProvider),
    row: const ConnectButtonRow(),
    builder:
        (context, connectButton) => GlitchSettingsGroup(
          children: [
            const HomeStyleRow(),
            if (connectButton != null) connectButton,
          ],
        ),
  );
}

/// K43's Home style row of Settings › Interface and the desktop's General: the
/// thumbnails under the label. A pick applies at once.
class HomeStyleRow extends ConsumerStatefulWidget {
  const HomeStyleRow({super.key});

  @override
  ConsumerState<HomeStyleRow> createState() => _HomeStyleRowState();
}

class _HomeStyleRowState extends ConsumerState<HomeStyleRow>
    with AskedChoice<HomeStyle, HomeStyleRow> {
  @override
  Widget build(BuildContext context) {
    final style = ref.watch(homeStyleProvider);
    shown(style);
    final mode = context.shellMode;
    final repository = ref.read(settingsRepositoryProvider);

    return GlitchSettingsRow(
      icon: context.tokens.icons.home,
      label: context.t.settings.homeStyle.title,
      child: ThumbnailTiles(
        children: [
          for (final option in homeStylesFor(mode))
            ThumbnailTile(
              label: homeStyleName(context.t, option),
              selected: option == style,
              thumbnail:
                  mode.isDesktopScope
                      ? HomeStyleThumbnail.window(style: option)
                      : HomeStyleThumbnail.phone(style: option),
              onTap:
                  () => ask(
                    option,
                    inForce: style,
                    write: () => repository.setHomeStyle(option),
                  ),
            ),
        ],
      ),
    );
  }
}

/// K43's Connect button row, beside Home style where the Home has the large
/// button.
class ConnectButtonRow extends ConsumerStatefulWidget {
  const ConnectButtonRow({super.key});

  @override
  ConsumerState<ConnectButtonRow> createState() => _ConnectButtonRowState();
}

class _ConnectButtonRowState extends ConsumerState<ConnectButtonRow>
    with AskedChoice<ConnectLookChoice, ConnectButtonRow> {
  @override
  Widget build(BuildContext context) {
    final look = ref.watch(connectLookChoiceProvider);
    shown(look);
    final repository = ref.read(settingsRepositoryProvider);

    return GlitchSettingsRow(
      icon: context.tokens.icons.power,
      label: context.t.settings.connectButton.title,
      child: ThumbnailTiles(
        children: [
          for (final option in ConnectLookChoice.values)
            ThumbnailTile(
              label: connectLookName(context.t, option),
              selected: option == look,
              thumbnail: ConnectLookThumbnail(look: option),
              onTap:
                  () => ask(
                    option,
                    inForce: look,
                    write: () => repository.setConnectLook(option),
                  ),
            ),
        ],
      ),
    );
  }
}
