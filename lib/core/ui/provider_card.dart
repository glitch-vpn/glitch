// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../data/db/tables.dart';
import '../../data/repositories/subscription_repository.dart';
import '../format/units.dart';
import '../theme/glitch_tokens.dart';
import '../utils/timestamp_format.dart';
import '../../i18n/translations.g.dart';
import 'balancer_row.dart';
import 'glitch/gradient_ring.dart';
import 'glitch_options_menu.dart';
import 'glitch_progress_bar.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import 'inline_name_field.dart';
import 'server_row.dart';
import 'surface_stroke.dart';

enum ServerListLayout { rows, grid }

/// The design draws the two as separate components rather than as variants:
/// only a subscription has a provider to refresh from, and the two cards pad
/// their contents differently because the subscription header carries a second
/// row.
enum ProviderCardKind { manual, subscription }

class ProviderCardServer {
  const ProviderCardServer({
    required this.id,
    required this.data,
    this.selected = false,
    this.enabled = true,
    this.unsupportedReason,
  });

  final int id;
  final ServerRowData data;
  final bool selected;
  final bool enabled;
  final String? unsupportedReason;
}

class ProviderCard extends StatelessWidget {
  const ProviderCard({
    required this.title,
    required this.servers,
    required this.expanded,
    required this.layout,
    required this.onToggleExpanded,
    required this.onToggleLayout,
    this.kind = ProviderCardKind.manual,
    this.subscription,
    this.expired = false,
    this.onOpenLink,
    this.updatedLabel,
    this.balancerLabel,
    this.balancerSelected = false,
    this.onBalancerTap,
    this.onRefresh,
    this.onMeasurePings,
    this.menuItems = const [],
    this.balancerMenuItems = const [],
    this.serverMenuItems,
    this.onServerTap,
    this.emptyPlaceholder,
    this.refreshing = false,
    this.measuring = false,
    this.editingTitle = false,
    this.onTitleRenamed,
    this.onTitleRenameCancelled,
    this.editingServerId,
    this.onServerRenamed,
    this.onServerRenameCancelled,
    super.key,
  });

  static const headerHeight = 32.0;
  static const togglerBox = 32.0;
  static const togglerIconSize = 16.0;
  static const providerIconBox = 26.0;
  static const providerIconSize = 18.0;
  static const optionsBox = 32.0;
  static const actionButtonSize = 40.0;
  static const actionIconSize = 18.0;
  static const listHeaderHeight = 24.0;
  static const layoutToggleSize = 24.0;
  static const layoutToggleRadius = 4.0;
  static const layoutToggleIconSize = 12.0;
  static const rowGap = 8.0;

  /// The support and site links are a smaller round control than the refresh
  /// and ping buttons — 32 with a 14 glyph, against their 40 with 18.
  static const linkButtonSize = 32.0;
  static const linkIconSize = 14.0;

  /// Flutter takes the border out of the content box where Figma draws it on
  /// the edge, so a grid cell is the design's row height plus both edges.
  static double gridRowHeight({required bool withMenu}) =>
      ServerRow.heightFor(withMenu: withMenu) + 2;

  final String title;
  final List<ProviderCardServer> servers;
  final bool expanded;
  final ServerListLayout layout;
  final VoidCallback onToggleExpanded;
  final VoidCallback onToggleLayout;

  final ProviderCardKind kind;

  /// The last fetch's projection for a subscription group, or null before the
  /// first fetch has landed. Ignored for a manual group. Never carries the
  /// subscription URL — that stays behind the repository.
  final SubscriptionWithProvider? subscription;

  /// Whether the subscription's own date has passed. Decided by the caller
  /// rather than read off the clock here, so a golden draws the same picture
  /// whenever it runs.
  final bool expired;

  /// Hands a support or site address to the browser. The address is a plain
  /// documentation-style link the app never dials itself, so opening it on an
  /// explicit tap is not a first-party endpoint.
  final void Function(String url)? onOpenLink;

  final String? updatedLabel;

  final String? balancerLabel;
  final bool balancerSelected;
  final VoidCallback? onBalancerTap;

  final VoidCallback? onRefresh;
  final VoidCallback? onMeasurePings;
  final List<GlitchMenuItem> menuItems;
  final List<GlitchMenuItem> balancerMenuItems;

  /// Built per server so a menu can carry that server's identity, and null when
  /// the group's servers are not the user's to edit.
  final List<GlitchMenuItem> Function(int serverId)? serverMenuItems;

  final void Function(int serverId)? onServerTap;

  final Widget? emptyPlaceholder;
  final bool refreshing;
  final bool measuring;

  final bool editingTitle;
  final ValueChanged<String>? onTitleRenamed;
  final VoidCallback? onTitleRenameCancelled;

  final int? editingServerId;
  final void Function(int serverId, String name)? onServerRenamed;
  final VoidCallback? onServerRenameCancelled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final horizontal = tokens.metrics.spacingSm;
    final vertical = switch (kind) {
      ProviderCardKind.manual => tokens.metrics.spacingSm,
      ProviderCardKind.subscription => tokens.metrics.spacingXs,
    };

    // A manual group never carries a subscription row. The warning sits above
    // the title and the traffic block below it, both between the two kinds'
    // shared edges, so the seams take the gap and the card's edges keep the
    // outer padding.
    final status = kind == ProviderCardKind.subscription ? subscription : null;
    final hasWarning = status?.insecure ?? false;
    final hasStatus = status != null && _hasStatusBody(status);
    final seam = tokens.metrics.spacingXs;

    // The border stays on the Material instead of moving into the surface's
    // decoration, which would inset the card's content by its width the way
    // `gridRowHeight` accounts for on a row.
    return Material(
      type: MaterialType.transparency,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.metrics.roundMd),
        side: BorderSide(color: tokens.colors.border, width: scale),
      ),
      child: GlitchSurface(
        calm: tokens.colors.surface,
        enabled: !editingTitle,
        decoration: (fill, _) => BoxDecoration(color: fill),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasWarning)
              _InsecureWarning(
                padding: EdgeInsets.fromLTRB(
                  horizontal,
                  vertical,
                  horizontal,
                  0,
                ),
              ),
            // The header carries the card's padding rather than sitting inside
            // it, so that collapsed — where the header is the whole card — the
            // card's own edges answer a hover and a tap.
            _Header(
              title: title,
              icon: switch (kind) {
                ProviderCardKind.manual => tokens.icons.account,
                ProviderCardKind.subscription => tokens.icons.globe,
              },
              expanded: expanded,
              onToggleExpanded: onToggleExpanded,
              menuItems: menuItems,
              editing: editingTitle,
              onRenamed: onTitleRenamed,
              onRenameCancelled: onTitleRenameCancelled,
              padding: EdgeInsets.fromLTRB(
                horizontal,
                hasWarning ? seam : vertical,
                horizontal,
                hasStatus ? seam : (expanded ? 0 : vertical),
              ),
            ),
            if (hasStatus)
              _SubscriptionStatus(
                subscription: status,
                expired: expired,
                padding: EdgeInsets.fromLTRB(
                  horizontal,
                  0,
                  horizontal,
                  expanded ? 0 : vertical,
                ),
              ),
            if (expanded)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontal,
                  tokens.metrics.spacingMd,
                  horizontal,
                  vertical,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Actions(
                      onRefresh:
                          kind == ProviderCardKind.subscription
                              ? onRefresh
                              : null,
                      onMeasurePings: onMeasurePings,
                      refreshing: refreshing,
                      measuring: measuring,
                      siteUrl: status?.webPageUrl,
                      supportUrl: status?.supportUrl,
                      onOpenLink: onOpenLink,
                    ),
                    if (balancerLabel != null) ...[
                      SizedBox(height: tokens.metrics.spacingSm),
                      BalancerRow(
                        label: balancerLabel!,
                        selected: balancerSelected,
                        onTap: onBalancerTap,
                        menuItems: balancerMenuItems,
                      ),
                    ],
                    SizedBox(height: tokens.metrics.spacingMd),
                    _ListHeader(
                      updatedLabel: updatedLabel,
                      layout: layout,
                      onToggleLayout: onToggleLayout,
                    ),
                    SizedBox(height: tokens.metrics.spacingSm),
                    if (servers.isEmpty)
                      emptyPlaceholder ?? const SizedBox.shrink()
                    else
                      _ServerList(
                        servers: servers,
                        layout: layout,
                        onServerTap: onServerTap,
                        serverMenuItems: serverMenuItems,
                        editingServerId: editingServerId,
                        onServerRenamed: onServerRenamed,
                        onServerRenameCancelled: onServerRenameCancelled,
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.icon,
    required this.expanded,
    required this.onToggleExpanded,
    required this.menuItems,
    required this.editing,
    required this.onRenamed,
    required this.onRenameCancelled,
    required this.padding,
  });

  final String title;
  final IconData icon;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final List<GlitchMenuItem> menuItems;
  final bool editing;
  final ValueChanged<String>? onRenamed;
  final VoidCallback? onRenameCancelled;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final titleStyle = tokens.typography.header5.copyWith(color: colors.fg);
    final menu =
        editing
            ? null
            : GlitchOptionsMenu(
              items: menuItems,
              size: ProviderCard.optionsBox,
            );

    // A pointer reaches every ink target on its way down, so a menu inside the
    // header's target would drive the card's fill from a control that has a
    // ripple of its own. It sits beside the target instead, and the padding
    // splits at the seam so the card's edges stay part of the target.
    return Row(
      children: [
        Expanded(
          child: GlitchSurfaceTarget(
            onTap: editing ? null : onToggleExpanded,
            child: Padding(
              padding: menu == null ? padding : padding.copyWith(right: 0),
              child: SizedBox(
                height: ProviderCard.headerHeight * scale,
                child: Row(
                  children: [
                    GlyphSlot(
                      icon:
                          expanded
                              ? tokens.icons.chevronDown
                              : tokens.icons.expand,
                      size: ProviderCard.togglerIconSize,
                      box: ProviderCard.togglerBox,
                      color: colors.fg,
                    ),
                    SizedBox(width: tokens.metrics.spacingSm),
                    GlyphSlot(
                      icon: icon,
                      size: ProviderCard.providerIconSize,
                      box: ProviderCard.providerIconBox,
                      color: colors.fg,
                    ),
                    SizedBox(width: tokens.metrics.spacingSm),
                    Expanded(
                      child:
                          editing
                              ? InlineNameField(
                                initialValue: title,
                                style: titleStyle,
                                onSubmitted: onRenamed ?? (_) {},
                                onCancelled: onRenameCancelled ?? () {},
                              )
                              : Text(
                                title,
                                overflow: TextOverflow.ellipsis,
                                style: titleStyle,
                              ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (menu != null)
          Padding(padding: padding.copyWith(left: 0), child: menu),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.onRefresh,
    required this.onMeasurePings,
    required this.refreshing,
    required this.measuring,
    required this.siteUrl,
    required this.supportUrl,
    required this.onOpenLink,
  });

  final VoidCallback? onRefresh;
  final VoidCallback? onMeasurePings;
  final bool refreshing;
  final bool measuring;
  final String? siteUrl;
  final String? supportUrl;
  final void Function(String url)? onOpenLink;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    Widget round(
      double box,
      double glyph,
      IconData icon,
      VoidCallback? onPressed,
    ) => SizedBox(
      width: box * scale,
      height: box * scale,
      child: Material(
        color: colors.surface2,
        shape: CircleBorder(
          side: BorderSide(color: colors.border, width: scale),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Icon(icon, size: tokens.metrics.icon(glyph), color: colors.fg),
        ),
      ),
    );

    Widget action(IconData icon, VoidCallback? onPressed) => round(
      ProviderCard.actionButtonSize,
      ProviderCard.actionIconSize,
      icon,
      onPressed,
    );

    Widget? link(String? url, IconData icon) =>
        url == null || onOpenLink == null
            ? null
            : round(
              ProviderCard.linkButtonSize,
              ProviderCard.linkIconSize,
              icon,
              () => onOpenLink!(url),
            );

    final site = link(siteUrl, tokens.icons.account);
    final support = link(supportUrl, tokens.icons.support);

    return Row(
      children: [
        if (onRefresh != null) ...[
          GradientRing(
            active: refreshing,
            strokeWidth: GradientRing.designStroke * scale,
            child: action(tokens.icons.refresh, onRefresh),
          ),
          SizedBox(width: tokens.metrics.spacingSm),
        ],
        GradientRing(
          active: measuring,
          strokeWidth: GradientRing.designStroke * scale,
          child: action(tokens.icons.measurePing, onMeasurePings),
        ),
        if (site != null || support != null) ...[
          const Spacer(),
          if (site != null) site,
          if (site != null && support != null)
            SizedBox(width: tokens.metrics.spacingSm),
          if (support != null) support,
        ],
      ],
    );
  }
}

class _ListHeader extends StatelessWidget {
  const _ListHeader({
    required this.updatedLabel,
    required this.layout,
    required this.onToggleLayout,
  });

  final String? updatedLabel;
  final ServerListLayout layout;
  final VoidCallback onToggleLayout;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return SizedBox(
      height: ProviderCard.listHeaderHeight * scale,
      child: Row(
        children: [
          if (updatedLabel != null)
            Text(
              updatedLabel!,
              style: tokens.typography.plainXxs.copyWith(
                color: tokens.colors.mutedFg,
              ),
            ),
          const Spacer(),
          _LayoutToggle(layout: layout, onToggle: onToggleLayout),
        ],
      ),
    );
  }
}

/// The design gives this control a box of its own — `server-layout-btn` — and
/// no interactive variants, so it climbs `icon-btn`'s ladder.
class _LayoutToggle extends StatelessWidget {
  const _LayoutToggle({required this.layout, required this.onToggle});

  final ServerListLayout layout;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final box = ProviderCard.layoutToggleSize * scale;

    return SizedBox(
      width: box,
      height: box,
      child: GlitchSurface(
        calm: colors.surface2,
        onTap: onToggle,
        decoration:
            (fill, state) => BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(
                ProviderCard.layoutToggleRadius * scale,
              ),
              border: Border.all(
                color: surfaceStroke(colors, state),
                width: scale,
              ),
            ),
        child: Icon(
          layout == ServerListLayout.rows
              ? tokens.icons.layoutGrid
              : tokens.icons.layoutRows,
          size: tokens.metrics.icon(ProviderCard.layoutToggleIconSize),
          color: colors.fg,
        ),
      ),
    );
  }
}

class _ServerList extends StatelessWidget {
  const _ServerList({
    required this.servers,
    required this.layout,
    required this.onServerTap,
    required this.serverMenuItems,
    required this.editingServerId,
    required this.onServerRenamed,
    required this.onServerRenameCancelled,
  });

  final List<ProviderCardServer> servers;
  final ServerListLayout layout;
  final void Function(int serverId)? onServerTap;
  final List<GlitchMenuItem> Function(int serverId)? serverMenuItems;
  final int? editingServerId;
  final void Function(int serverId, String name)? onServerRenamed;
  final VoidCallback? onServerRenameCancelled;

  @override
  Widget build(BuildContext context) {
    final scale = context.tokens.metrics.scale;
    final gap = ProviderCard.rowGap * scale;

    Widget row(ProviderCardServer server) => ServerRow(
      data: server.data,
      selected: server.selected,
      enabled: server.enabled,
      unsupportedReason: server.unsupportedReason,
      onTap: onServerTap == null ? null : () => onServerTap!(server.id),
      menuItems: serverMenuItems?.call(server.id) ?? const [],
      editing: editingServerId == server.id,
      onRenamed: (name) => onServerRenamed?.call(server.id, name),
      onRenameCancelled: onServerRenameCancelled,
    );

    if (layout == ServerListLayout.rows) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final server in servers) ...[
            if (server != servers.first) SizedBox(height: gap),
            row(server),
          ],
        ],
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: servers.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: gap,
        crossAxisSpacing: gap,
        mainAxisExtent:
            ProviderCard.gridRowHeight(withMenu: serverMenuItems != null) *
            scale,
      ),
      itemBuilder: (context, index) => row(servers[index]),
    );
  }
}

/// Whether the subscription's status area draws anything below the title: a
/// message for every non-`ok` state, the traffic block when the last fetch
/// carried usage the group does not hide, and a refill date on its own when it
/// hides its figures but dated their return.
bool _hasStatusBody(SubscriptionWithProvider s) =>
    s.state != SubscriptionState.ok || _hasTraffic(s) || s.refillAt != null;

bool _hasTraffic(SubscriptionWithProvider s) =>
    !s.hideTraffic &&
    (s.trafficUp != null || s.trafficDown != null || s.trafficTotal != null);

/// The second row of the subscription header: the traffic bar and the lines
/// that date its limit while the last fetch stands, or a single danger line
/// naming why it does not — payment owed, an update that failed or was refused,
/// a plan that ended. A group that hides its usage still gets the row when the
/// refill date has somewhere to go.
class _SubscriptionStatus extends StatelessWidget {
  const _SubscriptionStatus({
    required this.subscription,
    required this.expired,
    required this.padding,
  });

  final SubscriptionWithProvider subscription;
  final bool expired;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.subscription;
    final style = tokens.typography.plainXxs;

    Widget message(String text) =>
        Text(text, style: style.copyWith(color: colors.danger));

    final body = switch (subscription.state) {
      SubscriptionState.paymentRequired => message(labels.paymentRequired),
      SubscriptionState.transient => message(labels.updateFailed),
      SubscriptionState.rejected => message(labels.updateRejected),
      SubscriptionState.ended => message(labels.ended),
      SubscriptionState.ok => _traffic(tokens, labels, style),
    };

    return Padding(padding: padding, child: body);
  }

  Widget _traffic(
    GlitchTokens tokens,
    Translations$subscription$en labels,
    TextStyle style,
  ) {
    final colors = tokens.colors;
    final s = subscription;
    final hasFigures = _hasTraffic(s);

    final used = (s.trafficUp ?? 0) + (s.trafficDown ?? 0);
    final total = s.trafficTotal;
    final metered = total != null && total > 0;
    final expires = s.expiresAt;
    final gap = SizedBox(width: tokens.metrics.spacingSm);

    final lines = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: _LimitLines(
            usage:
                hasFigures
                    ? '${formatBytes(used)} / '
                        '${metered ? formatBytes(total) : labels.unlimited}'
                    : null,
            exhausted: hasFigures && metered && used >= total,
            refillAt: s.refillAt,
          ),
        ),
        if (expired) ...[
          gap,
          Text(labels.expired, style: style.copyWith(color: colors.danger)),
        ] else if (expires != null) ...[
          gap,
          Text(
            labels.expires(date: formatDate(expires.toLocal())),
            style: style.copyWith(color: colors.mutedFg),
          ),
        ],
      ],
    );

    if (!hasFigures) return lines;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TrafficBar(
          value: metered ? (used / total).clamp(0.0, 1.0) : 1.0,
          colors:
              metered
                  ? [colors.accentGreen, colors.accentYellow, colors.danger]
                  : [colors.accentGreen, colors.accentGreen],
        ),
        SizedBox(height: tokens.metrics.spacing2xs),
        lines,
      ],
    );
  }
}

/// The usage bar: the shared [GlitchProgressBar] track drawn in a usage-severity
/// gradient instead of the brand one — green while there is headroom, through
/// gold, into danger as the allowance runs out. An unmetered plan draws a full
/// solid-green bar.
class _TrafficBar extends StatelessWidget {
  const _TrafficBar({required this.value, required this.colors});

  final double value;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) =>
      GlitchProgressBar(value: value, colors: colors);
}

/// What the bar reads as in words: the allowance against its cap, turning danger
/// once it is spent, and below it the moment the cap comes back when the last
/// fetch dated one. A null [usage] is a group that hides its figures — then the
/// refill date is the whole line.
class _LimitLines extends StatelessWidget {
  const _LimitLines({
    required this.usage,
    required this.exhausted,
    required this.refillAt,
  });

  final String? usage;
  final bool exhausted;
  final DateTime? refillAt;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.subscription;
    final style = tokens.typography.plainXxs;
    final refill = refillAt;
    final allowance = usage;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (allowance != null)
          Text(
            exhausted
                ? labels.limitReached(value: allowance)
                : labels.limit(value: allowance),
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(
              color: exhausted ? colors.danger : colors.mutedFg,
            ),
          ),
        if (refill != null) ...[
          if (allowance != null) SizedBox(height: tokens.metrics.spacing2xs),
          Text(
            labels.limitResets(date: formatTimestamp(refill.toLocal())),
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(color: colors.accentYellow),
          ),
        ],
      ],
    );
  }
}

/// The plain-http warning the design draws above the title in `accent-yellow`,
/// legibility over identity, so it re-tints per theme.
class _InsecureWarning extends StatelessWidget {
  const _InsecureWarning({required this.padding});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: padding,
      child: Text(
        context.t.subscription.insecure,
        style: tokens.typography.plainXxs.copyWith(
          color: tokens.colors.accentYellow,
        ),
      ),
    );
  }
}
