// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// What puts a notice on the system's shade. A sweep of the subscriptions, in
/// the interface or in the background, records notices and then asks this to
/// post what it made; the platform supplies the implementation.
abstract interface class NoticePusher {
  /// Posts each notice no push has been decided for, but those an open update
  /// holds (`NoticeHolds`), and records that it was
  /// decided (`NoticeRepository.markPushed`). A notice is recorded without a
  /// post while the app is on screen, while its provider's switch is off, and
  /// while the launcher is disguised.
  Future<void> push();

  /// Makes the system's channels for the notices, in the stored language, or
  /// renames them after the language changed.
  Future<void> syncChannels();

  /// Takes the posted notifications of [noticeIds] down: reading, dismissing
  /// or withdrawing a notice cancels its push.
  Future<void> cancel(Iterable<int> noticeIds);
}
