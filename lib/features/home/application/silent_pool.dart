// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

part of 'home_notifier.dart';

@riverpod
class SilentPool extends _$SilentPool {
  DateTime? _retry;
  ServerSelection? _choice;

  @override
  void build() {
    final attempt = ref;
    final choice = ref.watch(homeControllerProvider.select((s) => s.selection));
    final phase = ref.watch(connectionPhaseProvider);
    final offline = ref.watch(deviceOfflineProvider);
    final up = ref.watch(reportedStatsProvider.select((s) => s?.linkUp));
    if (up == true || offline || choice != _choice) _retry = null;
    if (phase == ConnectionPhase.disconnected) _retry = null;
    _choice = choice;
    if (offline || choice == null || choice is SelectedServer) return;
    if (phase != ConnectionPhase.connected) return;
    if (!ref.watch(linkLostProvider)) return;

    final now = ref.read(clockProvider);
    final wait = _retry?.difference(now()) ?? const Duration(seconds: 10);
    final timer = Timer(wait, () async {
      final home = attempt.read(homeControllerProvider.notifier);
      final answered = await home.othersAnswer(attempt);
      if (!attempt.mounted) return;
      _retry = now().add(const Duration(minutes: 5));
      if (answered) {
        await home.reconnectForChange(keepsRules: true, whileSilent: true);
      }
      if (attempt.mounted) attempt.invalidateSelf();
    });
    ref.onDispose(timer.cancel);
  }
}
