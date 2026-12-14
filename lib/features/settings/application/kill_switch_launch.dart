// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/windows_tray_settings.dart';
import '../../../core/result.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/vpn/traffic_block.dart';
import '../../../data/vpn/windows_kill_switch.dart';

part 'kill_switch_launch.g.dart';

/// Turns Launch at sign-in on with the kill switch, so the General row reads
/// on. Windows keeps that choice as the current user's Run entry. The result
/// is the write's.
@Riverpod(keepAlive: true)
Future<Result<void, RepositoryFailure>> Function() killSwitchLaunchAtSignIn(
  Ref ref,
) {
  final preferences = ref.watch(windowsTrayPreferencesProvider.notifier);
  return () async {
    // The General row's first read can still be in flight. Writing before it
    // lands lets that read put Launch at sign-in back to off. A failed read
    // still writes.
    await ref
        .read(windowsTrayPreferencesProvider.future)
        .then((_) {}, onError: (Object _, StackTrace _) {});
    return preferences.set(WindowsTraySwitch.launchAtSignIn, true);
  };
}

/// Turns the kill switch on, and when the service takes that, turns Launch
/// at sign-in on with it. The returned write result is how that ended. The
/// switch itself stays whatever the service reports.
Future<
  ({TrafficBlockAnswer answer, Result<void, RepositoryFailure>? launchAtSignIn})
>
turnOnKillSwitch(ProviderContainer container) async {
  final answer =
      await container.read(windowsKillSwitchProvider.notifier).turnOn();
  if (answer != TrafficBlockAnswer.applied) {
    return (answer: answer, launchAtSignIn: null);
  }
  return (
    answer: answer,
    launchAtSignIn: await container.read(killSwitchLaunchAtSignInProvider)(),
  );
}
