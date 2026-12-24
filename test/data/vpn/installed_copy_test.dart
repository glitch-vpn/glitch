// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/installed_copy.dart';

void main() {
  test('the program is read out of a service\'s command line', () {
    for (final (command, executable) in [
      (
        r'"C:\Program Files\Glitch VPN\s.exe" run',
        r'C:\Program Files\Glitch VPN\s.exe',
      ),
      (r'C:\Glitch\s.exe', r'C:\Glitch\s.exe'),
      (
        r'C:\Program Files\Glitch VPN\s.EXE run',
        r'C:\Program Files\Glitch VPN\s.EXE',
      ),
    ]) {
      expect(executableOf(command), executable);
    }
  });

  test('the installed copy is asked of the system, whatever it answers', () {
    expect(installedCopyPath(), anyOf(isNull, endsWith('.exe')));
  });
}
