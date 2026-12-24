// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// The two engines of the app that can prepare geo files at the same time: the
/// interface, and the one Android starts for the tile or an always-on VPN when
/// no interface is up. They share the database and the cache folder and cannot
/// see what the other is at.
///
/// Each has version folders of its own under [folder], so neither sweeps what the
/// other is about to use. All the rest the interface writes and the other reads,
/// but for the engine that refused a file, which either records.
enum GeoFileOwner {
  interface('geo'),
  systemStart('geo/system_start');

  const GeoFileOwner(this.folder);

  /// Under the app's cache.
  final String folder;
}
