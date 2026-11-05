// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_checkbox.dart';
import '../../../core/ui/glitch_expandable_card.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_select.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_tap_target.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/sources/dns_editor_text.dart';
import '../../../i18n/translations.g.dart';
import '../application/routing_notifier.dart';
import 'settings_group.dart';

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

/// The words of a stored strategy, in the engine's own spelling.
String domainStrategyLabel(Translations translations, String? stored) {
  final labels = translations.settings.dns.domainStrategy;
  return switch (_domainStrategyOf(stored)) {
    _DomainStrategy.asIs => labels.asis,
    _DomainStrategy.ipIfNonMatch => labels.ifNonMatch,
    _DomainStrategy.ipOnDemand => labels.onDemand,
  };
}

/// The setting's select; [onChanged] null draws a provider's value, which the
/// user cannot change.
class _DomainStrategySelect extends StatelessWidget {
  const _DomainStrategySelect({required this.stored, required this.onChanged});

  final String? stored;
  final ValueChanged<_DomainStrategy>? onChanged;

  @override
  Widget build(BuildContext context) {
    final labels = context.t.settings.dns.domainStrategy;

    return GlitchSelect<_DomainStrategy>(
      value: _domainStrategyOf(stored),
      options: [
        (value: _DomainStrategy.asIs, label: labels.asis),
        (value: _DomainStrategy.ipIfNonMatch, label: labels.ifNonMatch),
        (value: _DomainStrategy.ipOnDemand, label: labels.onDemand),
      ],
      onChanged: onChanged,
    );
  }
}

/// A delivered group belongs in the DNS card only when it actually carries a DNS
/// setting; one that sets nothing DNS-related is a routing-only group and stays
/// out of this card. Its resolver columns are JSON arrays, so an empty array
/// counts as a setting the provider made and is shown as such.
bool _carriesDnsSettings(RoutingGroupView group) =>
    group.group.domainStrategy != null ||
    group.group.dnsServers != null ||
    group.group.dnsDirectServers != null;

/// The body of the settings DNS card: the provider-settings gate and the user's
/// own DNS group. It sits inside [GlitchExpandableCard], which paints the
/// surface — so this is a plain column, not another bordered panel.
class DnsCardBody extends ConsumerWidget {
  const DnsCardBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final preferences = ref.watch(preferencesProvider);

    // The delivered groups are read from the same controller the routing card
    // watches; a hiccup there leaves the user's own DNS block usable, so it does
    // not gate this card — the provider groups simply wait for it to load.
    final routing = ref.watch(routingControllerProvider);
    final providerGroups = [
      for (final group in switch (routing) {
        AsyncValue(:final value?) => value.providerGroups,
        _ => const <RoutingGroupView>[],
      })
        if (_carriesDnsSettings(group)) group,
    ];
    final defaultGroup = switch (routing) {
      AsyncValue(:final value?) => value.defaultGroup?.group,
      _ => null,
    };

    return switch (preferences) {
      AsyncValue(:final error?) => StoreFailureCard(error: error),
      AsyncValue(:final value?) => _Body(
        preferences: value,
        defaultGroup: defaultGroup,
        providerGroups: providerGroups,
      ),
      _ => Padding(
        padding: EdgeInsets.all(tokens.metrics.spacingLg),
        child: const Center(child: GlitchLoader()),
      ),
    };
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.preferences,
    required this.defaultGroup,
    required this.providerGroups,
  });

  final AppPreferences preferences;
  final RuleGroup? defaultGroup;
  final List<RoutingGroupView> providerGroups;

  @override
  Widget build(BuildContext context) {
    final gap = context.tokens.metrics.spacingLg;
    final labels = context.t.settings.dns;

    final sections = <Widget>[
      _AllowProvidersRow(
        value: preferences.standardDns == StandardDns.provider,
      ),
      if (defaultGroup case final group?)
        _UserRulesGroup(
          fakeIp: preferences.fakeIp,
          groupId: group.id,
          domainStrategy: group.domainStrategy,
          dnsServers: group.dnsServers,
          dnsDirectServers: group.dnsDirectServers,
          dnsHosts: group.dnsHosts,
        ),
      if (providerGroups.isNotEmpty) ...[
        MutedLabel(labels.providerRules),
        for (final group in providerGroups) _ProviderRulesGroup(group: group),
      ],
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
              .setStandardDns(
                value ? StandardDns.automatic : StandardDns.provider,
              ),
        );
      },
    );
  }
}

/// The user's own DNS block as a collapsible, `bg`-filled card. The header
/// carries the expand gesture and the whole card lightens with it.
class _UserRulesGroup extends StatefulWidget {
  const _UserRulesGroup({
    required this.fakeIp,
    required this.groupId,
    required this.domainStrategy,
    required this.dnsServers,
    required this.dnsDirectServers,
    required this.dnsHosts,
  });

  final bool fakeIp;
  final int groupId;
  final String? domainStrategy;
  final String? dnsServers;
  final String? dnsDirectServers;
  final String? dnsHosts;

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
      calm: colors.surface,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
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
              groupId: widget.groupId,
              domainStrategy: widget.domainStrategy,
              dnsServers: widget.dnsServers,
              dnsDirectServers: widget.dnsDirectServers,
              dnsHosts: widget.dnsHosts,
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
        tokens.metrics.spacing2xs,
        tokens.metrics.spacingSm,
        tokens.metrics.spacing2xs,
      ),
      child: Row(
        children: [
          GlyphSlot(
            icon: expanded ? tokens.icons.chevronDown : tokens.icons.expand,
            size: GlitchMetrics.chevronGlyphSize,
            box: GlitchExpandableCard.trailingBox,
            color: colors.fg,
          ),
          SizedBox(width: tokens.metrics.spacingSm),
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.label.copyWith(color: colors.fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// The user group's expanded body: the FakeIp switch, the domain-strategy
/// selector, and the resolver and custom-hosts fields.
class _GroupBody extends StatelessWidget {
  const _GroupBody({
    required this.fakeIp,
    required this.groupId,
    required this.domainStrategy,
    required this.dnsServers,
    required this.dnsDirectServers,
    required this.dnsHosts,
  });

  final bool fakeIp;
  final int groupId;
  final String? domainStrategy;
  final String? dnsServers;
  final String? dnsDirectServers;
  final String? dnsHosts;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final gap = tokens.metrics.spacingLg;
    final labels = context.t.settings.dns;

    return Padding(
      padding: EdgeInsets.all(tokens.metrics.spacingSm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _EnableFakeIpRow(value: fakeIp),
          SizedBox(height: gap),
          _DomainStrategySetting(groupId: groupId, value: domainStrategy),
          SizedBox(height: gap),
          _DnsResolverField(
            key: ValueKey('dns-servers:$dnsServers'),
            groupId: groupId,
            label: labels.servers.label,
            stored: dnsServers,
            target: _DnsResolverTarget.servers,
          ),
          SizedBox(height: gap),
          _DnsResolverField(
            key: ValueKey('dns-direct-servers:$dnsDirectServers'),
            groupId: groupId,
            label: labels.directServers.label,
            stored: dnsDirectServers,
            target: _DnsResolverTarget.directServers,
          ),
          SizedBox(height: gap),
          _DnsHostsField(
            key: ValueKey('dns-hosts:$dnsHosts'),
            groupId: groupId,
            stored: dnsHosts,
          ),
        ],
      ),
    );
  }
}

/// Which resolver list a [_DnsResolverField] edits — the DNS servers or the
/// servers used only for direct domains. Both share their layout, styling and
/// commit path; only the setter differs.
enum _DnsResolverTarget { servers, directServers }

/// A resolver list editor: a label, a multi-line field with one resolver per
/// line, and the two-line format hint. Like the routing text boxes it owns its
/// text and commits on losing focus — the field has no save control — so a
/// resolver the core would refuse comes back as a toast and the text stays for
/// the user to fix. The stored form is a JSON array of strings.
class _DnsResolverField extends ConsumerStatefulWidget {
  const _DnsResolverField({
    required this.groupId,
    required this.label,
    required this.stored,
    required this.target,
    super.key,
  });

  final int groupId;
  final String label;
  final String? stored;
  final _DnsResolverTarget target;

  @override
  ConsumerState<_DnsResolverField> createState() => _DnsResolverFieldState();
}

class _DnsResolverFieldState extends ConsumerState<_DnsResolverField> {
  late final TextEditingController _controller = TextEditingController(
    text: _seed,
  );
  late final FocusNode _focus = FocusNode()..addListener(_onFocusChange);

  String get _seed => dnsResolvers(widget.stored).join(', ');

  void _onFocusChange() {
    if (!_focus.hasFocus) _commit();
  }

  Future<void> _commit() async {
    final text = _controller.text;
    if (text == _seed) return;

    final report = repositoryFailureReporter(context);
    final repository = ref.read(ruleRepositoryProvider);
    final json = encodeDnsResolvers(text);

    report(await switch (widget.target) {
      _DnsResolverTarget.servers => repository.setGroupDnsServers(
        widget.groupId,
        json,
      ),
      _DnsResolverTarget.directServers => repository.setGroupDnsDirectServers(
        widget.groupId,
        json,
      ),
    });
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.settings.dns;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: tokens.typography.label.copyWith(color: colors.fg),
        ),
        SizedBox(height: tokens.metrics.spacingSm),
        GlitchField(
          type: GlitchFieldType.config,
          controller: _controller,
          focusNode: _focus,
          messageLine: false,
          placeholder: labels.serverPlaceholder,
        ),
        SizedBox(height: tokens.metrics.spacingXs),
        Text(
          labels.serverFormats,
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
        Text(
          labels.dotNote,
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
      ],
    );
  }
}

/// The custom-hosts editor: a label over a monospace field showing the stored
/// map verbatim. It commits on losing focus, but unlike the resolver lists it
/// validates first — a value that is not a JSON object blocks the write, turns
/// the border danger and shows the reason, mirroring the rule editor's
/// invalid-blocks-write behaviour. The user's JSON is never reformatted.
class _DnsHostsField extends ConsumerStatefulWidget {
  const _DnsHostsField({
    required this.groupId,
    required this.stored,
    super.key,
  });

  /// The empty-field example: a minimal hosts map, shown muted while the field
  /// is blank. A const rather than a slang key because slang reads the `{}` as
  /// interpolation; the JSON is the same in every locale regardless.
  static const placeholder = '{\n  "example.com": ["168.0.1.23"]\n}';

  final int groupId;
  final String? stored;

  @override
  ConsumerState<_DnsHostsField> createState() => _DnsHostsFieldState();
}

class _DnsHostsFieldState extends ConsumerState<_DnsHostsField> {
  late final TextEditingController _controller = TextEditingController(
    text: _seed,
  );
  late final FocusNode _focus = FocusNode()..addListener(_onFocusChange);
  bool _invalid = false;

  String get _seed => widget.stored ?? '';

  void _onFocusChange() {
    if (!_focus.hasFocus) _commit();
  }

  Future<void> _commit() async {
    final text = _controller.text;

    if (!isValidDnsHosts(text)) {
      setState(() => _invalid = true);
      return;
    }
    setState(() => _invalid = false);
    if (text == _seed) return;

    final report = repositoryFailureReporter(context);
    report(
      await ref
          .read(ruleRepositoryProvider)
          .setGroupDnsHosts(widget.groupId, text.trim().isEmpty ? null : text),
    );
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.settings.dns;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labels.hosts.label,
          style: tokens.typography.label.copyWith(color: colors.fg),
        ),
        SizedBox(height: tokens.metrics.spacingSm),
        GlitchField(
          type: GlitchFieldType.config,
          controller: _controller,
          focusNode: _focus,
          tone: _invalid ? GlitchFieldTone.error : GlitchFieldTone.none,
          message: _invalid ? labels.hosts.invalid : null,
          placeholder: _DnsHostsField.placeholder,
        ),
      ],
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
  const _DomainStrategySetting({required this.groupId, required this.value});

  final int groupId;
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
          labels.engineNote,
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
        SizedBox(height: tokens.metrics.spacing2xs),
        Text(
          labels.label,
          style: tokens.typography.label.copyWith(color: colors.fg),
        ),
        SizedBox(height: tokens.metrics.spacingSm),
        _DomainStrategySelect(
          stored: value,
          onChanged: (strategy) async {
            final report = repositoryFailureReporter(context);
            report(
              await ref
                  .read(ruleRepositoryProvider)
                  .setGroupDomainStrategy(
                    groupId,
                    _domainStrategyValue(strategy),
                  ),
            );
          },
        ),
        SizedBox(height: tokens.metrics.spacing2xs),
        Text(
          labels.warning,
          style: tokens.typography.bodyS.copyWith(color: colors.accentYellow),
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

    return GlitchTapTarget(
      focus: GlitchSurfaceFocus.outside,
      radius: tokens.metrics.roundControl,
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
                  style: tokens.typography.rowTitle.copyWith(color: colors.fg),
                ),
                SizedBox(height: tokens.metrics.spacingXs),
                Text(
                  description,
                  style: tokens.typography.bodyS.copyWith(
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

/// A delivered provider's DNS block as a read-only, collapsible card. The header
/// carries only the expand gesture — the group's enable switch lives on the
/// routing card, which owns the same [RuleGroup] — and the whole card lightens
/// with its surface state, matching the user's own group beside it.
class _ProviderRulesGroup extends StatefulWidget {
  const _ProviderRulesGroup({required this.group});

  final RoutingGroupView group;

  @override
  State<_ProviderRulesGroup> createState() => _ProviderRulesGroupState();
}

class _ProviderRulesGroupState extends State<_ProviderRulesGroup> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final group = widget.group;
    final title = group.label ?? context.t.settings.dns.providerRule;

    return GlitchSurface(
      calm: colors.surface,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
          ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlitchSurfaceTarget(
            onTap: () => setState(() => _expanded = !_expanded),
            child: _GroupHeader(title: title, expanded: _expanded),
          ),
          if (_expanded) ...[
            Divider(height: scale, thickness: scale, color: colors.border),
            Opacity(
              opacity: SettingsGroup.bodyOpacity,
              child: _ProviderGroupBody(group: group),
            ),
          ],
        ],
      ),
    );
  }
}

/// The read-only body of a delivered group: its domain strategy and its two
/// resolver lists, each shown as a disabled field. Providers cannot set custom
/// hosts, so no hosts field appears here.
class _ProviderGroupBody extends StatelessWidget {
  const _ProviderGroupBody({required this.group});

  final RoutingGroupView group;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final gap = tokens.metrics.spacingSm;
    final labels = context.t.settings.dns;
    final ruleGroup = group.group;

    return Padding(
      padding: EdgeInsets.all(tokens.metrics.spacingXs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProviderDomainStrategy(value: ruleGroup.domainStrategy),
          SizedBox(height: gap),
          _ProviderResolverField(
            label: labels.servers.label,
            stored: ruleGroup.dnsServers,
          ),
          SizedBox(height: gap),
          _ProviderResolverField(
            label: labels.directServers.label,
            stored: ruleGroup.dnsDirectServers,
          ),
        ],
      ),
    );
  }
}

/// The delivered group's domain strategy, read-only: the same title, engine note
/// and leak warning the user's setting carries, over a disabled value box in
/// place of the live selector.
class _ProviderDomainStrategy extends StatelessWidget {
  const _ProviderDomainStrategy({required this.value});

  final String? value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.settings.dns.domainStrategy;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          labels.engineNote,
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
        SizedBox(height: tokens.metrics.spacing2xs),
        Text(
          labels.label,
          style: tokens.typography.label.copyWith(color: colors.mutedFg),
        ),
        SizedBox(height: tokens.metrics.spacingSm),
        _DomainStrategySelect(stored: value, onChanged: null),
        SizedBox(height: tokens.metrics.spacing2xs),
        Text(
          labels.warning,
          style: tokens.typography.bodyS.copyWith(color: colors.accentYellow),
        ),
      ],
    );
  }
}

/// One of a delivered group's resolver lists, read-only: a label over a disabled
/// box showing the stored resolvers comma-separated, or a muted "not set" when
/// the provider left the list empty.
class _ProviderResolverField extends StatelessWidget {
  const _ProviderResolverField({required this.label, required this.stored});

  final String label;
  final String? stored;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.settings.dns;
    final resolvers = dnsResolvers(stored);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: tokens.typography.label.copyWith(color: colors.mutedFg),
        ),
        SizedBox(height: tokens.metrics.spacingSm),
        GlitchReadOnlyField(
          text: resolvers.isEmpty ? labels.notSet : resolvers.join(', '),
        ),
      ],
    );
  }
}
