// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_tap_target.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/list_edit_button.dart';
import '../../../core/ui/remote_controls.dart';
import '../../../data/data_providers.dart';
import '../../../data/net/check_addresses.dart';
import '../../../i18n/translations.g.dart';

/// K26's «Check addresses»: a section with no card, collapsed until opened. The
/// list is the stored one; every change is written through at once.
class CheckAddressesSection extends ConsumerStatefulWidget {
  const CheckAddressesSection({this.remote, super.key});

  /// Makes the head, the fields and the buttons stops for a remote,
  /// which also has no long press to start editing: the remove buttons then
  /// stand beside the fields, as on the desktop, and OK on a field types its
  /// address through [RemoteControls.type].
  final RemoteControls? remote;

  @override
  ConsumerState<CheckAddressesSection> createState() =>
      _CheckAddressesSectionState();
}

class _CheckAddressesSectionState extends ConsumerState<CheckAddressesSection> {
  /// The height of the section's head row, and the box its chevron sits in.
  static const _headExtent = 32.0;

  bool _expanded = false;
  bool _editing = false;

  void _toggle() => setState(() {
    _expanded = !_expanded;
    _editing = false;
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final stored = ref.watch(preferencesProvider).value?.checkAddresses;
    final remoteDriven = widget.remote != null;
    final touch = !context.shellMode.isDesktopScope && !remoteDriven;

    Widget head() => SizedBox(
      height: _headExtent * metrics.scale,
      child: Row(
        spacing: metrics.spacingXs,
        children: [
          Expanded(
            child: Semantics(
              button: true,
              expanded: _expanded,
              child: GlitchTapTarget(
                onTap: _toggle,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: GlitchSectionTitle(
                    context.t.diagnostics.checkAddresses,
                  ),
                ),
              ),
            ),
          ),
          if (touch && _expanded && stored != null)
            ListEditButton(
              editing: _editing,
              editLabel: context.t.common.edit,
              doneLabel: context.t.common.done,
              onPressed: () => setState(() => _editing = !_editing),
            ),
          GlitchTapTarget(
            onTap: _toggle,
            child: GlyphSlot(
              icon:
                  _expanded ? tokens.icons.chevronUp : tokens.icons.chevronDown,
              size: GlitchMetrics.chevronGlyphSize,
              box: _headExtent,
              color: tokens.colors.mutedFg,
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingSm,
      children: [
        widget.remote?.stop(
              label: context.t.diagnostics.checkAddresses,
              radius: metrics.roundControl,
              onSelect: _toggle,
              builder: (focused) => head(),
            ) ??
            head(),
        if (_expanded && stored != null)
          _AddressEditor(
            stored: stored,
            editing: _editing,
            removeBesideField: remoteDriven,
            remote: widget.remote,
          ),
      ],
    );
  }
}

/// One address of the list. [saved] is what the stored list holds for the row,
/// null for a row that has none yet; the field may hold more than that while it
/// is being typed.
class _Address {
  _Address(this.saved) : controller = TextEditingController(text: saved);

  final TextEditingController controller;

  /// The stops a remote stands on in the row: its field and its remove button.
  final stop = FocusNode();
  final removeStop = FocusNode();
  String? saved;
  bool invalid = false;

  /// The nodes outlive the call: the row's widgets are still mounted until the
  /// next frame.
  void dispose() {
    controller.dispose();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      stop.dispose();
      removeStop.dispose();
    });
  }
}

/// The fields and «Add address». It takes the stored list once and keeps its
/// own rows from then on, so a row being typed in is not rebuilt under the
/// cursor by the write that follows each change.
class _AddressEditor extends ConsumerStatefulWidget {
  const _AddressEditor({
    required this.stored,
    required this.editing,
    required this.removeBesideField,
    this.remote,
  });

  final List<String> stored;
  final bool editing;
  final bool removeBesideField;
  final RemoteControls? remote;

  @override
  ConsumerState<_AddressEditor> createState() => _AddressEditorState();
}

class _AddressEditorState extends ConsumerState<_AddressEditor> {
  late final List<_Address> _rows = [
    for (final address in widget.stored) _Address(address),
  ];

  /// The «Add address» stop, where the focus lands once the last row is gone.
  final _addStop = FocusNode();

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    _addStop.dispose();
    super.dispose();
  }

  /// The rows the store holds, in their order.
  List<String> get _savedAddresses => [
    for (final row in _rows)
      if (row.saved != null) row.saved!,
  ];

  Future<void> _write() async {
    final result = await ref
        .read(settingsRepositoryProvider)
        .setCheckAddresses(_savedAddresses);
    if (mounted) repositoryFailureReporter(context)(result);
  }

  /// Takes what the field holds when the user leaves it or submits it.
  /// Submitting also unfocuses the field, so the same edit arrives twice; a row
  /// the first call dropped is not committed again.
  void _commit(_Address row) {
    if (!_rows.contains(row)) return;
    switch (_apply(row, row.controller.text)) {
      case RemoteTypingWritten() || RemoteTypingLeftAlone():
        break;
      case RemoteTypingRefused():
        setState(() => row.invalid = true);
    }
  }

  /// Applies [raw] to [row]: a valid address is saved, an empty one drops the
  /// row, and anything else is refused with the message the field shows,
  /// unsaved.
  RemoteTypingOutcome _apply(_Address row, String raw) {
    final text = raw.trim();
    if (text == (row.saved ?? '') && text.isNotEmpty) {
      return const RemoteTypingWritten();
    }

    if (text.isEmpty) {
      final hadSaved = row.saved != null;
      _drop(row);
      if (hadSaved) _write();
      return const RemoteTypingWritten();
    }
    if (!isValidCheckAddress(text)) {
      return RemoteTypingRefused(context.t.url.schemeUnsupported);
    }
    if (_rows.any((other) => other != row && other.saved == text)) {
      _drop(row);
      _write();
      return const RemoteTypingWritten();
    }
    setState(() {
      row.invalid = false;
      row.saved = text;
      row.controller.text = text;
    });
    _write();
    return const RemoteTypingWritten();
  }

  /// Takes [row] out; a remote standing on it keeps its place.
  void _drop(_Address row) {
    _moveFocusOff(row);
    setState(() => _rows.remove(row));
    row.dispose();
  }

  /// Types a row's address on a remote. A row the user added
  /// and did not keep goes again, a row that stays takes the focus back, and a
  /// row that goes passes it on.
  Future<void> _type(_Address row) async {
    final next = _nextStop(row);
    await widget.remote!.type(
      context,
      label: context.t.diagnostics.checkAddresses,
      initialText: row.saved ?? '',
      commit: (text) => _apply(row, text),
    );
    if (!mounted) return;
    if (row.saved == null && _rows.contains(row)) _drop(row);
    (_rows.contains(row) ? row.stop : next).requestFocus();
  }

  /// A remote standing on a row about to go keeps its place: the focus moves
  /// to the next row, or to «Add address» after the last.
  void _moveFocusOff(_Address row) {
    if (!row.stop.hasPrimaryFocus && !row.removeStop.hasPrimaryFocus) return;
    _nextStop(row).requestFocus();
  }

  FocusNode _nextStop(_Address row) {
    final index = _rows.indexOf(row);
    return index + 1 < _rows.length ? _rows[index + 1].stop : _addStop;
  }

  void _add() {
    final row = _Address(null);
    setState(() => _rows.add(row));
    if (widget.remote != null) unawaited(_type(row));
  }

  void _remove(_Address row) {
    final index = _rows.indexOf(row);
    final address = row.saved;
    _moveFocusOff(row);
    setState(() => _rows.remove(row));
    row.dispose();
    if (address == null) return;

    _write();
    GlitchToastMessenger.maybeOf(context)?.show(
      type: GlitchToastType.success,
      message: context.t.diagnostics.addressRemoved,
      actionLabel: context.t.common.undo,
      onAction: () => _restore(index, address),
    );
  }

  /// Puts a removed address back where it stood, unless the list has filled up
  /// or gained the address again since.
  void _restore(int index, String address) {
    if (!mounted ||
        _rows.length >= maxCheckAddresses ||
        _rows.any((row) => row.saved == address)) {
      return;
    }
    setState(
      () => _rows.insert(index.clamp(0, _rows.length), _Address(address)),
    );
    _write();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final removeBesideField =
        context.shellMode.isDesktopScope || widget.removeBesideField;
    final labels = context.t;

    Widget? remover(_Address row) {
      if (removeBesideField) {
        Widget button() => GlitchButton.icon(
          icon: tokens.icons.delete,
          semanticLabel: labels.common.delete,
          onPressed: () => _remove(row),
        );

        return widget.remote?.stop(
              label: labels.common.delete,
              radius: metrics.roundControl,
              onSelect: () => _remove(row),
              focusNode: row.removeStop..debugLabel = labels.common.delete,
              builder: (focused) => button(),
            ) ??
            button();
      }
      if (widget.editing) {
        return GlitchButton.dismiss(
          icon: tokens.icons.close,
          semanticLabel: labels.common.delete,
          onPressed: () => _remove(row),
        );
      }
      return null;
    }

    final addButton = GlitchButton.link(
      label: labels.diagnostics.addAddress,
      icon: tokens.icons.add,
      onPressed: _rows.length >= maxCheckAddresses ? null : _add,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingSm,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: metrics.spacing2xs,
          children: [
            for (final row in _rows)
              Row(
                key: ObjectKey(row),
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: metrics.spacingXs,
                children: [
                  Expanded(
                    child: _AddressField(
                      row: row,
                      remote: widget.remote,
                      onType: () => _type(row),
                      onCommit: () => _commit(row),
                      onEdited: () {
                        if (row.invalid) setState(() => row.invalid = false);
                      },
                    ),
                  ),
                  if (remover(row) case final button?)
                    SizedBox(
                      height: GlitchField.regularHeight * metrics.scale,
                      child: Center(child: button),
                    ),
                ],
              ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child:
              widget.remote?.stop(
                label: labels.diagnostics.addAddress,
                radius: metrics.roundControl,
                onSelect: _rows.length >= maxCheckAddresses ? null : _add,
                focusNode: _addStop..debugLabel = labels.diagnostics.addAddress,
                builder: (focused) => addButton,
              ) ??
              addButton,
        ),
      ],
    );
  }
}

/// The field of an [_Address], saved when the focus leaves it. A remote reaches
/// it as a stop whose OK types.
class _AddressField extends StatelessWidget {
  const _AddressField({
    required this.row,
    required this.remote,
    required this.onType,
    required this.onCommit,
    required this.onEdited,
  });

  final _Address row;
  final RemoteControls? remote;
  final VoidCallback onType;
  final VoidCallback onCommit;
  final VoidCallback onEdited;

  @override
  Widget build(BuildContext context) {
    final labels = context.t;

    if (remote case final remote?) {
      return remote.stop(
        label: row.saved ?? labels.subscriptionDetails.row.address,
        radius: context.tokens.metrics.roundControl,
        onSelect: onType,
        focusNode: row.stop..debugLabel = row.saved ?? 'new check address',
        builder:
            (focused) => GlitchField(
              semanticLabel: labels.subscriptionDetails.row.address,
              type: GlitchFieldType.config,
              controller: row.controller,
              messageLine: false,
              singleValue: true,
              readOnly: true,
            ),
      );
    }

    return Focus(
      onFocusChange: (focused) {
        if (!focused) onCommit();
      },
      child: GlitchField(
        semanticLabel: labels.subscriptionDetails.row.address,
        type: GlitchFieldType.config,
        controller: row.controller,
        singleValue: true,
        keyboardType: TextInputType.url,
        tone: row.invalid ? GlitchFieldTone.error : GlitchFieldTone.none,
        message: row.invalid ? labels.url.schemeUnsupported : null,
        onChanged: (_) => onEdited(),
        onSubmitted: (_) => onCommit(),
      ),
    );
  }
}
