// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/units.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_progress_bar.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/db/tables.dart' show GeoTagKind;
import '../../../data/geo/geo_defaults.dart';
import '../../../data/geo/geo_downloads.dart' show GeoTransfer;
import '../../../data/geo/geo_refresh_failure.dart';
import '../../../i18n/translations.g.dart';
import '../application/geo_settings_controller.dart';
import 'routing_changes.dart';

/// The Geo files row's value: «Downloading…» while either file is coming, «Not
/// downloaded yet» while either is missing, else the older of the two fetch
/// dates.
String geoFilesSummary(Translations t, GeoSettingsState state) {
  final labels = t.settings.routing.geo;
  if (state.geoip.download.coming || state.geosite.download.coming) {
    return labels.downloading;
  }
  final geoip = state.geoip.fetchedAt;
  final geosite = state.geosite.fetchedAt;
  if (geoip == null || geosite == null) return labels.never;
  final older = geoip.isBefore(geosite) ? geoip : geosite;
  return labels.updated(date: formatTimestamp(older.toLocal()));
}

/// K17: the two geo files of a routing group, in the panel its row opens, geoip
/// over geosite 24 apart. A geodat is its name with the refresh at the right,
/// the address in a field that wraps over as many lines as it needs, and a
/// status line that keeps its place while a download runs.
///
/// A group that names no address reads the default group's, else the built-in
/// one, which the field shows as its placeholder; typing replaces it and clearing
/// the field brings it back. Only the user's own default group can rewrite an
/// address.
class GeoSettingsSection extends ConsumerWidget {
  const GeoSettingsSection({
    required this.groupId,
    required this.geoipUrl,
    required this.geositeUrl,
    required this.editable,
    super.key,
  });

  final int groupId;
  final String? geoipUrl;
  final String? geositeUrl;
  final bool editable;

  GeoSettingsController _controller(WidgetRef ref) => ref.read(
    geoSettingsControllerProvider(
      groupId: groupId,
      geoipUrl: geoipUrl,
      geositeUrl: geositeUrl,
    ).notifier,
  );

  Future<void> _refresh(
    BuildContext context,
    WidgetRef ref,
    GeoTagKind kind,
  ) async {
    repositoryFailureReporter(context)(await _controller(ref).refresh(kind));
  }

  Future<void> _commit(
    BuildContext context,
    WidgetRef ref,
    GeoTagKind kind,
    String value,
  ) async {
    final report = RoutingWriteReporter(context, ref);
    report(await _controller(ref).setUrl(kind, value));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing.geo;
    final state =
        ref
            .watch(
              geoSettingsControllerProvider(
                groupId: groupId,
                geoipUrl: geoipUrl,
                geositeUrl: geositeUrl,
              ),
            )
            .value ??
        GeoSettingsState(
          geoip: _pending(geoipUrl ?? defaultGeoipUrl, geoipUrl == null),
          geosite: _pending(
            geositeUrl ?? defaultGeositeUrl,
            geositeUrl == null,
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        _Geodat(
          title: labels.geoip,
          view: state.geoip,
          onRefresh: () => _refresh(context, ref, GeoTagKind.ip),
          onCommit:
              editable
                  ? (value) => _commit(context, ref, GeoTagKind.ip, value)
                  : null,
        ),
        _Geodat(
          title: labels.geosite,
          view: state.geosite,
          onRefresh: () => _refresh(context, ref, GeoTagKind.site),
          onCommit:
              editable
                  ? (value) => _commit(context, ref, GeoTagKind.site, value)
                  : null,
        ),
      ],
    );
  }

  GeoSourceView _pending(String url, bool inherited) => GeoSourceView(
    url: url,
    inherited: inherited,
    fetchedAt: null,
    bytes: null,
    refusedTooLarge: false,
  );
}

class _Geodat extends StatelessWidget {
  const _Geodat({
    required this.title,
    required this.view,
    required this.onRefresh,
    required this.onCommit,
  });

  final String title;
  final GeoSourceView view;
  final VoidCallback onRefresh;

  /// Null where the address cannot be rewritten.
  final ValueChanged<String>? onCommit;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final download = view.download;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: tokens.typography.rowTitle.copyWith(color: colors.fg),
              ),
            ),
            GlitchButton.icon(
              icon: tokens.icons.refresh,
              semanticLabel: context.t.accessibility.update,
              loading: download.coming,
              onPressed: onRefresh,
            ),
          ],
        ),
        SizedBox(height: tokens.metrics.spacingXs),
        onCommit == null
            ? GlitchReadOnlyField(text: view.url)
            : _UrlField(
              key: ValueKey('${view.url}:${view.inherited}'),
              url: view.url,
              inherited: view.inherited,
              onCommit: onCommit!,
            ),
        SizedBox(height: tokens.metrics.spacingXs),
        // The bar's line is held in every state, so the status stays where it is
        // when a download starts and ends.
        SizedBox(
          height: GlitchProgressBar.barHeight * tokens.metrics.scale,
          child:
              download.coming
                  ? GlitchProgressBar(value: _barValue(download.transfer))
                  : null,
        ),
        SizedBox(height: tokens.metrics.spacing2xs),
        _Status(view: view),
      ],
    );
  }

  /// The bar is truthful only while bytes cross the wire against a known total:
  /// a missing `Content-Length` or the parse that follows a finished transfer
  /// has no count, so it runs indeterminate rather than freezing at the end.
  double? _barValue(GeoTransfer? transfer) {
    final total = transfer?.total;
    if (total == null || total <= 0 || transfer!.received >= total) return null;
    return transfer.received / total;
  }
}

/// The line under a geodat: «Not downloaded yet», «Updated» with the size at the
/// right, «Downloading…» with its tally, or why the last refresh failed.
class _Status extends StatelessWidget {
  const _Status({required this.view});

  final GeoSourceView view;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final t = context.t;
    final labels = t.settings.routing.geo;
    final units = t.notification.units;
    final size = view.bytes;
    final failure = view.download.failure;

    final String leading;
    String? trailing;
    var danger = false;
    if (view.download.coming) {
      final received = formatBytes(
        view.download.transfer?.received ?? 0,
        units,
      );
      final total = view.download.transfer?.total;
      leading = labels.downloading;
      trailing =
          total == null ? received : '$received / ${formatBytes(total, units)}';
    } else if (view.refusedTooLarge) {
      danger = true;
      leading = const GeoRefreshTooLarge().localized(t);
      trailing = size == null ? null : formatBytes(size, units);
    } else if (failure != null) {
      danger = true;
      leading = failure.localized(t);
    } else if (view.fetchedAt == null) {
      leading = labels.never;
    } else {
      leading = labels.updated(
        date: formatTimestamp(view.fetchedAt!.toLocal()),
      );
      trailing = size == null ? null : formatBytes(size, units);
    }

    final tone = danger ? colors.dangerFg : colors.mutedFg;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            leading,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.bodyS.copyWith(color: tone),
          ),
        ),
        if (trailing case final value?) ...[
          SizedBox(width: tokens.metrics.spacingXs),
          Text(value, style: tokens.typography.codeS.copyWith(color: tone)),
        ],
      ],
    );
  }
}

/// A group's own address. It owns its text and commits on losing focus — there
/// is no save control — so a value the core would refuse comes back as a toast
/// rather than a red field. An empty field is not an error: it is the address
/// the group reads without one, shown as the placeholder.
class _UrlField extends StatefulWidget {
  const _UrlField({
    required this.url,
    required this.inherited,
    required this.onCommit,
    super.key,
  });

  final String url;
  final bool inherited;
  final ValueChanged<String> onCommit;

  @override
  State<_UrlField> createState() => _UrlFieldState();
}

class _UrlFieldState extends State<_UrlField> {
  late final TextEditingController _controller = TextEditingController(
    text: _shown,
  );
  late final FocusNode _focus = FocusNode()..addListener(_onFocusChange);

  String get _shown => widget.inherited ? '' : widget.url;

  void _onFocusChange() {
    if (!_focus.hasFocus) _commit();
  }

  void _commit() {
    final value = _controller.text.trim();
    if (value != _shown) widget.onCommit(value);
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
    return GlitchField(
      type: GlitchFieldType.config,
      controller: _controller,
      focusNode: _focus,
      messageLine: false,
      placeholder: widget.inherited ? widget.url : null,
      keyboardType: TextInputType.url,
      // Enter leaves the field, and leaving commits: committing here as well
      // would write the address twice.
      onSubmitted: (_) => _focus.unfocus(),
    );
  }
}
