// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_providers.dart';
import '../../data/repositories/table_column_widths.dart';
import '../result.dart';
import '../theme/glitch_tokens.dart';
import 'failure_reporter.dart';
import 'table_column_layout.dart';

/// The frame every table draws in: it lays [columns] out in its own width,
/// gives the head and the lines that layout through [TableColumnLayoutScope],
/// and keeps the widths the user drags the columns to under [table]. What a
/// table draws inside is its own: [GlitchTableHead] for the head, and
/// [TableColumnLayout.cell] for each cell of a line.
class ResizableTable extends ConsumerStatefulWidget {
  const ResizableTable({
    required this.table,
    required this.columns,
    required this.reservedWidth,
    required this.child,
    super.key,
  });

  /// Whose widths are stored.
  final StoredTable table;

  /// The columns in drawing order; exactly one takes the rest.
  final List<TableColumn> columns;

  /// What the table's width holds besides the columns, already scaled.
  final double reservedWidth;

  final Widget child;

  @override
  ConsumerState<ResizableTable> createState() => _ResizableTableState();
}

class _ResizableTableState extends ConsumerState<ResizableTable> {
  /// The widths while a column is being dragged, and until the store holds
  /// them: the lines follow the pointer without a write for every move.
  TableColumnWidths? _liveWidths;

  TableColumnWidths get _storedWidths =>
      ref.read(tableColumnWidthsProvider(widget.table)).value ??
      const TableColumnWidths();

  TableColumn _column(String id) =>
      widget.columns.singleWhere((column) => column.id == id);

  void _resizeColumn((String, double) resize) {
    final (id, width) = resize;
    setState(
      () =>
          _liveWidths = (_liveWidths ?? _storedWidths).withWidth(
            id,
            width.roundToDouble(),
          ),
    );
  }

  /// Writes the dragged widths. A column left at its default width holds no
  /// entry, so it follows the default again if that ever changes.
  Future<void> _endResize(String id) async {
    final live = _liveWidths;
    if (live == null) return;
    final settled =
        live.of(id) == _column(id).defaultWidth
            ? live.withWidth(id, null)
            : live;
    setState(() => _liveWidths = settled);
    await _store(settled);
  }

  Future<void> _resetColumn(String id) async {
    final reset = (_liveWidths ?? _storedWidths).withWidth(id, null);
    setState(() => _liveWidths = reset);
    await _store(reset);
  }

  Future<void> _store(TableColumnWidths widths) async {
    final report = repositoryFailureReporter(context);
    final result = await ref
        .read(settingsRepositoryProvider)
        .setTableColumnWidths(widget.table, widths);
    if (!mounted) return;
    report(result);
    if (result is Err || _liveWidths == _storedWidths) {
      setState(() => _liveWidths = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(tableColumnWidthsProvider(widget.table), (_, stored) {
      if (stored.value == _liveWidths) setState(() => _liveWidths = null);
    });
    final storedWidths =
        ref.watch(tableColumnWidthsProvider(widget.table)).value ??
        const TableColumnWidths();
    final scale = context.tokens.metrics.scale;

    return LayoutBuilder(
      builder:
          (context, constraints) => TableColumnLayoutScope(
            layout: TableColumnLayout.resolve(
              columns: widget.columns,
              widths: _liveWidths ?? storedWidths,
              tableWidth: constraints.maxWidth,
              reservedWidth: widget.reservedWidth,
              scale: scale,
              onResize: _resizeColumn,
              onResizeEnd: _endResize,
              onReset: _resetColumn,
            ),
            child: widget.child,
          ),
    );
  }
}
