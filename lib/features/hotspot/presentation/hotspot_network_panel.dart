// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/disposes_with.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart' show HotspotBandChoice;
import '../../../data/repositories/hotspot_repository.dart'
    show mintHotspotPassphrase;
import '../../../data/vpn/hotspot_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/hotspot_screen_state.dart';
import '../../../core/l10n/hotspot_text.dart';

/// HS6: «Wi-Fi network», a drawer over the hotspot's screen. Name, password and
/// band are written together by Save, since Windows restarts a running
/// hotspot on every write; closing any other way applies nothing.
Future<void> showHotspotNetworkPanel(
  BuildContext context,
  WidgetRef ref, {
  required HotspotScreenState state,
}) {
  final draft = _NetworkDraft(state);

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    builder:
        (panel) => GlitchPanelContent(
          title: panel.t.hotspot.network,
          icon: panel.tokens.icons.hotspot,
          body: _NetworkBody(draft: draft, bands: state.bands),
          footer: DisposesWith(
            notifier: draft,
            child: ListenableBuilder(
              listenable: draft,
              builder:
                  (_, _) => GlitchButton.secondary(
                    label: panel.t.common.save,
                    block: true,
                    onPressed:
                        draft.canSave
                            ? () async {
                              final report = repositoryFailureReporter(context);
                              final service = ref.read(hotspotServiceProvider);
                              closeGlitchPanel(panel);
                              report(
                                await service.saveNetwork(
                                  name: draft.name.text,
                                  passphrase: draft.passphrase.text,
                                  band: draft.band,
                                ),
                              );
                            }
                            : null,
                  ),
            ),
          ),
        ),
  );
}

enum _PassphraseProblem { tooShort, tooLong, characters }

/// What the panel holds before Save.
class _NetworkDraft extends ChangeNotifier {
  _NetworkDraft(HotspotScreenState state)
    : _stored = state,
      name = TextEditingController(text: state.name),
      passphrase = TextEditingController(text: state.passphrase),
      band =
          state.bands.contains(state.band)
              ? state.band
              : HotspotBandChoice.auto {
    name.addListener(notifyListeners);
    passphrase.addListener(notifyListeners);
  }

  final HotspotScreenState _stored;
  final TextEditingController name;
  final TextEditingController passphrase;
  HotspotBandChoice band;
  bool _shown = false;

  bool get shown => _shown;

  set shown(bool value) {
    if (value == _shown) return;
    _shown = value;
    notifyListeners();
  }

  void chooseBand(HotspotBandChoice choice) {
    if (choice == band) return;
    band = choice;
    notifyListeners();
  }

  bool get nameReads => HotspotService.isValidName(name.text);

  bool get passphraseReads => HotspotService.isValidPassphrase(passphrase.text);

  /// Why the password does not read, told through the service's own rule
  /// rather than a length of this file's: a text of the same length in plain
  /// letters says whether the length is what is wrong.
  _PassphraseProblem? get passphraseProblem {
    final length = passphrase.text.length;
    if (passphraseReads) return null;
    if (HotspotService.isValidPassphrase('a' * length)) {
      return _PassphraseProblem.characters;
    }
    return length < _shortestReading
        ? _PassphraseProblem.tooShort
        : _PassphraseProblem.tooLong;
  }

  bool get changed =>
      name.text != _stored.name ||
      passphrase.text != _stored.passphrase ||
      band != _stored.band;

  bool get canSave => changed && nameReads && passphraseReads;

  /// The shortest length the service takes, found by asking it.
  static final int _shortestReading = () {
    var length = 1;
    while (!HotspotService.isValidPassphrase('a' * length)) {
      length++;
    }
    return length;
  }();

  @override
  void dispose() {
    name.dispose();
    passphrase.dispose();
    super.dispose();
  }
}

class _NetworkBody extends StatefulWidget {
  const _NetworkBody({required this.draft, required this.bands});

  final _NetworkDraft draft;
  final List<HotspotBandChoice> bands;

  @override
  State<_NetworkBody> createState() => _NetworkBodyState();
}

class _NetworkBodyState extends State<_NetworkBody> {
  /// A value is judged once its field has been left, and then on every
  /// keystroke until it reads.
  bool _nameJudged = false;
  bool _passphraseJudged = false;

  late final FocusNode _nameFocus = FocusNode()..addListener(_onNameFocus);
  late final FocusNode _passphraseFocus =
      FocusNode()..addListener(_onPassphraseFocus);

  void _onNameFocus() {
    if (!_nameFocus.hasFocus && !_nameJudged) {
      setState(() => _nameJudged = true);
    }
  }

  void _onPassphraseFocus() {
    if (!_passphraseFocus.hasFocus && !_passphraseJudged) {
      setState(() => _passphraseJudged = true);
    }
  }

  @override
  void dispose() {
    _nameFocus
      ..removeListener(_onNameFocus)
      ..dispose();
    _passphraseFocus
      ..removeListener(_onPassphraseFocus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.hotspot;
    final draft = widget.draft;

    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final nameBad = _nameJudged && !draft.nameReads;
        final passphraseBad = _passphraseJudged && !draft.passphraseReads;
        // A value that does not read is shown, so the user sees what to fix.
        final revealed = draft.shown || passphraseBad;

        return GlitchSettingsGroup(
          children: [
            GlitchSettingsValueRow(
              label: labels.name,
              control: true,
              child: GlitchField(
                type: GlitchFieldType.appInput,
                controller: draft.name,
                focusNode: _nameFocus,
                autofocus: true,
                tone: nameBad ? GlitchFieldTone.error : GlitchFieldTone.none,
              ),
            ),
            GlitchSettingsValueRow(
              label: labels.password,
              control: true,
              actions: [
                GlitchButton.icon(
                  // The password's eye is drawn as what pressing it does, the
                  // reverse of an address's, which shows what it is now.
                  icon:
                      revealed
                          ? tokens.icons.addressMasked
                          : tokens.icons.addressShown,
                  semanticLabel:
                      revealed ? labels.hidePassword : labels.showPassword,
                  onPressed: () => draft.shown = !revealed,
                ),
                GlitchButton.icon(
                  icon: tokens.icons.refresh,
                  semanticLabel: labels.newPassword,
                  onPressed: () {
                    draft.passphrase.text = mintHotspotPassphrase();
                    draft.shown = true;
                  },
                ),
                GlitchButton.icon(
                  icon: tokens.icons.copy,
                  semanticLabel: context.t.accessibility.copy,
                  confirmsCopy: true,
                  onPressed:
                      () => Clipboard.setData(
                        ClipboardData(text: draft.passphrase.text),
                      ),
                ),
              ],
              child: GlitchField(
                type: GlitchFieldType.config,
                controller: draft.passphrase,
                focusNode: _passphraseFocus,
                singleValue: true,
                obscured: !revealed,
                minLines: 1,
                tone:
                    passphraseBad
                        ? GlitchFieldTone.error
                        : GlitchFieldTone.none,
                message:
                    passphraseBad
                        ? _passphraseMessage(context.t, draft.passphraseProblem)
                        : '',
              ),
            ),
            if (widget.bands.length > 1)
              GlitchSettingsRow(
                label: labels.band,
                control: GlitchSegmented<HotspotBandChoice>(
                  plate: true,
                  options: [
                    for (final band in widget.bands)
                      GlitchSegment(
                        value: band,
                        label: context.t.hotspotBand(band),
                      ),
                  ],
                  selected: draft.band,
                  onSelected: draft.chooseBand,
                ),
              ),
          ],
        );
      },
    );
  }

  /// The words a problem is named in. Only a short password has them so far:
  /// a name that is empty or too long, and a password that is too long or holds
  /// characters the adapter does not take, show the error ring and no words
  /// until the copywriter's keys arrive (B-0486) — add them to these switches.
  static String _passphraseMessage(
    Translations labels,
    _PassphraseProblem? problem,
  ) => switch (problem) {
    _PassphraseProblem.tooShort => labels.hotspot.passwordShort,
    _PassphraseProblem.tooLong || _PassphraseProblem.characters || null => '',
  };
}
