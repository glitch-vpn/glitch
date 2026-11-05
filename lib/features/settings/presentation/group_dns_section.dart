// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../data/data_providers.dart';
import '../../../data/sources/dns_editor_text.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../i18n/translations.g.dart';
import '../application/routing_notifier.dart';
import '../application/standard_routing.dart' show dnsServersRead;
import 'routing_changes.dart';

/// The domain strategies the section offers; the stored form is the xray name,
/// null for the default.
enum _Strategy { asIs, ipIfNonMatch, ipOnDemand }

String? _storedStrategy(_Strategy strategy) => switch (strategy) {
  _Strategy.asIs => null,
  _Strategy.ipIfNonMatch => 'ipifnonmatch',
  _Strategy.ipOnDemand => 'ipondemand',
};

_Strategy _strategyOf(String? stored) => switch (stored) {
  'ipifnonmatch' => _Strategy.ipIfNonMatch,
  'ipondemand' => _Strategy.ipOnDemand,
  _ => _Strategy.asIs,
};

/// K19: a routing group's DNS, as the rows that open under its DNS row — the
/// servers through the VPN and bypassing it, the domain strategy, and, in the
/// default group only, the user's own records. A provider's DNS is edited like
/// its rules; a subscription update returns what the provider set.
class GroupDnsSection extends ConsumerWidget {
  const GroupDnsSection({required this.group, super.key});

  final RoutingGroupView group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing;
    final stored = group.group;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        _ResolverField(
          key: ValueKey('servers:${group.id}:${stored.dnsServers}'),
          groupId: group.id,
          label: labels.dns.servers,
          stored: stored.dnsServers,
          directServers: false,
        ),
        _ResolverField(
          key: ValueKey('direct:${group.id}:${stored.dnsDirectServers}'),
          groupId: group.id,
          label: labels.dns.directServers,
          stored: stored.dnsDirectServers,
          directServers: true,
        ),
        _StrategyRow(groupId: group.id, stored: stored.domainStrategy),
        if (group.isDefault)
          _RecordsEditor(
            key: ValueKey('hosts:${stored.dnsHosts}'),
            groupId: group.id,
            stored: stored.dnsHosts,
          ),
      ],
    );
  }
}

/// A row of K19: the label in a 240 column and the control beside it on the
/// desktop, the label over the control on the phone.
class _FieldRow extends StatelessWidget {
  const _FieldRow({required this.label, required this.child});

  static const labelColumn = 240.0;

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Text(
      label,
      style: tokens.typography.rowTitle.copyWith(color: tokens.colors.fg),
    );

    if (!context.shellMode.isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.metrics.spacingXs,
        children: [text, child],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: labelColumn * tokens.metrics.scale,
          height: GlitchField.regularHeight * tokens.metrics.scale,
          child: Align(alignment: Alignment.centerLeft, child: text),
        ),
        Expanded(child: child),
      ],
    );
  }
}

/// One resolver list, one server per line or comma. It commits on losing focus;
/// a list the store refuses comes back as a toast and the text stays.
class _ResolverField extends ConsumerStatefulWidget {
  const _ResolverField({
    required this.groupId,
    required this.label,
    required this.stored,
    required this.directServers,
    super.key,
  });

  final int groupId;
  final String label;
  final String? stored;
  final bool directServers;

  @override
  ConsumerState<_ResolverField> createState() => _ResolverFieldState();
}

class _ResolverFieldState extends ConsumerState<_ResolverField> {
  late final _controller = TextEditingController(text: _seed);
  late final _focus = FocusNode()..addListener(_onFocus);

  bool _invalid = false;

  String get _seed => dnsResolvers(widget.stored).join(', ');

  void _onFocus() {
    if (!_focus.hasFocus) _commit();
  }

  /// A resolver that does not read is not stored; the text stays for the user
  /// to fix.
  Future<void> _commit() async {
    final reads = dnsServersRead(_controller.text);
    if (_invalid == reads) setState(() => _invalid = !reads);
    if (!reads) return;
    if (_controller.text == _seed) return;
    final report = repositoryFailureReporter(context);
    final repository = ref.read(ruleRepositoryProvider);
    final json = encodeDnsResolvers(_controller.text);
    report(
      await (widget.directServers
          ? repository.setGroupDnsDirectServers(widget.groupId, json)
          : repository.setGroupDnsServers(widget.groupId, json)),
    );
    if (mounted) announceRoutingChange(context, ref);
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.settings;

    return _FieldRow(
      label: widget.label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.metrics.spacing2xs,
        children: [
          GlitchField(
            type: GlitchFieldType.config,
            controller: _controller,
            focusNode: _focus,
            minLines: 1,
            placeholder: labels.dns.serverPlaceholder,
            tone: _invalid ? GlitchFieldTone.error : GlitchFieldTone.none,
            message:
                _invalid
                    ? labels.routing.invalid.dnsServer
                    : labels.dns.serverFormats,
            onChanged: (_) {
              if (_invalid && dnsServersRead(_controller.text)) {
                setState(() => _invalid = false);
              }
            },
          ),
          Text(
            labels.routing.dns.dotNote,
            style: tokens.typography.bodyS.copyWith(
              color: tokens.colors.mutedFg,
            ),
          ),
        ],
      ),
    );
  }
}

class _StrategyRow extends ConsumerWidget {
  const _StrategyRow({required this.groupId, required this.stored});

  final int groupId;
  final String? stored;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.settings.routing.domainStrategy;
    final mode = ref.watch(preferencesProvider).value?.engineMode;
    final xrayOnly = engineFor(mode ?? EngineMode.auto) == VpnEngine.mihomo;
    final current = _strategyOf(stored);

    Future<void> choose(_Strategy strategy) async {
      final report = repositoryFailureReporter(context);
      report(
        await ref
            .read(ruleRepositoryProvider)
            .setGroupDomainStrategy(groupId, _storedStrategy(strategy)),
      );
      if (context.mounted) announceRoutingChange(context, ref);
    }

    return _FieldRow(
      label: labels.label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.metrics.spacing2xs,
        children: [
          GlitchSegmented<_Strategy>(
            code: true,
            plate: !context.shellMode.isDesktop,
            fill: !context.shellMode.isDesktop,
            height: GlitchField.regularHeight,
            enabled: !xrayOnly,
            selected: current,
            onSelected: choose,
            options: [
              GlitchSegment(value: _Strategy.asIs, label: labels.asis),
              GlitchSegment(
                value: _Strategy.ipIfNonMatch,
                label: labels.ifNonMatch,
              ),
              GlitchSegment(
                value: _Strategy.ipOnDemand,
                label: labels.onDemand,
              ),
            ],
          ),
          Text(
            labels.engineNote,
            style: tokens.typography.bodyS.copyWith(
              color: xrayOnly ? colors.accentYellow : colors.mutedFg,
            ),
          ),
          if (current != _Strategy.asIs)
            Text(
              labels.warning,
              style: tokens.typography.bodyS.copyWith(
                color: colors.accentYellow,
              ),
            ),
        ],
      ),
    );
  }
}

/// The default group's own records: a domain and the addresses it resolves to,
/// one record per pair of fields. A record is written when a field loses focus.
class _RecordsEditor extends ConsumerStatefulWidget {
  const _RecordsEditor({
    required this.groupId,
    required this.stored,
    super.key,
  });

  final int groupId;
  final String? stored;

  @override
  ConsumerState<_RecordsEditor> createState() => _RecordsEditorState();
}

class _Record {
  _Record(String domain, String addresses)
    : domain = TextEditingController(text: domain),
      addresses = TextEditingController(text: addresses);

  final TextEditingController domain;
  final TextEditingController addresses;

  /// Set once the user has left a field of the record, so a half-typed value
  /// is not flagged while it is being typed.
  bool judged = false;

  List<String> get addressEntries => [
    for (final line in addresses.text.split(RegExp(r'[\n,]')))
      if (line.trim().isNotEmpty) line.trim(),
  ];

  bool get domainReads {
    final text = domain.text.trim();
    return text.isEmpty || !RegExp(r'[\s/]').hasMatch(text);
  }

  bool get addressesRead =>
      addressEntries.every((entry) => InternetAddress.tryParse(entry) != null);

  bool get reads => domainReads && addressesRead;

  void dispose() {
    domain.dispose();
    addresses.dispose();
  }
}

class _RecordsEditorState extends ConsumerState<_RecordsEditor> {
  late final List<_Record> _records = _read(widget.stored);
  bool _editing = false;

  static List<_Record> _read(String? stored) {
    if (stored == null || stored.trim().isEmpty) return [];
    try {
      final decoded = jsonDecode(stored);
      if (decoded is! Map) return [];
      return [
        for (final entry in decoded.entries)
          _Record(
            '${entry.key}',
            entry.value is List
                ? (entry.value as List).join('\n')
                : '${entry.value}',
          ),
      ];
    } on FormatException {
      return [];
    }
  }

  String? _json() {
    final map = <String, List<String>>{};
    for (final record in _records) {
      final domain = record.domain.text.trim();
      final addresses = record.addressEntries;
      if (domain.isEmpty || addresses.isEmpty || !record.reads) continue;
      map[domain] = addresses;
    }
    return map.isEmpty ? null : jsonEncode(map);
  }

  Future<void> _commit() async {
    setState(() {
      for (final record in _records) {
        record.judged = true;
      }
    });
    final json = _json();
    if (json == widget.stored) return;
    final report = repositoryFailureReporter(context);
    report(
      await ref
          .read(ruleRepositoryProvider)
          .setGroupDnsHosts(widget.groupId, json),
    );
    if (mounted) announceRoutingChange(context, ref);
  }

  Future<void> _remove(_Record record) async {
    setState(() => _records.remove(record));
    record.dispose();
    await _commit();
  }

  @override
  void dispose() {
    for (final record in _records) {
      record.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.settings.routing;
    final desktop = context.shellMode.isDesktop;

    Widget removeButton(_Record record) =>
        desktop
            ? GlitchButton.icon(
              icon: tokens.icons.delete,
              semanticLabel: labels.dns.hosts.removed,
              dense: true,
              onPressed: () => _remove(record),
            )
            : GlitchButton.icon(
              icon: tokens.icons.close,
              semanticLabel: labels.dns.hosts.removed,
              dense: true,
              glyphSize: 12,
              onPressed: () => _remove(record),
            );

    final records = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        for (final record in _records)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: tokens.metrics.spacingXs,
                children: [
                  Expanded(
                    child: Focus(
                      onFocusChange: (focused) {
                        if (!focused) _commit();
                      },
                      child: GlitchField(
                        type: GlitchFieldType.config,
                        controller: record.domain,
                        minLines: 1,
                        placeholder: 'example.com',
                        tone:
                            record.judged && !record.domainReads
                                ? GlitchFieldTone.error
                                : GlitchFieldTone.none,
                        message:
                            record.judged && !record.domainReads
                                ? labels.invalid.domain
                                : null,
                      ),
                    ),
                  ),
                  if (desktop || _editing)
                    SizedBox(
                      height: GlitchField.regularHeight * tokens.metrics.scale,
                      child: Center(child: removeButton(record)),
                    ),
                ],
              ),
              Focus(
                onFocusChange: (focused) {
                  if (!focused) _commit();
                },
                child: GlitchField(
                  type: GlitchFieldType.config,
                  controller: record.addresses,
                  minLines: 1,
                  placeholder: '168.0.1.23',
                  tone:
                      record.judged && !record.addressesRead
                          ? GlitchFieldTone.error
                          : GlitchFieldTone.none,
                  message:
                      record.judged && !record.addressesRead
                          ? labels.invalid.ipAddress
                          : null,
                ),
              ),
            ],
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: GlitchButton.secondary(
            label: labels.dns.hosts.add,
            icon: tokens.icons.add,
            size: GlitchButtonSize.compact,
            onPressed: () => setState(() => _records.add(_Record('', ''))),
          ),
        ),
      ],
    );

    return _FieldRow(
      label: labels.dns.hosts.title,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: colors.fg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!desktop && _records.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: GlitchButton.secondary(
                  label:
                      _editing ? context.t.common.done : context.t.common.edit,
                  size: GlitchButtonSize.compact,
                  onPressed: () => setState(() => _editing = !_editing),
                ),
              ),
            records,
          ],
        ),
      ),
    );
  }
}
