// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../data/data_providers.dart';
import '../../../data/net/check_addresses.dart';
import '../../../i18n/translations.g.dart';

/// K15's «Check address»: the address the core probes through a server. Empty
/// is the default, which stands in the field as its placeholder; an address of
/// the user's own carries a × that empties it. It commits on losing focus and
/// on submit, and an address that does not read stays in the field, marked.
class CheckAddressField extends ConsumerStatefulWidget {
  const CheckAddressField({required this.stored, super.key});

  /// The user's own address, null for the default.
  final String? stored;

  @override
  ConsumerState<CheckAddressField> createState() => _CheckAddressFieldState();
}

class _CheckAddressFieldState extends ConsumerState<CheckAddressField> {
  late final _controller = TextEditingController(text: widget.stored);
  late final _focus = FocusNode()..addListener(_onFocus);

  bool _invalid = false;

  void _onFocus() {
    if (!_focus.hasFocus) _commit();
  }

  Future<void> _commit() async {
    final text = _controller.text.trim();
    final own = text.isEmpty ? null : text;
    if (own != null && !isValidCheckAddress(own)) {
      setState(() => _invalid = true);
      return;
    }
    if (_invalid) setState(() => _invalid = false);
    if (own == widget.stored) return;
    final report = repositoryFailureReporter(context);
    report(await ref.read(settingsRepositoryProvider).setProbeAddress(own));
  }

  void _clear() {
    _controller.clear();
    setState(() => _invalid = false);
    _commit();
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
    final labels = context.t;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.metrics.spacingXs,
      children: [
        Expanded(
          child: GlitchField(
            type: GlitchFieldType.config,
            controller: _controller,
            focusNode: _focus,
            minLines: 1,
            placeholder: defaultProbeAddress,
            tone: _invalid ? GlitchFieldTone.error : GlitchFieldTone.none,
            message:
                _invalid
                    ? labels.url.schemeUnsupported
                    : labels.settings.checkAddress.description,
            onChanged: (_) {
              if (_invalid) setState(() => _invalid = false);
            },
            onSubmitted: (_) => _commit(),
          ),
        ),
        ListenableBuilder(
          listenable: _controller,
          builder:
              (context, _) =>
                  _controller.text.isEmpty
                      ? const SizedBox.shrink()
                      : SizedBox(
                        height:
                            GlitchField.regularHeight * tokens.metrics.scale,
                        child: Center(
                          child: GlitchButton.dismiss(
                            icon: tokens.icons.close,
                            semanticLabel: labels.common.delete,
                            onPressed: _clear,
                          ),
                        ),
                      ),
        ),
      ],
    );
  }
}
