// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// K12's columns, which the head and every line share. Ping, protocol and
/// updated keep a fixed width, so a ping stays under «Ping» whatever the name;
/// the server column takes what the table's width leaves.
class TableColumns {
  static const ping = 56.0;
  static const protocol = 120.0;
  static const updated = 80.0;

  /// The least the server column keeps before the table gives up its width.
  static const serverMinimum = 80.0;
}
