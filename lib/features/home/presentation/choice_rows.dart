// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/l10n/balancer_text.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/badges/ping_badge.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/inline_name_field.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/sources/parsed_server.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../i18n/translations.g.dart';

/// The two-line row of K10 and K11. The container it sits in is `surface`, so
/// the pointer's tint is one rung up; the picked row is green with its
/// `accent-green` ring. The ring is a border inside the box, so the side
/// padding gives up its width.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    required this.children,
    this.selected = false,
    this.onTap,
    super.key,
  });

  static const height = 56.0;

  /// Every row ends in a 32 slot after the ping, so the pings of Auto, the
  /// providers and the servers share one right edge.
  static const trailingSlot = 32.0;
  final List<Widget> children;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return GlitchSurface(
      calm: colors.surface,
      picked: selected,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(metrics.roundCard),
            border: Border.all(
              color: selected ? colors.accentGreen : colors.border,
              width: metrics.scale,
            ),
          ),
      child: SizedBox(
        height: height * metrics.scale,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: metrics.spacingSm - metrics.scale,
          ),
          child: Row(spacing: metrics.spacingSm, children: children),
        ),
      ),
    );
  }
}

/// A label over a second line, filling what the row's ends leave.
class ChoiceTwoLines extends StatelessWidget {
  const ChoiceTwoLines({
    required this.title,
    required this.subtitle,
    super.key,
  });

  final String title;
  final Widget subtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.metrics.spacing2xs,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.label.copyWith(color: tokens.colors.fg),
          ),
          subtitle,
        ],
      ),
    );
  }
}

class ChoiceCaption extends StatelessWidget {
  const ChoiceCaption({required this.text, this.color, super.key});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.bodyS.copyWith(
        color: color ?? tokens.colors.mutedFg,
      ),
    );
  }
}

/// The ⋮ of a row, or an empty slot where the row has nothing to offer, so the
/// columns beside it stay where they are.
class MenuSlot extends StatelessWidget {
  const MenuSlot({required this.items, super.key});

  final List<GlitchMenuItem> items;

  @override
  Widget build(BuildContext context) {
    final scale = context.tokens.metrics.scale;
    if (items.isEmpty) {
      return SizedBox.square(dimension: ChoiceRow.trailingSlot * scale);
    }
    return GlitchOptionsMenu(items: items);
  }
}

/// The rename field in the place of a row's text, focused; the row keeps its
/// height.
class _Rename extends StatelessWidget {
  const _Rename({
    required this.name,
    required this.onRenamed,
    required this.onCancelled,
  });

  final String name;
  final ValueChanged<String> onRenamed;
  final VoidCallback onCancelled;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InlineNameField(
      initialValue: name,
      onSubmitted: onRenamed,
      onCancelled: onCancelled,
    ),
  );
}

/// K10's provider: the ⋮ at the left, the name over the one fact worth
/// knowing, the provider's best ping, and the chevron that opens its servers.
class ProviderChoiceRow extends StatelessWidget {
  const ProviderChoiceRow({
    required this.name,
    required this.fact,
    required this.pingMilliseconds,
    required this.menuItems,
    required this.onOpen,
    this.factColor,
    this.selected = false,
    this.renaming = false,
    this.onRenamed,
    this.onRenameCancelled,
    super.key,
  });

  final String name;
  final String fact;
  final Color? factColor;
  final int? pingMilliseconds;
  final List<GlitchMenuItem> menuItems;
  final VoidCallback onOpen;
  final bool selected;
  final bool renaming;
  final ValueChanged<String>? onRenamed;
  final VoidCallback? onRenameCancelled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return ChoiceRow(
      selected: selected,
      onTap: renaming ? null : onOpen,
      children: [
        MenuSlot(items: menuItems),
        if (renaming)
          _Rename(
            name: name,
            onRenamed: onRenamed ?? (_) {},
            onCancelled: onRenameCancelled ?? () {},
          )
        else
          ChoiceTwoLines(
            title: name,
            subtitle: ChoiceCaption(text: fact, color: factColor),
          ),
        PingBadge(milliseconds: pingMilliseconds),
        GlyphSlot(
          icon: tokens.icons.expand,
          size: GlitchMetrics.chevronGlyphSize,
          box: ChoiceRow.trailingSlot,
          color: tokens.colors.fg,
        ),
      ],
    );
  }
}

/// The name of the app's one balancer strategy as an Auto row's caption says
/// it: what a connect runs, the engine's own named when none is chosen.
String autoStrategyName(Translations t, AppPreferences? preferences) =>
    balancerStrategyText(
      balancerStrategyNamed(
        preferences?.engineMode ?? EngineMode.auto,
        preferences?.balancerStrategy,
      ),
      t,
    );

/// K10 and K11's Auto row: `vpn_lock` centred in the list's lead column, which
/// is the flag's width under a provider and the ⋮ slot's over the providers,
/// «Auto» over its caption, the best ping and an empty slot where a menu would
/// sit, so the pings stand at one right edge.
class AutoChoiceRow extends StatelessWidget {
  const AutoChoiceRow({
    required this.title,
    required this.caption,
    required this.pingMilliseconds,
    required this.onTap,
    this.selected = false,
    this.leadWidth = CountryFlag.rowWidth,
    super.key,
  });

  static const leadGlyphSize = 16.0;

  final String title;
  final String caption;
  final int? pingMilliseconds;
  final VoidCallback onTap;
  final bool selected;

  /// The width of the column the glyph is centred in.
  final double leadWidth;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return ChoiceRow(
      selected: selected,
      onTap: onTap,
      children: [
        GlyphSlot(
          icon: tokens.icons.vpnLock,
          size: leadGlyphSize,
          box: leadWidth,
          color: tokens.colors.fg,
        ),
        ChoiceTwoLines(title: title, subtitle: ChoiceCaption(text: caption)),
        PingBadge(milliseconds: pingMilliseconds),
        const MenuSlot(items: []),
      ],
    );
  }
}

/// K11's server: the flag, the name over its protocol line, the ping; a ⋮ only
/// on a server the user pasted.
class ServerChoiceRow extends StatelessWidget {
  const ServerChoiceRow({
    required this.name,
    required this.protocol,
    required this.pingMilliseconds,
    required this.onTap,
    this.transport,
    this.countryCode,
    this.menuItems = const [],
    this.selected = false,
    this.renaming = false,
    this.onRenamed,
    this.onRenameCancelled,
    super.key,
  });

  final String name;
  final ServerProtocol protocol;
  final String? transport;
  final String? countryCode;
  final int? pingMilliseconds;
  final List<GlitchMenuItem> menuItems;
  final VoidCallback onTap;
  final bool selected;
  final bool renaming;
  final ValueChanged<String>? onRenamed;
  final VoidCallback? onRenameCancelled;

  @override
  Widget build(BuildContext context) {
    return ChoiceRow(
      selected: selected,
      onTap: renaming ? null : onTap,
      children: [
        CountryFlag.row(countryCode: countryCode),
        if (renaming)
          _Rename(
            name: name,
            onRenamed: onRenamed ?? (_) {},
            onCancelled: onRenameCancelled ?? () {},
          )
        else
          ChoiceTwoLines(
            title: name,
            subtitle: ProtocolLine(protocol: protocol, transport: transport),
          ),
        PingBadge(milliseconds: pingMilliseconds),
        MenuSlot(items: menuItems),
      ],
    );
  }
}
