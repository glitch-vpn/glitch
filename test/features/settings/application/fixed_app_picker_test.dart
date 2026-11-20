// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/vpn/installed_apps_source.dart';
import 'package:glitch_vpn/features/settings/application/app_picker_controller.dart';

import '../../../support/fixed_app_picker.dart';

const _chrome = PickableApp(
  value: 'com.android.chrome',
  label: 'Google Chrome',
  subtitle: 'com.android.chrome',
  iconKey: 'com.android.chrome',
);
const _telegram = PickableApp(
  value: 'org.telegram.messenger',
  label: 'Telegram',
  subtitle: 'org.telegram.messenger',
  iconKey: 'org.telegram.messenger',
);

void main() {
  group('a fixed app picker', () {
    test('opens on the rows it was given', () {
      final opened = _open(() => FixedAppPicker(const [_chrome, _telegram]));

      expect(_valuesOf(opened.container), [
        'com.android.chrome',
        'org.telegram.messenger',
      ]);
      expect(opened.hostReads(), 0);
    });

    test('a search narrows those rows and a blank one restores them', () async {
      final art = Uint8List.fromList(const [9, 8, 7]);
      final opened = _open(
        () => FixedAppPicker(
          const [_chrome, _telegram],
          icons: {_telegram.iconKey: art},
        ),
      );

      opened.container
          .read(appPickerControllerProvider.notifier)
          .search('TELE');
      final narrowed =
          opened.container.read(appPickerControllerProvider) as AppPickerReady;
      expect(_valuesOf(opened.container), ['org.telegram.messenger']);
      expect(narrowed.icons[_telegram.iconKey], art);

      opened.container
          .read(appPickerControllerProvider.notifier)
          .search('messenger');
      expect(_valuesOf(opened.container), ['org.telegram.messenger']);

      opened.container.read(appPickerControllerProvider.notifier).search('   ');
      expect(_valuesOf(opened.container), [
        'com.android.chrome',
        'org.telegram.messenger',
      ]);

      await Future<void>.delayed(const Duration(milliseconds: 300));
      await pumpEventQueue();
      expect(opened.hostReads(), 0);
      expect(_valuesOf(opened.container), [
        'com.android.chrome',
        'org.telegram.messenger',
      ]);
    });

    test('a search leaves a picker with no listing as it is', () async {
      final opened = _open(
        () => FixedAppPicker.unavailable(const InstalledAppsUnsupported()),
      );

      opened.container
          .read(appPickerControllerProvider.notifier)
          .search('tele');
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await pumpEventQueue();

      expect(
        (opened.container.read(appPickerControllerProvider)
                as AppPickerUnavailable)
            .failure,
        isA<InstalledAppsUnsupported>(),
      );
      expect(opened.hostReads(), 0);
    });

    test('a search leaves a loading picker as it is', () async {
      final opened = _open(FixedAppPicker.loading);

      opened.container
          .read(appPickerControllerProvider.notifier)
          .search('tele');
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await pumpEventQueue();

      expect(
        opened.container.read(appPickerControllerProvider),
        isA<AppPickerLoading>(),
      );
      expect(opened.hostReads(), 0);
    });
  });
}

({ProviderContainer container, int Function() hostReads}) _open(
  FixedAppPicker Function() create,
) {
  var hostReads = 0;
  final container = ProviderContainer(
    overrides: [
      appPickerControllerProvider.overrideWith(create),
      installedAppsSourceProvider.overrideWith((ref) {
        hostReads++;
        throw StateError('the fixed picker read the installed-apps source');
      }),
    ],
  );
  addTearDown(container.dispose);
  container.listen(appPickerControllerProvider, (_, _) {});
  return (container: container, hostReads: () => hostReads);
}

List<String> _valuesOf(ProviderContainer container) => [
  for (final app
      in (container.read(appPickerControllerProvider) as AppPickerReady).apps)
    app.value,
];
