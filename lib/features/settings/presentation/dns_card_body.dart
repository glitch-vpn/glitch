// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_checkbox.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_select.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/retry_card.dart';
import '../../../core/ui/surface_stroke.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../i18n/translations.g.dart';

/// The three domain-strategy choices the design offers. The stored preference is
/// the xray-core name — `null` for the default — while the labels stay the
/// engine's own spelling, so the enum bridges the two.
enum _DomainStrategy { asIs, ipIfNonMatch, ipOnDemand }

String? _domainStrategyValue(_DomainStrategy strategy) => switch (strategy) {
  _DomainStrategy.asIs => null,
  _DomainStrategy.ipIfNonMatch => 'ipifnonmatch',
  _DomainStrategy.ipOnDemand => 'ipondemand',
};

_DomainStrategy _domainStrategyOf(String? stored) => switch (stored) {
  'ipifnonmatch' => _DomainStrategy.ipIfNonMatch,
  'ipondemand' => _DomainStrategy.ipOnDemand,
  _ => _DomainStrategy.asIs,
};

/// The body of the settings DNS card: the provider-settings gate and the user's
/// own DNS group. It sits inside [GlitchExpandableCard], which paints the
/// surface — so this is a plain column, not another bordered panel.
class DnsCardBody extends ConsumerWidget {
  const DnsCardBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final preferences = ref.watch(preferencesProvider);

    return switch (preferences) {
      AsyncValue(:final error?) => RetryCard(
        title: translations.storeFailure.title,
        message: storeFailureOf(error).localized(translations),
        actionLabel: translations.storeFailure.retry,
        onRetry: () => ref.invalidate(appDatabaseProvider),
      ),
      AsyncValue(:final value?) => _Body(preferences: value),
      _ => Padding(
        padding: EdgeInsets.all(tokens.metrics.spacingLg),
        child: const Center(child: GlitchLoader()),
      ),
    };
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.preferences});

  final AppPreferences preferences;

  @override
  Widget build(BuildContext context) {
    final gap = context.tokens.metrics.spacingLg;

    final sections = <Widget>[
      _AllowProvidersRow(value: preferences.allowProviderDnsSettings),
      _UserRulesGroup(
        fakeIp: preferences.fakeIp,
        domainStrategy: preferences.domainStrategy,
      ),
      // Seam: the provider DNS group renders here as a read-only, toggleable
      // card once provider-delivered DNS is parsed.
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, section) in sections.indexed) ...[
          if (index > 0) SizedBox(height: gap),
          section,
        ],
      ],
    );
  }
}

/// Whether a provider's DNS settings override the user's. The whole row is the
/// tap target; the checkbox only draws the value — the design's
/// `dns-property-with-checkbox` (2730:25931).
class _AllowProvidersRow extends ConsumerWidget {
  const _AllowProvidersRow({required this.value});

  final bool value;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = context.t.settings.dns.allowProviders;

    return _CheckboxRow(
      title: labels.title,
      description: labels.description,
      value: value,
      onTap: () async {
        final report = repositoryFailureReporter(context);
        report(
          await ref
              .read(settingsRepositoryProvider)
              .setAllowProviderDnsSettings(!value),
        );
      },
    );
  }
}

/// The user's own DNS block as a collapsible, `bg`-filled card. The header
/// carries the expand gesture and the whole card lightens with it.
class _UserRulesGroup extends StatefulWidget {
  const _UserRulesGroup({required this.fakeIp, required this.domainStrategy});

  final bool fakeIp;
  final String? domainStrategy;

  static const chevronSize = 12.0;
  static const headerControlBox = 40.0;
  static const headerPadV = 4.0;

  @override
  State<_UserRulesGroup> createState() => _UserRulesGroupState();
}

class _UserRulesGroupState extends State<_UserRulesGroup> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return GlitchSurface(
      calm: colors.bg,
      decoration:
          (fill, surfaceState) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundSm),
            border: Border.all(
              color: surfaceStroke(colors, surfaceState),
              width: scale,
            ),
          ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlitchSurfaceTarget(
            onTap: () => setState(() => _expanded = !_expanded),
            child: _GroupHeader(
              title: context.t.settings.dns.userRules,
              expanded: _expanded,
            ),
          ),
          if (_expanded) ...[
            Divider(height: scale, thickness: scale, color: colors.border),
            _GroupBody(
              fakeIp: widget.fakeIp,
              domainStrategy: widget.domainStrategy,
            ),
          ],
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.title, required this.expanded});

  final String title;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.metrics.spacingXs,
        _UserRulesGroup.headerPadV * tokens.metrics.scale,
        tokens.metrics.spacingSm,
        _UserRulesGroup.headerPadV * tokens.metrics.scale,
      ),
      child: Row(
        children: [
          GlyphSlot(
            icon: expanded ? tokens.icons.chevronDown : tokens.icons.expand,
            size: _UserRulesGroup.chevronSize,
            box: _UserRulesGroup.headerControlBox,
            color: colors.fg,
          ),
          SizedBox(width: tokens.metrics.spacingSm),
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.header6.copyWith(color: colors.fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// The user group's expanded body: the FakeIp switch and the domain-strategy
/// selector, with the import/export seam above and the servers-and-hosts seams
/// below.
class _GroupBody extends StatelessWidget {
  const _GroupBody({required this.fakeIp, required this.domainStrategy});

  final bool fakeIp;
  final String? domainStrategy;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final gap = tokens.metrics.spacingLg;

    return Padding(
      padding: EdgeInsets.all(tokens.metrics.spacingSm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Seam: import/export of the user's DNS block lands here.
          _EnableFakeIpRow(value: fakeIp),
          SizedBox(height: gap),
          _DomainStrategySetting(value: domainStrategy),
          // Seam: the DNS servers, direct-only servers and custom hosts follow.
        ],
      ),
    );
  }
}

class _EnableFakeIpRow extends ConsumerWidget {
  const _EnableFakeIpRow({required this.value});

  final bool value;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = context.t.settings.dns.fakeIp;

    return _CheckboxRow(
      title: labels.title,
      description: labels.description,
      value: value,
      onTap: () async {
        final report = repositoryFailureReporter(context);
        report(await ref.read(settingsRepositoryProvider).setFakeIp(!value));
      },
    );
  }
}

/// The domain-strategy setting: a title, the xray-only note, the [GlitchSelect]
/// over the three strategies, and the leak warning the two ip strategies carry.
class _DomainStrategySetting extends ConsumerWidget {
  const _DomainStrategySetting({required this.value});

  final String? value;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.settings.dns.domainStrategy;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labels.label,
          style: tokens.typography.header6.copyWith(color: colors.fg),
        ),
        SizedBox(height: tokens.metrics.spacingXs),
        Text(
          labels.engineNote,
          style: tokens.typography.plainXs.copyWith(color: colors.mutedFg),
        ),
        SizedBox(height: tokens.metrics.spacingSm),
        GlitchSelect<_DomainStrategy>(
          value: _domainStrategyOf(value),
          options: [
            (value: _DomainStrategy.asIs, label: labels.asis),
            (value: _DomainStrategy.ipIfNonMatch, label: labels.ifNonMatch),
            (value: _DomainStrategy.ipOnDemand, label: labels.onDemand),
          ],
          onChanged: (strategy) async {
            final report = repositoryFailureReporter(context);
            report(
              await ref
                  .read(settingsRepositoryProvider)
                  .setDomainStrategy(_domainStrategyValue(strategy)),
            );
          },
        ),
        SizedBox(height: tokens.metrics.spacingXs),
        Text(
          labels.warning,
          style: tokens.typography.plainXs.copyWith(color: colors.accentYellow),
        ),
      ],
    );
  }
}

/// A row that pairs a title and description with a [GlitchCheckbox], the whole
/// row the tap target.
class _CheckboxRow extends StatelessWidget {
  const _CheckboxRow({
    required this.title,
    required this.description,
    required this.value,
    required this.onTap,
  });

  final String title;
  final String description;
  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: tokens.typography.header6.copyWith(color: colors.fg),
                ),
                SizedBox(height: tokens.metrics.spacingXs),
                Text(
                  description,
                  style: tokens.typography.plainXs.copyWith(
                    color: colors.mutedFg,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: tokens.metrics.spacingSm),
          GlitchCheckbox(value: value),
        ],
      ),
    );
  }
}
