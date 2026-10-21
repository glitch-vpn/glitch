// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/units.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch/gradient_ring.dart';
import '../../../core/ui/glitch_icon_button.dart';
import '../../../core/ui/glitch_progress_bar.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/db/tables.dart' show GeoTagKind;
import '../../../data/geo/geo_defaults.dart';
import '../../../data/geo/geo_refresh_failure.dart';
import '../../../i18n/translations.g.dart';
import '../application/geo_settings_controller.dart';

/// The Geoip.dat / Geosite.dat source cards inside a routing rule group's body,
/// each the `geodat-settings` component: where its database is fetched from, its
/// size and when it last was, a download progress bar while a refresh runs, and
/// a refresh in the header. The user's own group can also rewrite the address; a
/// delivered group's addresses are read-only, but its files can still be
/// re-fetched.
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

  /// The design leaves 10 between the two cards and the same inside each card,
  /// between its rows — a gap the token set has no name for, falling between
  /// `spacing-xs` (8) and `spacing-sm` (12).
  static const gap = 10.0;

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
    final report = geoRefreshFailureReporter(context);
    report(await _controller(ref).refresh(kind));
  }

  Future<void> _commit(
    BuildContext context,
    WidgetRef ref,
    GeoTagKind kind,
    String value,
  ) async {
    final report = repositoryFailureReporter(context);
    report(await _controller(ref).setUrl(kind, value));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = context.tokens.metrics.scale;
    final labels = context.t.settings.routing.geo;
    final async = ref.watch(
      geoSettingsControllerProvider(
        groupId: groupId,
        geoipUrl: geoipUrl,
        geositeUrl: geositeUrl,
      ),
    );

    // Before the last-fetch read lands — and if it fails — the cards still draw,
    // from the addresses already known, as not-downloaded.
    final state =
        async.value ??
        GeoSettingsState(
          geoip: _pending(geoipUrl ?? defaultGeoipUrl),
          geosite: _pending(geositeUrl ?? defaultGeositeUrl),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _GeoSourceCard(
          title: labels.geoip,
          view: state.geoip,
          onRefresh: () => _refresh(context, ref, GeoTagKind.ip),
          onCommit:
              editable
                  ? (value) => _commit(context, ref, GeoTagKind.ip, value)
                  : null,
        ),
        SizedBox(height: GeoSettingsSection.gap * scale),
        _GeoSourceCard(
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

  GeoSourceView _pending(String url) => GeoSourceView(
    url: url,
    fetchedAt: null,
    bytes: null,
    refusedTooLarge: false,
    download: null,
  );
}

class _GeoSourceCard extends StatelessWidget {
  const _GeoSourceCard({
    required this.title,
    required this.view,
    required this.onRefresh,
    required this.onCommit,
  });

  /// F2's single-line `config` field.
  static const inputMinHeight = 32.0;
  static const refreshBox = 32.0;
  static const refreshGlyph = 16.0;

  final String title;
  final GeoSourceView view;
  final VoidCallback onRefresh;

  /// Null for a delivered group, whose address the user cannot rewrite.
  final ValueChanged<String>? onCommit;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final gap = SizedBox(height: GeoSettingsSection.gap * scale);
    final download = view.download;
    final refused = view.refusedTooLarge;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
        border: Border.all(
          color: refused ? colors.danger : colors.border,
          width: scale,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.metrics.spacingXs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              title: title,
              onRefresh: onRefresh,
              downloading: download != null,
            ),
            gap,
            onCommit == null
                ? _UrlDisplay(url: view.url)
                : _UrlField(
                  key: ValueKey(view.url),
                  url: view.url,
                  onCommit: onCommit!,
                ),
            if (download != null) ...[
              gap,
              GlitchProgressBar(value: _barValue(download)),
            ],
            gap,
            _FooterMeta(view: view, danger: refused),
          ],
        ),
      ),
    );
  }

  /// The bar is truthful only while bytes cross the wire against a known total:
  /// a missing `Content-Length` or the parse that follows a finished transfer
  /// has no count, so it runs indeterminate rather than freezing at the end.
  double? _barValue(GeoDownload download) {
    final total = download.total;
    if (total == null || total <= 0 || download.received >= total) return null;
    return download.received / total;
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.onRefresh,
    required this.downloading,
  });

  final String title;
  final VoidCallback onRefresh;

  /// Drives the spinning brand ring around the refresh — like the main screen's
  /// ping button while it measures. The refresh stays reachable; a second tap
  /// mid-download is dropped by the controller, not disabled here.
  final bool downloading;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.label.copyWith(color: colors.fg),
          ),
        ),
        SizedBox(width: tokens.metrics.spacingXs),
        GradientRing(
          active: downloading,
          strokeWidth: GradientRing.designStroke * scale,
          child: GlitchIconButton(
            icon: tokens.icons.refresh,
            size: _GeoSourceCard.refreshBox,
            iconSize: _GeoSourceCard.refreshGlyph,
            onPressed: onRefresh,
          ),
        ),
      ],
    );
  }
}

/// The card's bottom line: the state it derives from [GeoSourceView] rendered as
/// a status on the left and a size (or download tally) on the right — the two
/// pushed apart, so a card with no right-hand value keeps its status flush left.
class _FooterMeta extends StatelessWidget {
  const _FooterMeta({required this.view, required this.danger});

  final GeoSourceView view;

  /// The refused-for-size outcome the design's three states omit: the whole line
  /// reads in the danger tone rather than the muted one.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    final (leading, trailing) = _lines(context.t);
    final style = tokens.typography.bodyS.copyWith(
      color: danger ? colors.danger : colors.mutedFg,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(leading, overflow: TextOverflow.ellipsis, style: style),
        ),
        if (trailing != null) ...[
          SizedBox(width: tokens.metrics.spacingXs),
          Text(trailing, style: style),
        ],
      ],
    );
  }

  (String, String?) _lines(Translations translations) {
    final labels = translations.settings.routing.geo;
    final size = view.bytes;
    if (view.download case final download?) {
      final total = download.total;
      return (
        labels.downloading,
        total == null
            ? formatBytes(download.received)
            : '${formatBytes(download.received)} / ${formatBytes(total)}',
      );
    }
    if (danger) {
      return (
        const GeoRefreshTooLarge().localized(translations),
        size == null ? null : formatBytes(size),
      );
    }
    if (view.fetchedAt == null) return (labels.never, null);
    return (
      labels.updated(date: formatTimestamp(view.fetchedAt!.toLocal())),
      size == null ? null : formatBytes(size),
    );
  }
}

class _UrlDisplay extends StatelessWidget {
  const _UrlDisplay({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
        border: Border.all(color: colors.border, width: scale),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: _GeoSourceCard.inputMinHeight * scale,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.metrics.spacingSm,
            vertical: tokens.metrics.spacing2xs,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              url,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.code.copyWith(color: colors.mutedFg),
            ),
          ),
        ),
      ),
    );
  }
}

/// The user group's editable address. It owns its text and commits on losing
/// focus — the design gives the box no save control — so a value the core would
/// refuse comes back as a toast rather than a red field.
class _UrlField extends StatefulWidget {
  const _UrlField({required this.url, required this.onCommit, super.key});

  final String url;
  final ValueChanged<String> onCommit;

  @override
  State<_UrlField> createState() => _UrlFieldState();
}

class _UrlFieldState extends State<_UrlField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.url,
  );
  late final FocusNode _focus = FocusNode()..addListener(_onFocusChange);

  void _onFocusChange() {
    if (!_focus.hasFocus) _commit();
  }

  void _commit() {
    final value = _controller.text.trim();
    if (value != widget.url) widget.onCommit(value);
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
    final scale = tokens.metrics.scale;

    OutlineInputBorder side(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
      borderSide: BorderSide(color: color, width: scale),
    );

    return TextField(
      controller: _controller,
      focusNode: _focus,
      style: tokens.typography.code.copyWith(color: colors.mutedFg),
      cursorColor: colors.accentBlue,
      maxLines: 1,
      keyboardType: TextInputType.url,
      onSubmitted: (_) => _commit(),
      onTapOutside: (_) => _focus.unfocus(),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: colors.bg,
        constraints: BoxConstraints(
          minHeight: _GeoSourceCard.inputMinHeight * scale,
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: tokens.metrics.spacingSm,
          vertical: tokens.metrics.spacing2xs,
        ),
        border: side(colors.border),
        enabledBorder: side(colors.border),
        focusedBorder: side(colors.accentBlue),
      ),
    );
  }
}
