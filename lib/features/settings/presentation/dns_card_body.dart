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
import '../../../data/sources/dns_editor_text.dart';
import '../../../i18n/translations.g.dart';
import '../application/routing_notifier.dart';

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

String _domainStrategyLabel(Translations translations, String? stored) {
  final labels = translations.settings.dns.domainStrategy;
  return switch (_domainStrategyOf(stored)) {
    _DomainStrategy.asIs => labels.asis,
    _DomainStrategy.ipIfNonMatch => labels.ifNonMatch,
    _DomainStrategy.ipOnDemand => labels.onDemand,
  };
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
    final translations = context.t;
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

    return switch (preferences) {
      AsyncValue(:final error?) => RetryCard(
        title: translations.storeFailure.title,
        message: storeFailureOf(error).localized(translations),
        actionLabel: translations.storeFailure.retry,
        onRetry: () => ref.invalidate(appDatabaseProvider),
      ),
      AsyncValue(:final value?) => _Body(
        preferences: value,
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
  const _Body({required this.preferences, required this.providerGroups});

  final AppPreferences preferences;
  final List<RoutingGroupView> providerGroups;

  @override
  Widget build(BuildContext context) {
    final gap = context.tokens.metrics.spacingLg;
    final labels = context.t.settings.dns;

    final sections = <Widget>[
      _AllowProvidersRow(value: preferences.allowProviderDnsSettings),
      _UserRulesGroup(
        fakeIp: preferences.fakeIp,
        domainStrategy: preferences.domainStrategy,
        dnsServers: preferences.dnsServers,
        dnsDirectServers: preferences.dnsDirectServers,
        dnsHosts: preferences.dnsHosts,
      ),
      if (providerGroups.isNotEmpty) ...[
        _MutedLabel(labels.providerRules),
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
              .setAllowProviderDnsSettings(!value),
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
    required this.domainStrategy,
    required this.dnsServers,
    required this.dnsDirectServers,
    required this.dnsHosts,
  });

  final bool fakeIp;
  final String? domainStrategy;
  final String? dnsServers;
  final String? dnsDirectServers;
  final String? dnsHosts;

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

/// The user group's expanded body: the FakeIp switch, the domain-strategy
/// selector, and the resolver and custom-hosts fields.
class _GroupBody extends StatelessWidget {
  const _GroupBody({
    required this.fakeIp,
    required this.domainStrategy,
    required this.dnsServers,
    required this.dnsDirectServers,
    required this.dnsHosts,
  });

  final bool fakeIp;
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
          _DomainStrategySetting(value: domainStrategy),
          SizedBox(height: gap),
          _DnsResolverField(
            key: ValueKey('dns-servers:$dnsServers'),
            label: labels.servers.label,
            stored: dnsServers,
            target: _DnsResolverTarget.servers,
          ),
          SizedBox(height: gap),
          _DnsResolverField(
            key: ValueKey('dns-direct-servers:$dnsDirectServers'),
            label: labels.directServers.label,
            stored: dnsDirectServers,
            target: _DnsResolverTarget.directServers,
          ),
          SizedBox(height: gap),
          _DnsHostsField(
            key: ValueKey('dns-hosts:$dnsHosts'),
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
    required this.label,
    required this.stored,
    required this.target,
    super.key,
  });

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
    setState(() {});
    if (!_focus.hasFocus) _commit();
  }

  Future<void> _commit() async {
    final text = _controller.text;
    if (text == _seed) return;

    final report = repositoryFailureReporter(context);
    final repository = ref.read(settingsRepositoryProvider);
    final json = encodeDnsResolvers(text);

    report(
      await switch (widget.target) {
        _DnsResolverTarget.servers => repository.setDnsServers(json),
        _DnsResolverTarget.directServers => repository.setDnsDirectServers(
          json,
        ),
      },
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
          widget.label,
          style: tokens.typography.header6.copyWith(color: colors.fg),
        ),
        SizedBox(height: tokens.metrics.spacingSm),
        _DnsInputBox(
          controller: _controller,
          focusNode: _focus,
          focused: _focus.hasFocus,
          invalid: false,
          textStyle: tokens.typography.plain.copyWith(color: colors.fg),
          padding: EdgeInsets.symmetric(
            horizontal: tokens.metrics.spacingSm,
            vertical: tokens.metrics.spacingXs,
          ),
          hint: labels.serverPlaceholder,
        ),
        SizedBox(height: tokens.metrics.spacingXs),
        Text(
          labels.serverFormats,
          style: tokens.typography.plainXs.copyWith(color: colors.mutedFg),
        ),
        Text(
          labels.dotNote,
          style: tokens.typography.plainXs.copyWith(color: colors.mutedFg),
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
  const _DnsHostsField({required this.stored, super.key});

  /// The empty-field example: a minimal hosts map, shown muted while the field
  /// is blank. A const rather than a slang key because slang reads the `{}` as
  /// interpolation; the JSON is the same in every locale regardless.
  static const placeholder = '{\n  "example.com": ["168.0.1.23"]\n}';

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
    setState(() {});
    if (!_focus.hasFocus) _commit();
  }

  Future<void> _commit() async {
    final text = _controller.text;
    if (text == _seed) return;

    if (!isValidDnsHosts(text)) {
      setState(() => _invalid = true);
      return;
    }
    setState(() => _invalid = false);

    final report = repositoryFailureReporter(context);
    report(
      await ref
          .read(settingsRepositoryProvider)
          .setDnsHosts(text.trim().isEmpty ? null : text),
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
          style: tokens.typography.header6.copyWith(color: colors.fg),
        ),
        SizedBox(height: tokens.metrics.spacingSm),
        _DnsInputBox(
          controller: _controller,
          focusNode: _focus,
          focused: _focus.hasFocus,
          invalid: _invalid,
          textStyle: tokens.typography.codeXs.copyWith(color: colors.fg),
          padding: EdgeInsets.all(tokens.metrics.spacingSm),
          hint: _DnsHostsField.placeholder,
          maxLines: null,
        ),
        if (_invalid) ...[
          SizedBox(height: tokens.metrics.spacingXs),
          Text(
            labels.hosts.invalid,
            style: tokens.typography.plainXs.copyWith(color: colors.danger),
          ),
        ],
      ],
    );
  }
}

/// The `app-input` box the DNS editors share: a `bg`-filled, rounded field whose
/// border reads its state — danger when invalid, accent-blue when focused,
/// `strong-muted` at rest — drawn on the box itself so it wraps a multi-line
/// [TextField] cleanly.
class _DnsInputBox extends StatelessWidget {
  const _DnsInputBox({
    required this.controller,
    required this.focusNode,
    required this.focused,
    required this.invalid,
    required this.textStyle,
    required this.padding,
    this.hint = '',
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool focused;
  final bool invalid;
  final TextStyle textStyle;
  final EdgeInsets padding;

  /// Shown, in [textStyle] muted, while the field is empty — the design's
  /// example value inside an unfilled input.
  final String hint;

  /// `1` for the single-line resolver fields, `null` for the custom-hosts JSON
  /// which grows with its content.
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final border =
        invalid
            ? colors.danger
            : focused
            ? colors.accentBlue
            : colors.strongMuted;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(tokens.metrics.roundXs),
        border: Border.all(color: border, width: tokens.metrics.scale),
      ),
      child: Padding(
        padding: padding,
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          style: textStyle,
          cursorColor: colors.accentBlue,
          minLines: 1,
          maxLines: maxLines,
          onTapOutside: (_) => focusNode.unfocus(),
          decoration: InputDecoration.collapsed(
            hintText: hint,
            hintStyle: textStyle.copyWith(color: colors.mutedFg),
          ),
        ),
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

/// The `Providers rules` divider that heads the delivered DNS groups, in the
/// same muted tone the routing card gives its own provider section.
class _MutedLabel extends StatelessWidget {
  const _MutedLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text(
      label,
      style: tokens.typography.labelXs.copyWith(color: tokens.colors.divider),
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

  /// The design dims the read-only body to 80% against the full-opacity header,
  /// the same per-component treatment the routing provider group carries. No
  /// token names it.
  static const bodyOpacity = 0.8;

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
    final title = group.providerName ?? context.t.settings.dns.providerRule;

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
            child: _GroupHeader(title: title, expanded: _expanded),
          ),
          if (_expanded) ...[
            Divider(height: scale, thickness: scale, color: colors.border),
            Opacity(
              opacity: _ProviderRulesGroup.bodyOpacity,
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

  static const chevronSize = 8.0;

  final String? value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final translations = context.t;
    final labels = translations.settings.dns.domainStrategy;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          labels.label,
          style: tokens.typography.header6.copyWith(color: colors.mutedFg),
        ),
        SizedBox(height: tokens.metrics.spacingXs),
        Text(
          labels.engineNote,
          style: tokens.typography.plainXs.copyWith(color: colors.mutedFg),
        ),
        SizedBox(height: tokens.metrics.spacingSm),
        _ReadOnlyField(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.metrics.spacingSm,
            vertical: tokens.metrics.spacingSm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _domainStrategyLabel(translations, value),
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.labelSm.copyWith(
                    color: colors.mutedFg,
                  ),
                ),
              ),
              SizedBox(width: tokens.metrics.spacingSm),
              GlyphSlot(
                icon: tokens.icons.chevronDown,
                size: chevronSize,
                color: colors.mutedFg,
              ),
            ],
          ),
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
          style: tokens.typography.header6.copyWith(color: colors.mutedFg),
        ),
        SizedBox(height: tokens.metrics.spacingSm),
        _ReadOnlyField(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.metrics.spacingSm,
            vertical: tokens.metrics.spacingXs,
          ),
          child: Text(
            resolvers.isEmpty ? labels.notSet : resolvers.join(', '),
            style: tokens.typography.plain.copyWith(color: colors.mutedFg),
          ),
        ),
      ],
    );
  }
}

/// The disabled input the read-only DNS values share: a `border`-filled, rounded
/// box — the design's muted app-input — that paints itself and never answers a
/// tap.
class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({required this.child, required this.padding});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.border,
        borderRadius: BorderRadius.circular(tokens.metrics.roundXs),
        border: Border.all(color: colors.border, width: tokens.metrics.scale),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
