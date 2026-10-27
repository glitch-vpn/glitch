// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_select.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/subscription_details.dart';
import 'server_actions.dart';

/// Opens a subscription's details in a container of their own, without ←: a
/// drawer on the desktop, a sheet on the phone. The picker shows the same body
/// in its own container.
Future<void> showSubscriptionDetails(BuildContext context, int providerId) =>
    showGlitchPanel<void>(
      context,
      mode: context.shellMode,
      builder:
          (_) => GlitchPanelContent(
            title: context.t.subscriptionDetails.title,
            focusesField: false,
            body: SubscriptionDetailsBody(providerId: providerId),
          ),
    );

/// A subscription's details: five F19 blocks under their overlines. Where the
/// subscription's address stands is a credential, so it is masked past its host
/// until the user reveals it, and it is read from the store only then.
///
/// [showServers] leaves the Servers row out under the add stepper's step 4,
/// whose facts above already give the count.
class SubscriptionDetailsBody extends ConsumerStatefulWidget {
  const SubscriptionDetailsBody({
    required this.providerId,
    this.showServers = true,
    super.key,
  });

  /// What stands after the host of a masked address.
  static const addressMask = '********';

  /// Stands where a fact the last response did not carry would be.
  static const absent = '—';

  final int providerId;
  final bool showServers;

  @override
  ConsumerState<SubscriptionDetailsBody> createState() =>
      _SubscriptionDetailsBodyState();
}

class _SubscriptionDetailsBodyState
    extends ConsumerState<SubscriptionDetailsBody> {
  /// The address in full, held only while it is shown.
  String? _revealedAddress;

  Future<void> _toggleAddress() async {
    if (_revealedAddress != null) {
      setState(() => _revealedAddress = null);
      return;
    }
    final address = await ref
        .read(subscriptionRepositoryProvider)
        .subscriptionUrl(widget.providerId);
    if (mounted) setState(() => _revealedAddress = address);
  }

  Future<void> _copyAddress() async {
    final address = await ref
        .read(subscriptionRepositoryProvider)
        .subscriptionUrl(widget.providerId);
    await Clipboard.setData(ClipboardData(text: address));
  }

  Future<void> _setInterval(RefreshInterval interval) async {
    final report = repositoryFailureReporter(context);
    report(
      await ref
          .read(subscriptionRepositoryProvider)
          .setRefreshInterval(widget.providerId, interval),
    );
  }

  Future<void> _setFingerprint(String? fingerprint) async {
    final report = repositoryFailureReporter(context);
    report(
      await ref
          .read(configRepositoryProvider)
          .setFingerprint(widget.providerId, fingerprint),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final labels = translations.subscriptionDetails;
    final details = ref.watch(subscriptionDetailsProvider(widget.providerId));
    if (details == null) return const Center(child: GlitchLoader());

    final subscription = details.subscription;
    final updatedAt = subscription.lastSuccessAt?.toLocal();
    final refreshing = ref
        .watch(homeControllerProvider)
        .refreshing
        .contains(widget.providerId);
    final fingerprint =
        details.fingerprintChoices.contains(details.fingerprint)
            ? details.fingerprint
            : null;
    final revealed = _revealedAddress != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        _DetailsSection(
          title: labels.section.subscription,
          rows: [
            GlitchSettingsValueRow(
              label: labels.row.address,
              actions: [
                GlitchButton.icon(
                  icon:
                      revealed
                          ? tokens.icons.addressShown
                          : tokens.icons.addressMasked,
                  semanticLabel:
                      revealed
                          ? translations.accessibility.hideAddress
                          : translations.accessibility.showAddress,
                  onPressed: _toggleAddress,
                ),
                GlitchButton.icon(
                  icon: tokens.icons.copy,
                  semanticLabel: translations.accessibility.copy,
                  confirmsCopy: true,
                  onPressed: _copyAddress,
                ),
              ],
              child:
                  revealed
                      ? _ValueText(text: _revealedAddress!)
                      : _ValueText(
                        text:
                            '${subscription.subscriptionScheme}://'
                            '${subscription.subscriptionHost}/'
                            '${SubscriptionDetailsBody.addressMask}',
                        oneLine: true,
                      ),
            ),
            if (widget.showServers)
              GlitchSettingsValueRow(
                label: translations.addConfig.facts.servers,
                child: _ValueText(text: '${details.serverCount}'),
              ),
          ],
        ),
        _DetailsSection(
          title: labels.section.updates,
          rows: [
            GlitchSettingsValueRow(
              label: labels.row.updated,
              actions: [
                GlitchButton.icon(
                  icon: tokens.icons.refresh,
                  semanticLabel: translations.accessibility.update,
                  loading: refreshing,
                  onPressed:
                      () => refreshProvider(context, ref, widget.providerId),
                ),
              ],
              child: _ValueText(
                text:
                    updatedAt == null
                        ? SubscriptionDetailsBody.absent
                        : '${formatTime(updatedAt)} ${formatDate(updatedAt)}',
              ),
            ),
            GlitchSettingsValueRow(
              label: labels.row.interval,
              control: true,
              child: GlitchSegmented<RefreshInterval>(
                fill: true,
                itemWidth: 0,
                selected: subscription.refreshInterval,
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
                onSelected: _setInterval,
              ),
            ),
          ],
        ),
        _DetailsSection(
          title: labels.section.routingProfile,
          rows: [
            GlitchSettingsValueRow(
              label: labels.row.address,
              child: _ValueText(
                text:
                    details.subscription.autoroutingUrl ??
                    SubscriptionDetailsBody.absent,
              ),
            ),
            GlitchSettingsValueRow(
              label: translations.settings.routing.geo.geoip,
              child: _ValueText(
                text: details.geoipUrl ?? SubscriptionDetailsBody.absent,
              ),
            ),
            GlitchSettingsValueRow(
              label: translations.settings.routing.geo.geosite,
              child: _ValueText(
                text: details.geositeUrl ?? SubscriptionDetailsBody.absent,
              ),
            ),
          ],
        ),
        _DetailsSection(
          title: translations.settings.dns.title,
          rows: [
            GlitchSettingsValueRow(
              label: labels.row.throughVpn,
              child: _ValueText(text: _resolvers(details.throughVpnResolvers)),
            ),
            GlitchSettingsValueRow(
              label: labels.row.bypassVpn,
              child: _ValueText(text: _resolvers(details.bypassVpnResolvers)),
            ),
          ],
        ),
        _DetailsSection(
          title: labels.section.connection,
          rows: [
            GlitchSettingsValueRow(
              label: labels.row.tlsFingerprint,
              control: true,
              child: GlitchSelect<String?>(
                compact: true,
                value: fingerprint,
                options: [
                  (value: null, label: labels.fromSettings),
                  for (final name in details.fingerprintChoices)
                    (value: name, label: name),
                ],
                onChanged: _setFingerprint,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _resolvers(List<String> resolvers) =>
      resolvers.isEmpty ? SubscriptionDetailsBody.absent : resolvers.join(', ');
}

/// One section: its overline, then its rows in one F19 block.
class _DetailsSection extends StatelessWidget {
  const _DetailsSection({required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        Text(
          title.toUpperCase(),
          style: tokens.typography.overline.copyWith(
            color: tokens.colors.mutedFg,
          ),
        ),
        GlitchSettingsGroup(children: rows),
      ],
    );
  }
}

/// An address or a resolver in `code-s`, wrapping where it must and never cut,
/// or on one line with an ellipsis where it is masked.
class _ValueText extends StatelessWidget {
  const _ValueText({required this.text, this.oneLine = false});

  final String text;
  final bool oneLine;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text(
      text,
      maxLines: oneLine ? 1 : null,
      overflow: oneLine ? TextOverflow.ellipsis : TextOverflow.clip,
      style: tokens.typography.codeS.copyWith(color: tokens.colors.fg),
    );
  }
}
