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
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/sources/incoming_link.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/subscription_details.dart';
import 'address_rows.dart';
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        DetailsSection(
          title: labels.section.subscription,
          rows: [
            SubscriptionAddressRow(
              label: labels.row.address,
              maskedText: maskedSubscriptionAddress(
                scheme: subscription.subscriptionScheme,
                host: subscription.subscriptionHost,
                port: subscription.subscriptionPort,
              ),
              revealedText: _revealedAddress,
              onToggle: _toggleAddress,
              onCopy: _copyAddress,
            ),
            if (widget.showServers)
              GlitchSettingsValueRow(
                label: translations.addConfig.facts.servers,
                child: AddressValueText(text: '${details.serverCount}'),
              ),
          ],
        ),
        DetailsSection(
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
              child: AddressValueText(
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
        DetailsSection(
          title: labels.section.routingProfile,
          rows: [
            GlitchSettingsValueRow(
              label: labels.row.address,
              child: AddressValueText(
                text:
                    details.subscription.autoroutingUrl ??
                    SubscriptionDetailsBody.absent,
              ),
            ),
            GlitchSettingsValueRow(
              label: translations.settings.routing.geo.geoip,
              child: AddressValueText(
                text: details.geoipUrl ?? SubscriptionDetailsBody.absent,
              ),
            ),
            GlitchSettingsValueRow(
              label: translations.settings.routing.geo.geosite,
              child: AddressValueText(
                text: details.geositeUrl ?? SubscriptionDetailsBody.absent,
              ),
            ),
          ],
        ),
        DetailsSection(
          title: translations.settings.dns.title,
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
        DetailsSection(
          title: labels.section.connection,
          rows: [
            TlsFingerprintRow(
              value: fingerprint,
              names: details.fingerprintChoices,
              onChanged: _setFingerprint,
            ),
          ],
        ),
      ],
    );
  }

  String _resolvers(List<String> resolvers) =>
      resolvers.isEmpty ? SubscriptionDetailsBody.absent : resolvers.join(', ');
}
