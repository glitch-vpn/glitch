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
import '../../../../core/ui/tv_more_below.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../core/utils/timestamp_format.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/db/tables.dart';
import '../../../../data/sources/incoming_link.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/home_notifier.dart';
import '../../application/subscription_details.dart';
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

class _TvSubscriptionDetailsState extends ConsumerState<TvSubscriptionDetails> {
  final _scroll = ScrollController();
  final _updateFocus = FocusNode(debugLabel: 'tv subscription update');

  /// The last update did not reach the subscription: the warning stands under
  /// Updates until the next one answers.
  bool _updateFailed = false;

  @override
  void initState() {
    super.initState();
    // The routing profile is read on its own, so the details can arrive after
    // the screen: the D-pad, which waited on the way back, goes to Update.
    ref.listenManual(subscriptionDetailsProvider(widget.providerId), (
      previous,
      next,
    ) {
      if (previous != null || next == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _updateFocus.requestFocus();
      });
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _updateFocus.dispose();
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
    final scale = tokens.metrics.scale;
    final translations = context.t;
    final labels = translations.subscriptionDetails;
    final details = ref.watch(subscriptionDetailsProvider(widget.providerId));

    return TvScreen(
      backLabel: translations.navigation.home,
      title: widget.name,
      main: false,
      child:
          details == null
              ? const Center(child: GlitchLoader())
              : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: TvLayout.gutter * scale,
                children: [
                  SizedBox(
                    width: TvLayout.leadWidth * scale,
                    child: _Lead(details: details),
                  ),
                  Expanded(
                    child: TvFocusRoom(
                      child: Stack(
                        children: [
                          SingleChildScrollView(
                            controller: _scroll,
                            padding: EdgeInsets.all(TvLayout.focusRoom * scale),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: tokens.metrics.spacingLg,
                              children: [
                                _Updates(
                                  providerId: widget.providerId,
                                  details: details,
                                  updateFocus: _updateFocus,
                                  failed: _updateFailed,
                                  onUpdate: _update,
                                  onKeyEvent:
                                      (event) => _walkIntervals(
                                        event,
                                        details.subscription.refreshInterval,
                                      ),
                                ),
                                _ReadingStop(
                                  title: labels.section.routingProfile,
                                  rows: [
                                    GlitchSettingsValueRow(
                                      label: labels.row.address,
                                      child: AddressValueText(
                                        text: _orAbsent(
                                          details.subscription.autoroutingUrl,
                                        ),
                                      ),
                                    ),
                                    GlitchSettingsValueRow(
                                      label:
                                          translations
                                              .settings
                                              .routing
                                              .geo
                                              .geoip,
                                      child: AddressValueText(
                                        text: _orAbsent(details.geoipUrl),
                                      ),
                                    ),
                                    GlitchSettingsValueRow(
                                      label:
                                          translations
                                              .settings
                                              .routing
                                              .geo
                                              .geosite,
                                      child: AddressValueText(
                                        text: _orAbsent(details.geositeUrl),
                                      ),
                                    ),
                                  ],
                                ),
                                _ReadingStop(
                                  title:
                                      translations.settings.routing.dns.title,
                                  rows: [
                                    GlitchSettingsValueRow(
                                      label: labels.row.throughVpn,
                                      child: AddressValueText(
                                        text: _resolvers(
                                          details.throughVpnResolvers,
                                        ),
                                      ),
                                    ),
                                    GlitchSettingsValueRow(
                                      label: labels.row.bypassVpn,
                                      child: AddressValueText(
                                        text: _resolvers(
                                          details.bypassVpnResolvers,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          TvMoreBelow(scroll: _scroll),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
    );
  }

  static String _orAbsent(String? text) => text ?? _absent;

  static String _resolvers(List<String> resolvers) =>
      resolvers.isEmpty ? _absent : resolvers.join(', ');
}

const _absent = SubscriptionDetailsBody.absent;

class _Lead extends StatelessWidget {
  const _Lead({required this.details});

  final SubscriptionDetails details;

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
        GlitchSettingsValueRow(
          label: translations.addConfig.facts.servers,
          child: AddressValueText(text: '${details.serverCount}'),
        ),
      ],
    );
  }
}

/// Update and Interval: the time of the last update, the button that runs one
/// and the interval the D-pad steps through. It alone watches the home state,
/// so a provider's refresh redraws this block and not the screen.
class _Updates extends ConsumerWidget {
  const _Updates({
    required this.providerId,
    required this.details,
    required this.updateFocus,
    required this.failed,
    required this.onUpdate,
    required this.onKeyEvent,
  });

  /// K14's segment of the interval, in the page's pixels.
  static const _segmentWidth = 52.0;

  final int providerId;
  final SubscriptionDetails details;
  final FocusNode updateFocus;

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
/// to hold the block whole.
class _ReadingStop extends StatelessWidget {
  const _ReadingStop({required this.title, required this.rows});

  final String title;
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
          // The block is held clear of the fade the column ends in, and the
          // last one takes the column to its end, where the fade is gone.
          clearBelow: TvLayout.moreBelowFade * tokens.metrics.scale,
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
