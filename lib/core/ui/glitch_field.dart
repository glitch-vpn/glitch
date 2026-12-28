// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../i18n/translations.g.dart';
import '../theme/glitch_colors.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'config_editor/config_editor_body.dart';
import 'glitch_field_box.dart';
import 'glitch_hit_area.dart';
import 'glitch_interaction.dart';
import 'glyph_slot.dart';
import 'measure_line_width.dart';

/// F2's four field types. `appInput`, `search` and `rename` are set in body;
/// `config` in code, placeholder included.
enum GlitchFieldType { appInput, search, rename, config }

/// What the caller knows about the value; the ring carries it, the words go on
/// the message line. Only `warning` and `error` carry a hue, so a value that
/// reads is `none` (F2). `search` has no tone at all, since finding nothing is
/// the list's empty state.
enum GlitchFieldTone {
  none,
  warning,
  error;

  /// The ring a tone draws; `none` leaves the ring to its owner.
  Color? ringColor(GlitchColors colors) => switch (this) {
    none => null,
    warning => colors.warningMark,
    error => colors.danger,
  };

  Color messageColor(GlitchColors colors) => switch (this) {
    none => colors.mutedFg,
    warning => colors.warningFg,
    error => colors.dangerFg,
  };
}

/// [TextEditingController.clear] leaves `onChanged` uncalled, so a list
/// filtered from the field would keep the old query. The clear control and a
/// search emptied from outside both go through here.
void clearSearchText(
  TextEditingController controller,
  ValueChanged<String>? onChanged,
) {
  controller.clear();
  onChanged?.call('');
}

/// A field that knows whether its text is another than the one it opened with.
abstract interface class EditedField {
  bool get isEdited;
}

/// The app's one text field (F2): four types, the tones and a compact search.
/// A config shows its value whole, wrapping onto further lines.
///
/// Hover is the field's own. The box is painted here, with the
/// [TextField] inside stripped to nothing: Material's outline border reserves
/// room for a label and fights a fixed height.
class GlitchField extends StatefulWidget {
  const GlitchField({
    required this.type,
    required this.controller,
    this.focusNode,
    this.placeholder,
    this.semanticLabel,
    this.tone = GlitchFieldTone.none,
    this.message,
    this.messageLine = true,
    this.enabled = true,
    this.compact = false,
    this.minLines,
    this.actionsOutside = false,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.singleValue = false,
    this.obscured = false,
    this.byteLimit,
    this.inputFormatters = const [],
    this.onChanged,
    this.onSubmitted,
    this.onCancelled,
    super.key,
  }) : assert(
         !compact || type == GlitchFieldType.search,
         'only the search has a compact size',
       ),
       assert(
         type != GlitchFieldType.search || tone == GlitchFieldTone.none,
         'a search has no warning and no error',
       ),
       assert(
         minLines == null || type == GlitchFieldType.config,
         'only a config has a minimum of lines',
       ),
       assert(
         !actionsOutside || type == GlitchFieldType.rename,
         'only a rename has a cross and a check to move out of it',
       ),
       assert(
         !readOnly || type == GlitchFieldType.config,
         'only a config can be shown read-only',
       ),
       assert(
         !singleValue || type == GlitchFieldType.config,
         'only a config can be a single value',
       ),
       assert(
         byteLimit == null || type != GlitchFieldType.search,
         'a search has no limit',
       ),
       assert(
         !obscured || (singleValue && type == GlitchFieldType.config),
         'only a single-value config can be obscured',
       ),
       configEditor = false,
       followsCaret = false;

  /// F2's config editor (K7): a config that numbers its lines and scrolls
  /// inside once its parent bounds its height. Highlighting is the
  /// controller's: a `ConfigEditingController` draws the `--syntax-*` colours,
  /// any other controller draws plain text.
  ///
  /// The field takes the height its parent allows, so a caller that wants the
  /// editor to give way to the rest of its container lays it out under a
  /// `BudgetedColumn`. A [singleValue] editor holds no line break, so it wraps
  /// without numbers and scrolls inside all the same.
  const GlitchField.configEditor({
    required this.controller,
    this.focusNode,
    this.placeholder,
    this.semanticLabel,
    this.tone = GlitchFieldTone.none,
    this.message,
    this.messageLine = true,
    this.enabled = true,
    this.readOnly = false,
    this.minLines,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.singleValue = false,
    this.followsCaret = false,
    this.onChanged,
    this.onSubmitted,
    super.key,
  }) : type = GlitchFieldType.config,
       compact = false,
       actionsOutside = false,
       obscured = false,
       byteLimit = null,
       inputFormatters = const [],
       onCancelled = null,
       configEditor = true;

  static const regularHeight = 32.0;
  static const messageHeight = 16.0;
  static const iconSize = 16.0;
  static const actionZone = 24.0;
  static const actionIconSize = 12.0;
  static const caretHeight = 16.0;

  /// A config, app-input and code field are 32 with one 20 line in them, which
  /// leaves 6 above and below: between `spacing-2xs` and `spacing-xs`, with no
  /// token of its own.
  static const textVerticalPadding = 6.0;

  /// Below this many lines a config editor stops giving way to a short
  /// container and the container's body scrolls instead (F2, *Config editor*).
  static const minimumCodeLines = 3;

  /// [minimumCodeLines] at the context's text size, with the padding above and
  /// below them.
  static double minimumCodeFieldHeightIn(BuildContext context) {
    final tokens = context.tokens;
    return minimumCodeLines * lineHeightOf(context, tokens.typography.code) +
        _textPadding(tokens.metrics).vertical;
  }

  /// An empty editor leaves enough room for the hint even when the panel's
  /// body scrolls.
  static double minimumCodeFieldHeightFor(
    BuildContext context, {
    required double fieldWidth,
    required String? placeholder,
  }) {
    final tokens = context.tokens;
    final padding = _textPadding(tokens.metrics);
    final code = tokens.typography.code;
    final minimumHeight = minimumCodeFieldHeightIn(context);
    if (placeholder == null) return minimumHeight;

    final painter = TextPainter(
      text: TextSpan(
        text: placeholder,
        style:
            MediaQuery.boldTextOf(context)
                ? code.merge(const TextStyle(fontWeight: FontWeight.bold))
                : code,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout(maxWidth: math.max(0, fieldWidth - padding.horizontal));
    final placeholderHeight = padding.vertical + painter.height;
    painter.dispose();
    return math.max(minimumHeight, placeholderHeight);
  }

  static EdgeInsets _textPadding(GlitchMetrics metrics) => EdgeInsets.symmetric(
    horizontal: metrics.spacingSm,
    vertical: textVerticalPadding * metrics.scale,
  );

  final GlitchFieldType type;
  final TextEditingController controller;

  /// Owned by the field when null. A caller that commits on losing focus passes
  /// its own and listens to it.
  final FocusNode? focusNode;
  final String? placeholder;

  /// The editor's name, kept while its placeholder is hidden by text.
  final String? semanticLabel;
  final GlitchFieldTone tone;

  /// The line under the field, one line of the container's budget. A message
  /// longer than that wraps; it is never cut.
  final String? message;

  /// False where the field replaces a row's text in place, or where the caller
  /// has its own line under it. Always false for a search.
  final bool messageLine;
  final bool enabled;

  /// A search at 32, for a toolbar whose controls share one height.
  final bool compact;

  /// The lines a config holds when empty, so a placeholder of that
  /// many lines shows whole. The field still grows a line at a time past it.
  final int? minLines;

  /// The phone's rename (F2, rename · phone): the cross and the check are not
  /// drawn in the field but beside it, as [RenameTouchActions] the caller lays
  /// out, so a finger has room for them.
  final bool actionsOutside;

  /// The text can be selected and copied but not changed, and is not dimmed
  /// (a preview); [enabled] false is the dimmed, inert state.
  final bool readOnly;

  /// Numbered lines and the inside scroll; see [GlitchField.configEditor].
  final bool configEditor;

  /// A config editor that shows the end of a value entered whole, where the
  /// caret stands, rather than its first line.
  final bool followsCaret;
  final bool autofocus;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  /// A config that wraps a long value whole but never holds a line break, typed
  /// or pasted. Enter calls [onSubmitted] where one is given and does nothing
  /// otherwise.
  final bool singleValue;

  /// A single-value config that shows its characters as dots while the user
  /// types, such as the hotspot's password. It stays on one line, since the
  /// dots do not wrap.
  final bool obscured;

  /// The most UTF-8 bytes the value may hold, such as a Wi-Fi name's 32. Input
  /// past it is refused (a paste is cut at the last character that fits); from
  /// 80 % of it a counter stands at the right of the message line, and at the
  /// limit the ring takes the warning tone and the counter its words (F2,
  /// «Character limit»).
  final int? byteLimit;

  /// Run before the field's own, so they see a pasted line break that
  /// [singleValue] then drops.
  final List<TextInputFormatter> inputFormatters;
  final ValueChanged<String>? onChanged;

  /// Enter, and the rename's check.
  final ValueChanged<String>? onSubmitted;

  /// The rename's cross and Esc.
  final VoidCallback? onCancelled;

  @override
  State<GlitchField> createState() => _GlitchFieldState();
}

class _GlitchFieldState extends State<GlitchField> implements EditedField {
  late String _openedWith;

  @override
  bool get isEdited => widget.controller.text != _openedWith;

  FocusNode? _ownFocus;
  bool _focused = false;

  /// Keeps the editor's element alive when the message line wraps or unwraps
  /// the box: a replaced [TextField] loses its focus and the open keyboard.
  final _boxKey = GlobalKey();

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  bool get _isSearch => widget.type == GlitchFieldType.search;
  bool get _codeStyle => widget.type == GlitchFieldType.config;
  bool get _hasMessageLine => widget.messageLine && !_isSearch;

  @override
  void initState() {
    super.initState();
    _openedWith = widget.controller.text;
    _focus.addListener(_onFocusChange);
    _focused = _focus.hasFocus;
    widget.controller.addListener(_onTextChange);
  }

  @override
  void didUpdateWidget(GlitchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_onFocusChange);
      _focus.addListener(_onFocusChange);
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChange);
      widget.controller.addListener(_onTextChange);
      _openedWith = widget.controller.text;
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    widget.controller.removeListener(_onTextChange);
    _ownFocus?.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() => _focused = _focus.hasFocus);
  }

  /// The search's clear appears with the first character.
  void _onTextChange() {
    if (_isSearch || widget.byteLimit != null) setState(() {});
  }

  int get _bytes => utf8.encode(widget.controller.text).length;

  bool get _atLimit => widget.byteLimit != null && _bytes >= widget.byteLimit!;

  /// A value at its limit is warned by the ring unless the caller's own tone
  /// says more.
  GlitchFieldTone get _tone =>
      widget.tone == GlitchFieldTone.none && _atLimit
          ? GlitchFieldTone.warning
          : widget.tone;

  /// The counter shows from 80 % of the limit.
  bool get _showsCounter =>
      widget.byteLimit != null && _bytes * 5 >= widget.byteLimit! * 4;

  void _clear() => clearSearchText(widget.controller, widget.onChanged);

  /// The tone owns the ring. A search takes the focus ring only; its fill
  /// carries hover (`SEARCH_LOOK`).
  Color _ringColor(GlitchTokens tokens, bool hovered) {
    final colors = tokens.colors;
    if (_isSearch) return _focused ? colors.fg : Colors.transparent;
    final interactive = _focused || hovered ? colors.fg : colors.strongMuted;
    return _tone.ringColor(colors) ?? interactive;
  }

  Color _fillColor(GlitchColors colors, bool hovered) {
    if (!_isSearch) return colors.bg;
    return hovered ? colors.surface3 : colors.surface2;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final scale = metrics.scale;

    final textStyle = (_codeStyle
            ? tokens.typography.code
            : tokens.typography.body)
        .copyWith(color: colors.fg);
    final height =
        _isSearch
            ? (widget.compact ? metrics.searchCompact : metrics.search)
            : GlitchField.regularHeight * scale;
    final multiline = widget.type == GlitchFieldType.config;
    final clearVisible = _isSearch && widget.controller.text.isNotEmpty;

    final padding = switch (widget.type) {
      GlitchFieldType.search => EdgeInsets.only(
        left: metrics.spacingSm,
        right: clearVisible ? metrics.spacingXs : metrics.spacingSm,
      ),
      GlitchFieldType.rename when widget.actionsOutside => EdgeInsets.symmetric(
        horizontal: metrics.spacingSm,
      ),
      GlitchFieldType.rename => EdgeInsets.only(
        left: metrics.spacingSm,
        right: metrics.spacing2xs,
      ),
      _ => GlitchField._textPadding(metrics),
    };

    Widget editor = _Editor(
      field: widget,
      focusNode: _focus,
      style: textStyle,
      multiline: multiline,
    );
    if (widget.singleValue) {
      editor = Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
        },
        child: Actions(
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onSubmitted?.call(widget.controller.text);
                return null;
              },
            ),
          },
          child: editor,
        ),
      );
    }
    if (widget.type == GlitchFieldType.rename && widget.onCancelled != null) {
      editor = Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
        },
        child: Actions(
          actions: {
            DismissIntent: CallbackAction<DismissIntent>(
              onInvoke: (_) {
                widget.onCancelled!();
                return null;
              },
            ),
          },
          child: editor,
        ),
      );
    }

    final Widget content = switch (widget.type) {
      GlitchFieldType.search => Row(
        children: [
          GlyphSlot(
            icon: tokens.icons.search,
            size: GlitchField.iconSize,
            color: colors.fg,
          ),
          SizedBox(width: metrics.spacingXs),
          Expanded(child: editor),
          if (clearVisible) ...[
            SizedBox(width: metrics.spacing2xs),
            _FieldAction(
              icon: tokens.icons.close,
              semanticLabel: context.t.stream.clear,
              color: colors.mutedFg,
              onPressed: widget.enabled ? _clear : null,
            ),
          ],
        ],
      ),
      GlitchFieldType.rename when widget.actionsOutside => editor,
      GlitchFieldType.rename => Row(
        children: [
          Expanded(child: editor),
          SizedBox(width: metrics.spacingXs),
          _FieldAction(
            icon: tokens.icons.close,
            semanticLabel: context.t.common.cancel,
            color: colors.mutedFg,
            onPressed: widget.onCancelled,
          ),
          SizedBox(width: metrics.spacing2xs),
          _FieldAction(
            icon: tokens.icons.check,
            semanticLabel: context.t.common.save,
            color: colors.accentGreenFg,
            fill: colors.accentBgGreen,
            onPressed:
                widget.onSubmitted == null
                    ? null
                    : () => widget.onSubmitted!(widget.controller.text),
          ),
        ],
      ),
      _ => editor,
    };

    final Widget fieldBody =
        widget.configEditor
            ? ConfigEditorBody(
              controller: widget.controller,
              editor: editor,
              focusNode: _focus,
              editable: widget.enabled && !widget.readOnly,
              textStyle: textStyle,
              padding: padding,
              followsCaret: widget.followsCaret,
            )
            : Padding(
              padding: padding,
              child:
                  multiline
                      ? content
                      : Align(
                        alignment: Alignment.centerLeft,
                        heightFactor: 1,
                        child: content,
                      ),
            );

    // Hover is read off a MouseRegion rather than an InkWell: the field has
    // no tap target of its own, the TextField owns the pointer, and hover moves
    // the ring, or a search's fill (`docs/code-style.md` §1.4).
    final field = TextFieldTapRegion(
      key: _boxKey,
      child: GlitchFieldBox(
        minHeight: height,
        enabled: widget.enabled,
        look:
            (hovered) => (
              fill: _fillColor(colors, hovered),
              ring: _ringColor(tokens, hovered),
            ),
        child: fieldBody,
      ),
    );

    Widget withMessage(bool bounded) =>
        _hasMessageLine
            ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // A bounded editor gives way to the message under it.
                bounded ? Flexible(child: field) : field,
                SizedBox(height: metrics.spacing2xs),
                // One reserved line; copy written to the budget fits it, and
                // one that does not wraps and grows the line rather than lose
                // its end.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: GlitchField.messageHeight * scale,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: metrics.spacingXs,
                    children: [
                      Expanded(
                        child: Text(
                          widget.message ?? '',
                          style: tokens.typography.bodyS.copyWith(
                            color: widget.tone.messageColor(tokens.colors),
                          ),
                        ),
                      ),
                      if (_showsCounter)
                        Text(
                          '$_bytes/${widget.byteLimit}',
                          style: tokens.typography.bodyS.copyWith(
                            color:
                                _atLimit
                                    ? tokens.colors.warningFg
                                    : tokens.colors.mutedFg,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            )
            : field;

    return Material(
      type: MaterialType.transparency,
      child:
          widget.configEditor
              ? LayoutBuilder(
                builder:
                    (context, constraints) =>
                        withMessage(constraints.hasBoundedHeight),
              )
              : withMessage(false),
    );
  }
}

/// A `config` field holding a value the user cannot change — a provider's
/// address or rules — which F2 draws as its disabled state.
class GlitchReadOnlyField extends StatefulWidget {
  const GlitchReadOnlyField({required this.text, super.key});

  final String text;

  @override
  State<GlitchReadOnlyField> createState() => _GlitchReadOnlyFieldState();
}

class _GlitchReadOnlyFieldState extends State<GlitchReadOnlyField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void didUpdateWidget(GlitchReadOnlyField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _controller.text = widget.text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlitchField(
      type: GlitchFieldType.config,
      controller: _controller,
      enabled: false,
      messageLine: false,
    );
  }
}

final _lineBreak = RegExp(r'[\r\n]');

/// The text inside the box.
class _Editor extends StatelessWidget {
  const _Editor({
    required this.field,
    required this.focusNode,
    required this.style,
    required this.multiline,
  });

  final GlitchField field;
  final FocusNode focusNode;
  final TextStyle style;
  final bool multiline;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final hintStyle = style.copyWith(
      color: colors.mutedFg,
      overflow: multiline ? null : TextOverflow.ellipsis,
    );

    final sensitive =
        field.type != GlitchFieldType.search &&
        field.type != GlitchFieldType.rename;

    final editor = TextField(
      controller: field.controller,
      focusNode: focusNode,
      enabled: field.enabled,
      readOnly: field.readOnly,
      autofocus: field.autofocus,
      style: style,
      cursorColor: colors.accentBlueFg,
      cursorWidth: tokens.metrics.scale,
      cursorHeight: GlitchField.caretHeight * tokens.metrics.scale,
      obscureText: field.obscured,
      minLines: multiline ? field.minLines ?? 1 : null,
      maxLines: multiline && !field.obscured ? null : 1,
      keyboardType: field.keyboardType,
      textInputAction:
          field.singleValue ? TextInputAction.done : field.textInputAction,
      inputFormatters: [
        ...field.inputFormatters,
        if (field.singleValue) FilteringTextInputFormatter.deny(_lineBreak),
        if (field.byteLimit case final limit?) _ByteLimit(limit),
      ],
      // What is typed into a paste field is a UUID or a private key, which the
      // defaults hand to the platform keyboard's personalised dictionary.
      enableIMEPersonalizedLearning: !sensitive,
      autocorrect: !sensitive,
      enableSuggestions: !sensitive,
      onChanged: field.onChanged,
      onSubmitted: field.onSubmitted,
      onTapOutside: (_) => focusNode.unfocus(),
      // Dense as well as collapsed: the decorator's intrinsic height floors
      // at 48 otherwise, which stretches a field in an `IntrinsicHeight` row.
      decoration: InputDecoration(
        isDense: true,
        isCollapsed: true,
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        hintText: field.placeholder,
        hintStyle: hintStyle,
        hintMaxLines: multiline ? null : 1,
      ),
    );
    final name = field.semanticLabel;
    if (name == null || name.isEmpty) return editor;
    return MergeSemantics(child: Semantics(label: name, child: editor));
  }
}

/// A search's clear, a rename's cross and check. It never takes focus, so a
/// rename that commits on losing focus is not committed by the tap on its own
/// cross, and the check keeps a fill of its own, which an unbordered
/// `GlitchIconButton` cannot take.
class _FieldAction extends StatelessWidget {
  const _FieldAction({
    required this.icon,
    required this.semanticLabel,
    required this.color,
    required this.onPressed,
    this.fill,
  });

  final IconData icon;
  final String semanticLabel;
  final Color color;
  final Color? fill;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final zone = GlitchField.actionZone * tokens.metrics.scale;

    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onPressed,
      child: SizedBox(
        width: zone,
        height: zone,
        child: Material(
          color: fill ?? Colors.transparent,
          borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            canRequestFocus: false,
            onTap: onPressed,
            mouseCursor: glitchClickCursor,
            child: Center(
              child: GlyphSlot(
                icon: icon,
                size: GlitchField.actionIconSize,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The phone's rename ends in two F1 icon-btns outside the field: a ghost cross
/// and a check in `accent-green` on `accent-bg-green`, 32 each with a 48 hit
/// area, 16 apart and 16 from the field, so the areas meet and none covers the
/// field (F2, rename · phone). The row that holds them is 48 tall, which is what
/// lets the hit areas reach past the 32.
///
/// They never take focus, and they count as inside the field's tap region: a
/// rename commits on losing focus, so a tap on the cross must not first read as
/// a tap away from the field.
class RenameTouchActions extends StatelessWidget {
  const RenameTouchActions({
    required this.onCancelled,
    required this.onSubmitted,
    super.key,
  });

  final VoidCallback onCancelled;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    // A hit area reaches only as far as its parents' bounds do, so the 8 that
    // each one adds beyond its 32 are inside this row: its height is the area's
    // and the first 8 of its width are the cross's side of the gap to the field.
    final reach = (metrics.iconButtonHit - metrics.iconButton) / 2;
    return TextFieldTapRegion(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: metrics.iconButtonHit),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: reach),
            _TouchAction(
              icon: tokens.icons.close,
              semanticLabel: context.t.common.cancel,
              color: colors.mutedFg,
              onPressed: onCancelled,
            ),
            SizedBox(width: metrics.spacingMd),
            _TouchAction(
              icon: tokens.icons.check,
              semanticLabel: context.t.common.save,
              color: colors.accentGreenFg,
              fill: colors.accentBgGreen,
              onPressed: onSubmitted,
            ),
          ],
        ),
      ),
    );
  }
}

class _TouchAction extends StatelessWidget {
  const _TouchAction({
    required this.icon,
    required this.semanticLabel,
    required this.color,
    required this.onPressed,
    this.fill,
  });

  final IconData icon;
  final String semanticLabel;
  final Color color;
  final Color? fill;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return GlitchHitArea(
      minimum: metrics.iconButtonHit,
      child: Semantics(
        button: true,
        label: semanticLabel,
        child: SizedBox.square(
          dimension: metrics.iconButton,
          child: Material(
            color: fill ?? Colors.transparent,
            borderRadius: BorderRadius.circular(metrics.roundControl),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              canRequestFocus: false,
              onTap: onPressed,
              mouseCursor: glitchClickCursor,
              child: Center(
                child: GlyphSlot(
                  icon: icon,
                  size: GlitchField.iconSize,
                  color: color,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Refuses what would take a value past [limit] UTF-8 bytes: typing past it
/// changes nothing, and a paste is cut at the last character that fits.
class _ByteLimit extends TextInputFormatter {
  const _ByteLimit(this.limit);

  final int limit;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (utf8.encode(newValue.text).length <= limit) return newValue;
    final kept = StringBuffer();
    var bytes = 0;
    for (final rune in newValue.text.runes) {
      final character = String.fromCharCode(rune);
      bytes += utf8.encode(character).length;
      if (bytes > limit) break;
      kept.write(character);
    }
    final text = kept.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
