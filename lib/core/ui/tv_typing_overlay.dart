// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../i18n/translations.g.dart';
import '../layout/tv_layout.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'glitch_dialog_card.dart';
import 'glitch_field.dart';
import 'keyboard_forcer.dart';
import 'tv_typing_field.dart';

/// What a field did with the text the overlay handed it. An empty text is the
/// field's to interpret: it may remove its row ([TvTypingWritten]) or write
/// nothing ([TvTypingLeftAlone]).
sealed class TvTypingOutcome {
  const TvTypingOutcome();
}

/// The field took the text; the overlay closes.
final class TvTypingWritten extends TvTypingOutcome {
  const TvTypingWritten();
}

/// The field took nothing and has nothing to say, as an empty link; the overlay
/// closes as Cancel does.
final class TvTypingLeftAlone extends TvTypingOutcome {
  const TvTypingLeftAlone();
}

/// The text does not read: the overlay stays open and the field shows [message].
final class TvTypingRefused extends TvTypingOutcome {
  const TvTypingRefused(this.message);

  final String message;
}

typedef TvTypingCommit = FutureOr<TvTypingOutcome> Function(String text);

/// K34's typing overlay: the screen under a scrim, and over the system
/// keyboard a panel with the field's [label] and a field typed through
/// [TvTypingField]. The keyboard's Done and Save write through [commit]. Back
/// is two steps: the first hides the keyboard (the system takes it, or the app
/// does when it arrives), leaving Cancel and Save with the focus on Save; the
/// second, or Cancel, closes without writing.
///
/// Answers whether [commit] wrote. The field keeps its own value and rules; the
/// overlay owns only how it is typed, and its text starts as [initialText].
Future<bool> showTvTypingOverlay(
  BuildContext context, {
  required String label,
  required TvTypingCommit commit,
  String initialText = '',
  String? placeholder,
  String? message,
  bool wide = false,
  bool multiline = false,
  TextInputType keyboardType = TextInputType.url,
}) async {
  final written = await Navigator.of(context).push<bool>(
    PageRouteBuilder<bool>(
      opaque: false,
      pageBuilder:
          (context, _, _) => _TvTypingPage(
            label: label,
            commit: commit,
            initialText: initialText,
            placeholder: placeholder,
            message: message,
            wide: wide,
            multiline: multiline,
            keyboardType: keyboardType,
          ),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
  return written ?? false;
}

class _TvTypingPage extends ConsumerStatefulWidget {
  const _TvTypingPage({
    required this.label,
    required this.commit,
    required this.initialText,
    required this.placeholder,
    required this.message,
    required this.wide,
    required this.multiline,
    required this.keyboardType,
  });

  final String label;
  final TvTypingCommit commit;
  final String initialText;
  final String? placeholder;
  final String? message;
  final bool wide;
  final bool multiline;
  final TextInputType keyboardType;

  @override
  ConsumerState<_TvTypingPage> createState() => _TvTypingPageState();
}

class _TvTypingPageState extends ConsumerState<_TvTypingPage> {
  late final _controller = TextEditingController(text: widget.initialText)
    ..selection = TextSelection.collapsed(offset: widget.initialText.length);
  final _field = FocusNode(debugLabel: 'typing overlay field');
  final _cancel = FocusNode();
  final _save = FocusNode();

  late final KeyboardWatcher _watcher;
  late final VoidCallback _stopWatchingKeyboard;
  bool _keyboardUp = true;

  /// The host takes the next Back to hide the keyboard. False once the app has
  /// shown Cancel and Save, or a route covers this one.
  bool _hostHoldsBack = false;

  /// The keyboard reported an inset and that inset has since fallen. Focus
  /// coming back must not ask for it again; an OK on the field does.
  bool _keyboardDismissed = false;
  bool _fieldScrolls = false;
  bool _latestFieldScrolls = false;
  bool _syncScheduled = false;
  bool _sawKeyboard = false;
  bool _committing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _watcher = ref.read(keyboardWatcherProvider);
    _stopWatchingKeyboard = _watcher.listen(() {
      if (mounted && _keyboardUp && _onTop) setState(_showButtons);
    });
  }

  @override
  void dispose() {
    _stopWatchingKeyboard();
    _controller.dispose();
    _field.dispose();
    _cancel.dispose();
    _save.dispose();
    super.dispose();
  }

  bool get _onTop => ModalRoute.of(context)?.isCurrent ?? true;

  /// The system hid the keyboard: its inset fell after it had been up, where a
  /// keyboard has an inset to report. That is recorded even while a route
  /// covers the overlay, so coming back does not ask for a keyboard that has
  /// already gone: it shows Cancel and Save. A route over the overlay takes
  /// the host's Back as any other. Coming back asks for the keyboard again
  /// only while it is still up.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    if (inset > 0) {
      _sawKeyboard = true;
    } else if (_sawKeyboard && _keyboardUp) {
      _sawKeyboard = false;
      _keyboardDismissed = true;
    }
    if (!_onTop) {
      if (_keyboardUp) _releaseHost();
      return;
    }
    if (_keyboardDismissed && _keyboardUp) _showButtons();
    if (_keyboardUp) _claimHost();
  }

  void _claimHost() {
    if (_hostHoldsBack) return;
    _askHostToTakeBack();
  }

  void _askHostToTakeBack() {
    _keyboardDismissed = false;
    _hostHoldsBack = true;
    unawaited(ref.read(keyboardForcerProvider)());
  }

  void _releaseHost() {
    if (!_hostHoldsBack) return;
    _hostHoldsBack = false;
    _watcher.keyboardHandled();
  }

  void _showButtons() {
    _keyboardUp = false;
    _releaseHost();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_keyboardUp) _save.requestFocus();
    });
  }

  /// Focus after the inset has fallen leaves the keyboard down. OK brings it
  /// back.
  bool _keyboardShown(bool fromKey) {
    if (fromKey) _keyboardDismissed = false;
    if (_keyboardDismissed) return false;
    _hostHoldsBack = true;
    if (!_keyboardUp) setState(() => _keyboardUp = true);
    return true;
  }

  /// The text field's scrollable inside the panel reports too, and its extent
  /// moves with every line typed, so only the outermost one counts. Several
  /// metrics arrive in one layout; the last is the one a rebuild reads.
  bool _trackFieldScroll(ScrollMetricsNotification notification) {
    if (notification.depth != 0) return false;
    _latestFieldScrolls = notification.metrics.maxScrollExtent > 0;
    if (_latestFieldScrolls != _fieldScrolls && !_syncScheduled) {
      _syncScheduled = true;
      // A metrics notification arrives during layout, where a rebuild is not
      // allowed.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _syncScheduled = false;
        if (mounted && _fieldScrolls != _latestFieldScrolls) {
          setState(() => _fieldScrolls = _latestFieldScrolls);
        }
      });
    }
    return false;
  }

  Future<void> _commit() async {
    if (_committing) return;
    _committing = true;
    final TvTypingOutcome outcome;
    try {
      outcome = await widget.commit(_controller.text);
    } finally {
      _committing = false;
    }
    if (!mounted) return;
    final String error;
    switch (outcome) {
      case TvTypingWritten():
        Navigator.of(context).pop(true);
        return;
      case TvTypingLeftAlone():
        Navigator.of(context).pop(false);
        return;
      case TvTypingRefused(:final message):
        error = message;
    }
    setState(() {
      _error = error;
      _keyboardUp = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _field.requestFocus();
      // Done dismisses the keyboard, so a refusal asks again even when the
      // host already holds Back.
      _askHostToTakeBack();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    _cancel.debugLabel = context.t.common.cancel;
    _save.debugLabel = context.t.common.save;
    final error = _error;
    final message = error ?? widget.message;

    final field = TvTypingField(
      onKeyboardShown: _keyboardShown,
      child: GlitchField(
        type: GlitchFieldType.config,
        controller: _controller,
        focusNode: _field,
        autofocus: true,
        placeholder: widget.placeholder,
        tone: error == null ? GlitchFieldTone.none : GlitchFieldTone.error,
        message: message,
        messageLine: message != null,
        singleValue: !widget.multiline,
        keyboardType: widget.keyboardType,
        textInputAction: TextInputAction.done,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => unawaited(_commit()),
      ),
    );

    final buttons = Row(
      spacing: metrics.spacingSm,
      children: [
        Expanded(
          child: GlitchButton.secondary(
            label: context.t.common.cancel,
            focusNode: _cancel,
            block: true,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ),
        Expanded(
          child: GlitchButton.primary(
            label: context.t.common.save,
            block: true,
            focusNode: _save,
            onPressed: () => unawaited(_commit()),
          ),
        ),
      ],
    );

    return PopScope<bool>(
      canPop: !_keyboardUp,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        setState(_showButtons);
      },
      child: Material(
        type: MaterialType.transparency,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final keyboardHeight =
                constraints.maxHeight * TvLayout.keyboardShare;
            final buttonsRow =
                _keyboardUp ? 0.0 : (metrics.spacingSm + metrics.control);
            final top = TvLayout.safeVertical;
            final bottom = keyboardHeight + TvLayout.typingKeyboardGap * scale;
            final width =
                widget.wide
                    ? constraints.maxWidth - 2 * TvLayout.safeHorizontal
                    : TvLayout.typingWidth * scale;
            final reach = TvLayout.focusRoom * scale;

            return Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(color: tokens.colors.overlay),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: top,
                  bottom: bottom - buttonsRow,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: SizedBox(
                      width: width,
                      child: GlitchDialogCard(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: metrics.spacingSm,
                          children: [
                            Text(
                              widget.label,
                              style: tokens.typography.title.copyWith(
                                color: tokens.colors.fg,
                              ),
                            ),
                            Flexible(
                              child: NotificationListener<
                                ScrollMetricsNotification
                              >(
                                onNotification: _trackFieldScroll,
                                child: ClipRect(
                                  clipper: _RingRoom(
                                    reach,
                                    scrolls: _fieldScrolls,
                                  ),
                                  child: SingleChildScrollView(
                                    reverse: true,
                                    clipBehavior: Clip.none,
                                    child: field,
                                  ),
                                ),
                              ),
                            ),
                            if (!_keyboardUp) buttons,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The field's text is cut at the sides a ring's reach out, so the focus ring
/// stands whole. Above and below it is cut a ring's reach out while the field
/// fits, and at the edge of the view once it [scrolls], so the top line is cut
/// through its glyphs, the sign that the field scrolls.
class _RingRoom extends CustomClipper<Rect> {
  const _RingRoom(this.reach, {required this.scrolls});

  final double reach;
  final bool scrolls;

  @override
  Rect getClip(Size size) {
    final vertical = scrolls ? 0.0 : reach;
    return Rect.fromLTRB(
      -reach,
      -vertical,
      size.width + reach,
      size.height + vertical,
    );
  }

  @override
  bool shouldReclip(_RingRoom oldClipper) =>
      oldClipper.reach != reach || oldClipper.scrolls != scrolls;
}
