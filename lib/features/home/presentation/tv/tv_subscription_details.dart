// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/failure_reporter.dart';
import '../../../../core/ui/glitch_button.dart';
import '../../../../core/ui/glitch_content_warning.dart';
import '../../../../core/ui/glitch_loader.dart';
import '../../../../core/ui/glitch_section.dart';
import '../../../../core/ui/glitch_segmented.dart';
import '../../../../core/ui/glitch_settings_group.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../core/utils/timestamp_format.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/db/tables.dart';
import '../../../../data/sources/incoming_link.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/home_notifier.dart';
import '../../application/subscription_details.dart';
import '../add_config_stepper.dart';
import '../address_rows.dart';
import '../server_actions.dart';
import '../subscription_details_body.dart';

/// TV63 to TV65: a subscription's details on a screen under Home, titled with
/// the provider. The lead says what the subscription is (its address under the
/// mask, with no show or copy, and its server count) and nothing there takes
/// the D-pad. The main column holds what acts first, Update and Interval, then
/// the routing profile and the DNS, which are each one stop to read: OK on them
/// does nothing and the column scrolls to hold the block whole.
///
/// The TLS fingerprint is the general setting alone on the television
/// (Settings › Connection), so the provider's own choice is not here.
Future<void> pushTvSubscriptionDetails(
  BuildContext context, {
  required int providerId,
  required String name,
}) => pushTvScreen<void>(
  context,
  (_) => TvSubscriptionDetails(providerId: providerId, name: name),
);

class TvSubscriptionDetails extends ConsumerStatefulWidget {
  const TvSubscriptionDetails({
    required this.providerId,
    required this.name,
    super.key,
  });

  final int providerId;
  final String name;

  @override
  ConsumerState<TvSubscriptionDetails> createState() =>
      _TvSubscriptionDetailsState();
}

/// Runs [onArrived] in the frame after the details of [providerId] first arrive:
/// the routing profile is read on its own, so a screen can stand drawn, with a
/// loader, before they do.
void _whenDetailsArrive(
  ConsumerState state,
  int providerId,
  VoidCallback onArrived,
) {
  state.ref.listenManual(subscriptionDetailsProvider(providerId), (
    previous,
    next,
  ) {
    if (previous != null || next == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (state.mounted) onArrived();
    });
  });
}

class _TvSubscriptionDetailsState extends ConsumerState<TvSubscriptionDetails> {
  final _scroll = ScrollController();
  final _updateFocus = FocusNode(debugLabel: 'tv subscription update');

  @override
  void initState() {
    super.initState();
    // The D-pad, which waited on the way back, goes to Update.
    _whenDetailsArrive(this, widget.providerId, _updateFocus.requestFocus);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _updateFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.tokens.metrics.scale;
    final details = ref.watch(subscriptionDetailsProvider(widget.providerId));

    return TvScreen(
      backLabel: context.t.navigation.home,
      title: widget.name,
      main: false,
      child:
          details == null
              ? const Center(child: GlitchLoader())
              : _TwoColumns(
                scroll: _scroll,
                lead: _Lead(details: details),
                blocks: _Blocks(
                  providerId: widget.providerId,
                  details: details,
                  clearBelow: TvLayout.moreBelowFade * scale,
                  updateFocus: _updateFocus,
                ),
              ),
    );
  }
}

/// The lead column, `TvLayout.leadWidth` wide, beside the main column that scrolls [blocks].
class _TwoColumns extends StatelessWidget {
  const _TwoColumns({
    required this.scroll,
    required this.lead,
    required this.blocks,
  });

  final ScrollController scroll;
  final Widget lead;
  final Widget blocks;

  @override
  Widget build(BuildContext context) {
    final scale = context.tokens.metrics.scale;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: TvLayout.gutter * scale,
      children: [
        SizedBox(width: TvLayout.leadWidth * scale, child: lead),
        Expanded(
          child: TvFocusRoom.fading(
            scroll: scroll,
            child: SingleChildScrollView(
              controller: scroll,
              padding: EdgeInsets.all(TvLayout.focusRoom * scale),
              child: blocks,
            ),
          ),
        ),
      ],
    );
  }
}

/// Step 4 of the add stepper on the television (TV84), in the screen's body:
/// two columns like TV63. The lead holds the summary of what was added and the
/// subscription's address under the mask; the main column holds the blocks of
/// its details, which Done, in the screen's band, leads into with ↓.
class TvAddedSubscriptionDetails extends ConsumerStatefulWidget {
  const TvAddedSubscriptionDetails({required this.added, super.key});

  final AddedSubscription added;

  @override
  ConsumerState<TvAddedSubscriptionDetails> createState() =>
      _TvAddedSubscriptionDetailsState();
}

/// The lead does not scroll, so the name of the provider keeps to two lines.
const _leadNameLines = 2;

class _TvAddedSubscriptionDetailsState
    extends ConsumerState<TvAddedSubscriptionDetails> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final providerId = widget.added.providerId;
    final details = ref.watch(subscriptionDetailsProvider(providerId));
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return _TwoColumns(
      scroll: _scroll,
      lead: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.metrics.spacingSm,
        children: [
          AddedSummary(added: widget.added, nameMaxLines: _leadNameLines),
          if (details != null) _Lead(details: details, showServers: false),
        ],
      ),
      blocks:
          details == null
              ? const Center(child: GlitchLoader())
              : _Blocks(
                providerId: providerId,
                details: details,
                clearBelow: TvLayout.moreBelowFade * scale,
              ),
    );
  }
}

/// What a subscription is: its address under the mask and, unless
/// [showServers] is false, its server count. Nothing here takes the D-pad.
class _Lead extends StatelessWidget {
  const _Lead({required this.details, this.showServers = true});

  final SubscriptionDetails details;
  final bool showServers;

  @override
  Widget build(BuildContext context) {
    final translations = context.t;
    final labels = translations.subscriptionDetails;
    final subscription = details.subscription;

    return DetailsSection(
      title: labels.section.subscription,
      rows: [
        GlitchSettingsValueRow(
          label: labels.row.address,
          child: AddressValueText(
            oneLine: true,
            text: maskedSubscriptionAddress(
              scheme: subscription.subscriptionScheme,
              host: subscription.subscriptionHost,
              port: subscription.subscriptionPort,
            ),
          ),
        ),
        if (showServers)
          GlitchSettingsValueRow(
            label: translations.addConfig.facts.servers,
            child: AddressValueText(text: '${details.serverCount}'),
          ),
      ],
    );
  }
}

/// Update and Interval, then the routing profile and the DNS, each of the last
/// two one stop to read. A column for the screen's main column to scroll, in
/// Details and under step 4 of the add flow alike.
class _Blocks extends ConsumerStatefulWidget {
  const _Blocks({
    required this.providerId,
    required this.details,
    required this.clearBelow,
    this.updateFocus,
  });

  final int providerId;
  final SubscriptionDetails details;

  /// What a reading stop keeps free under it once reached: the fade the
  /// hosting column ends in.
  final double clearBelow;

  /// The node of Update, for a page that moves the D-pad there itself; the
  /// block makes its own without one.
  final FocusNode? updateFocus;

  @override
  ConsumerState<_Blocks> createState() => _BlocksState();
}

class _BlocksState extends ConsumerState<_Blocks> {
  late final _updateFocus =
      widget.updateFocus ?? FocusNode(debugLabel: 'tv subscription update');

  /// The Updates block, which comes into view whole with Update.
  final _updatesKey = GlobalKey();

  /// The last update did not reach the subscription: the warning stands under
  /// Updates until the next one answers.
  bool _updateFailed = false;

  @override
  void dispose() {
    if (widget.updateFocus == null) _updateFocus.dispose();
    super.dispose();
  }

  Future<void> _update() async {
    final failed = await refreshProvider(
      context,
      ref,
      widget.providerId,
      toastsFetchFailure: false,
    );
    if (mounted) setState(() => _updateFailed = failed);
  }

  Future<void> _setInterval(RefreshInterval interval) async {
    final report = repositoryFailureReporter(context);
    report(
      await ref
          .read(subscriptionRepositoryProvider)
          .setRefreshInterval(widget.providerId, interval),
    );
  }

  KeyEventResult _walkIntervals(KeyEvent event, RefreshInterval current) =>
      tvStepThrough(
        event,
        current: RefreshInterval.values.indexOf(current),
        count: RefreshInterval.values.length,
        onStep: (next) => _setInterval(RefreshInterval.values[next]),
      );

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final labels = translations.subscriptionDetails;
    final details = widget.details;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        _Updates(
          providerId: widget.providerId,
          details: details,
          updateFocus: _updateFocus,
          blockKey: _updatesKey,
          failed: _updateFailed,
          onUpdate: _update,
          onKeyEvent:
              (event) =>
                  _walkIntervals(event, details.subscription.refreshInterval),
        ),
        _ReadingStop(
          title: labels.section.routingProfile,
          clearBelow: widget.clearBelow,
          rows: [
            GlitchSettingsValueRow(
              label: labels.row.address,
              child: AddressValueText(
                text: _orAbsent(details.subscription.autoroutingUrl),
              ),
            ),
            GlitchSettingsValueRow(
              label: translations.settings.routing.geo.geoip,
              child: AddressValueText(text: _orAbsent(details.geoipUrl)),
            ),
            GlitchSettingsValueRow(
              label: translations.settings.routing.geo.geosite,
              child: AddressValueText(text: _orAbsent(details.geositeUrl)),
            ),
          ],
        ),
        _ReadingStop(
          title: translations.settings.routing.dns.title,
          clearBelow: widget.clearBelow,
          rows: [
            GlitchSettingsValueRow(
              label: labels.row.throughVpn,
              child: AddressValueText(
                text: _resolvers(details.throughVpnResolvers),
              ),
            ),
            GlitchSettingsValueRow(
              label: labels.row.bypassVpn,
              child: AddressValueText(
                text: _resolvers(details.bypassVpnResolvers),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static String _orAbsent(String? text) => text ?? _absent;

  static String _resolvers(List<String> resolvers) =>
      resolvers.isEmpty ? _absent : resolvers.join(', ');
}

const _absent = SubscriptionDetailsBody.absent;

/// Update and Interval: the time of the last update, the button that runs one
/// and the interval the D-pad steps through. It alone watches the home state,
/// so a provider's refresh redraws this block and not the screen.
class _Updates extends ConsumerWidget {
  const _Updates({
    required this.providerId,
    required this.details,
    required this.updateFocus,
    required this.blockKey,
    required this.failed,
    required this.onUpdate,
    required this.onKeyEvent,
  });

  /// K14's segment of the interval, in the page's pixels.
  static const _segmentWidth = 52.0;

  final int providerId;
  final SubscriptionDetails details;
  final FocusNode updateFocus;

  /// Names the block, so Update reveals it with its title and top.
  final GlobalKey blockKey;

  /// The last update did not reach the subscription.
  final bool failed;
  final VoidCallback onUpdate;
  final KeyEventResult Function(KeyEvent event) onKeyEvent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final labels = translations.subscriptionDetails;
    final subscription = details.subscription;
    final updatedAt = subscription.lastSuccessAt?.toLocal();
    final refreshing = ref
        .watch(homeControllerProvider)
        .refreshing
        .contains(providerId);

    return GlitchSection(
      key: blockKey,
      title: labels.section.updates,
      children: [
        GlitchSettingsGroup.unclipped(
          children: [
            // The row paints its own fill, which the block's rounded top
            // corners would otherwise lie under.
            ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(tokens.metrics.roundCard),
              ),
              child: GlitchSettingsRow(
                label: labels.row.updated,
                value:
                    updatedAt == null
                        ? _absent
                        : '${formatTime(updatedAt)} ${formatDate(updatedAt)}',
                control: TvRevealOnFocus(
                  revealWith: blockKey,
                  child: GlitchButton.secondary(
                    label: translations.serverSelection.update,
                    icon: tokens.icons.refresh,
                    loading: refreshing,
                    focusNode: updateFocus,
                    onPressed: onUpdate,
                  ),
                ),
              ),
            ),
            TvSettingsRow(
              label: labels.row.interval,
              control: IgnorePointer(
                child: GlitchSegmented<RefreshInterval>(
                  options: [
                    for (final interval in RefreshInterval.values)
                      GlitchSegment(
                        value: interval,
                        label:
                            interval.hours == null
                                ? labels.intervalAuto
                                : '${interval.hours} '
                                    '${translations.duration.hours}',
                      ),
                  ],
                  selected: subscription.refreshInterval,
                  onSelected: (_) {},
                  itemWidth: _segmentWidth,
                  height: tokens.metrics.control / tokens.metrics.scale,
                ),
              ),
              onKeyEvent: onKeyEvent,
            ),
          ],
        ),
        if (failed)
          GlitchContentWarning(text: translations.subscription.updateFailed),
      ],
    );
  }
}

/// A block the D-pad stops on to read: its addresses wrap at their tokens and
/// are never cut, so their length is the provider's, and the column scrolls
/// to hold the block whole, [clearBelow] clear of its foot.
class _ReadingStop extends StatelessWidget {
  const _ReadingStop({
    required this.title,
    required this.clearBelow,
    required this.rows,
  });

  final String title;
  final double clearBelow;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return GlitchSection(
      title: title,
      children: [
        TvFocusBox(
          label: title,
          radius: tokens.metrics.roundCard,
          clearBelow: clearBelow,
          builder:
              (context, focused) => GlitchSettingsGroup.unclipped(
                fill: focused ? tokens.colors.surface2 : null,
                children: rows,
              ),
        ),
      ],
    );
  }
}
