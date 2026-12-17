// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_table_head_label.dart';
import '../../../core/ui/badges/ping_badge.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_button_loader.dart';
import '../../../core/ui/time_left.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../data/vpn/diagnostics.dart';
import '../../../i18n/translations.g.dart';

/// K27's rows and columns, in the design's pixels.
class DiagnosticsRunLayout {
  const DiagnosticsRunLayout._();

  static const rowHeight = 32.0;
  static const headHeight = 24.0;
  static const pingWidth = 56.0;
  static const connectWidth = 72.0;
  static const checksWidth = 56.0;

  /// A state that is not a result takes the three columns, gaps included.
  static double stateSpan(GlitchMetrics metrics) =>
      (pingWidth + connectWidth + checksWidth) * metrics.scale +
      metrics.spacingSm * 2;

  /// The phone's sheet shows this many rows and scrolls the rest
  /// (`PHONE_RUN_ROWS`).
  static const phoneRows = 14;
}

/// K27's progress line: «12 of 30 servers» in body-s `muted-fg`, and at the
/// line's right end [timeLeft] as K24 writes it, once the run has an estimate.
/// The step indicator above it is the only bar. Where the two do not fit one
/// line, 12 apart, the time goes under the count at the left.
class DiagnosticsProgressLine extends StatelessWidget {
  const DiagnosticsProgressLine({
    required this.finished,
    required this.total,
    this.timeLeft,
    super.key,
  });

  final int finished;
  final int total;
  final Duration? timeLeft;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final left = timeLeft;
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: tokens.metrics.spacingSm,
        children: [
          Text(
            context.t.diagnostics.progress(n: total, done: finished),
            style: tokens.typography.bodyS.copyWith(
              color: tokens.colors.mutedFg,
            ),
          ),
          if (left != null) TimeLeft(left: left),
        ],
      ),
    );
  }
}

/// K27's head over the rows: 24, overline `muted-fg`, a `border` line under it,
/// the rows' padding and columns.
class DiagnosticsListHead extends StatelessWidget {
  const DiagnosticsListHead({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final t = context.t;
    Widget column(String label, double width) => SizedBox(
      width: width * scale,
      child: GlitchTableHeadLabel(
        label,
        softWrap: false,
        textAlign: TextAlign.right,
        overflow: TextOverflow.clip,
      ),
    );

    return Container(
      height: DiagnosticsRunLayout.headHeight * scale,
      padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: tokens.colors.border, width: scale),
        ),
      ),
      child: Row(
        spacing: metrics.spacingSm,
        children: [
          Expanded(
            child: GlitchTableHeadLabel(
              t.serverSelection.table.server,
              softWrap: false,
            ),
          ),
          column(t.serverSelection.table.ping, DiagnosticsRunLayout.pingWidth),
          column(t.diagnostics.connect, DiagnosticsRunLayout.connectWidth),
          column(t.diagnostics.checks, DiagnosticsRunLayout.checksWidth),
        ],
      ),
    );
  }
}

/// One server of the run: 32, padding 0 12, no ring or fill, the flag 16 and the
/// name in body, then the state. Waiting reads «Waiting», checking is the F1
/// loader, an answer is the ping, the connect time and the checks passed in
/// their columns, a failure is the reason in a few words in `danger`.
class DiagnosticServerRow extends StatelessWidget {
  const DiagnosticServerRow({
    required this.check,
    this.lifted = false,
    super.key,
  });

  final ServerCheck check;

  /// The remote's focus, which takes the `surface2` fill.
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final t = context.t;
    final server = check.server;

    Widget cell(double width, Widget child) => SizedBox(
      width: width * scale,
      child: Align(alignment: Alignment.centerRight, child: child),
    );

    Widget span(Widget child) => SizedBox(
      width: DiagnosticsRunLayout.stateSpan(metrics),
      child: Align(alignment: Alignment.centerRight, child: child),
    );

    final Widget state = switch (check) {
      ServerWaiting() => span(
        Text(
          t.diagnostics.waiting,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
      ),
      ServerChecking() => span(const GlitchButtonLoader()),
      ServerFailed(:final failure) => span(
        Text(
          diagnosticFailureText(failure.kind, t),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: tokens.typography.bodyS.copyWith(color: colors.dangerFg),
        ),
      ),
      ServerAnswered(
        :final pingMilliseconds,
        :final connectMilliseconds,
        :final checks,
      ) =>
        Row(
          spacing: metrics.spacingSm,
          children: [
            cell(
              DiagnosticsRunLayout.pingWidth,
              PingBadge(milliseconds: pingMilliseconds),
            ),
            cell(
              DiagnosticsRunLayout.connectWidth,
              _Milliseconds(milliseconds: connectMilliseconds),
            ),
            cell(
              DiagnosticsRunLayout.checksWidth,
              _ChecksPassed(
                passed: checks.where((result) => result.passed).length,
                total: checks.length,
              ),
            ),
          ],
        ),
    };

    return SizedBox(
      height: DiagnosticsRunLayout.rowHeight * scale,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: lifted ? colors.surface2 : null,
          borderRadius: BorderRadius.circular(metrics.roundCard),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
          child: Row(
            spacing: metrics.spacingSm,
            children: [
              Expanded(
                child: Row(
                  spacing: metrics.spacingXs,
                  children: [
                    CountryFlag.row(countryCode: server.countryCode),
                    Expanded(
                      child: Text(
                        displayedText(server.name),
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.body.copyWith(
                          color: colors.fg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              state,
            ],
          ),
        ),
      ),
    );
  }
}

class _Milliseconds extends StatelessWidget {
  const _Milliseconds({required this.milliseconds});

  final int milliseconds;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Text.rich(
      maxLines: 1,
      softWrap: false,
      TextSpan(
        style: tokens.typography.codeS.copyWith(color: tokens.colors.fg),
        children: [
          TextSpan(text: '$milliseconds'),
          TextSpan(
            text: context.t.ping.unit,
            style: TextStyle(color: tokens.colors.mutedFg),
          ),
        ],
      ),
    );
  }
}

class _ChecksPassed extends StatelessWidget {
  const _ChecksPassed({required this.passed, required this.total});

  final int passed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Text(
      '$passed/$total',
      maxLines: 1,
      softWrap: false,
      style: tokens.typography.codeS.copyWith(
        color:
            passed == total
                ? tokens.colors.accentGreenFg
                : tokens.colors.warningFg,
      ),
    );
  }
}

/// The head and the servers' rows, scrolling by themselves while the progress
/// line above stays. [visibleRows] fixes the list's height to that many rows
/// (the phone's run step); without it the list takes the height its column
/// gives and shows a whole number of rows, so both cuts fall between rows. The
/// row being checked stays in view with two rows after it. [rowBuilder] draws
/// each row in place of the plain one, and the list keeps [bottomInset] free
/// under the last row for a fade it ends in.
class DiagnosticsServerList extends StatefulWidget {
  const DiagnosticsServerList({
    required this.servers,
    this.visibleRows,
    this.rowBuilder,
    this.bottomInset = 0,
    super.key,
  });

  final List<ServerCheck> servers;
  final int? visibleRows;
  final Widget Function(BuildContext context, ServerCheck check)? rowBuilder;
  final double bottomInset;

  @override
  State<DiagnosticsServerList> createState() => _DiagnosticsServerListState();
}

class _DiagnosticsServerListState extends State<DiagnosticsServerList> {
  /// The rows kept in view after the one being checked.
  static const _rowsAfterChecking = 2;

  final _scroll = ScrollController();
  double _viewport = 0;

  /// The plain row of each server state, by identity: a step of the run that
  /// changed one server hands the list the same widget for every other, which
  /// the framework does not build again.
  var _plainRows = Map<ServerCheck, Widget>.identity();

  @override
  void initState() {
    super.initState();
    // A list that mounts mid-run shows the row being checked from its first
    // frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _followChecking());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(DiagnosticsServerList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final kept = Map<ServerCheck, Widget>.identity();
    for (final check in widget.servers) {
      final row = _plainRows[check];
      if (row != null) kept[check] = row;
    }
    _plainRows = kept;
    WidgetsBinding.instance.addPostFrameCallback((_) => _followChecking());
  }

  void _followChecking() {
    if (!mounted || !_scroll.hasClients) return;
    final checking = widget.servers.indexWhere(
      (check) => check is ServerChecking,
    );
    if (checking < 0) return;
    final row = DiagnosticsRunLayout.rowHeight * context.tokens.metrics.scale;
    final wanted = (checking + 1 + _rowsAfterChecking) * row - _viewport;
    final offset = math.max(0.0, (wanted / row).ceil() * row);
    _scroll.jumpTo(math.min(offset, _scroll.position.maxScrollExtent));
  }

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final row = DiagnosticsRunLayout.rowHeight * metrics.scale;

    Widget rows(double height) {
      _viewport = height;
      // The list scrolls by itself: its position is not the panel's, so the
      // panel's own «more below» fade must not hear it.
      return SizedBox(
        height: height,
        child: NotificationListener<ScrollMetricsNotification>(
          onNotification: (_) => true,
          child: NotificationListener<ScrollNotification>(
            onNotification: (_) => true,
            child: ListView.builder(
              controller: _scroll,
              padding: EdgeInsets.only(bottom: widget.bottomInset),
              itemExtent: row,
              itemCount: widget.servers.length,
              itemBuilder: (context, index) {
                final check = widget.servers[index];
                return widget.rowBuilder?.call(context, check) ??
                    _plainRows.putIfAbsent(
                      check,
                      () => DiagnosticServerRow(check: check),
                    );
              },
            ),
          ),
        ),
      );
    }

    final fixed = widget.visibleRows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: fixed == null ? MainAxisSize.max : MainAxisSize.min,
      children: [
        const DiagnosticsListHead(),
        if (fixed != null)
          rows(fixed * row)
        else
          Expanded(
            child: LayoutBuilder(
              builder:
                  (context, constraints) => Align(
                    alignment: Alignment.topCenter,
                    child: rows(
                      math.max(
                        row,
                        (constraints.maxHeight / row).floor() * row,
                      ),
                    ),
                  ),
            ),
          ),
      ],
    );
  }
}

/// The head and the rows of a finished run as slivers of the host's own scroll,
/// which builds only the rows in view (the phone's result).
class DiagnosticsRowsSliver extends StatelessWidget {
  const DiagnosticsRowsSliver({required this.servers, super.key});

  final List<ServerCheck> servers;

  @override
  Widget build(BuildContext context) {
    final row = DiagnosticsRunLayout.rowHeight * context.tokens.metrics.scale;

    return SliverMainAxisGroup(
      slivers: [
        const SliverToBoxAdapter(child: DiagnosticsListHead()),
        SliverFixedExtentList(
          itemExtent: row,
          delegate: SliverChildBuilderDelegate(
            childCount: servers.length,
            (context, index) => DiagnosticServerRow(check: servers[index]),
          ),
        ),
      ],
    );
  }
}

class DiagnosticsStopFooter extends StatelessWidget {
  const DiagnosticsStopFooter({required this.onStop, super.key});

  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) => GlitchButton.secondary(
    label: context.t.diagnostics.stop,
    block: true,
    onPressed: onStop,
  );
}
