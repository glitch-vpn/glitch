// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// F14's numbers. The scrim moves with whichever container it belongs to.
abstract final class GlitchContainerMotion {
  static const sheetIn = Duration(milliseconds: 300);
  static const sheetOut = Duration(milliseconds: 200);
  static const sheetSettle = Duration(milliseconds: 200);

  /// How long a panel, a step or a field filled by a link from outside takes
  /// no input after its transition has ended, so that a tap meant for what
  /// stood there is not taken by what arrived.
  static const externalInputGuard = Duration(milliseconds: 500);

  /// The longest the hold waits for the platform thread's answer to its
  /// ordering round trip before it ends anyway. The answer normally comes
  /// within a frame or two, behind whatever input was already queued; a build
  /// that blocks the UI thread for a second or two delays it by as much, and
  /// the bound only keeps a lost answer from taking input away for good.
  static const externalInputBarrierTimeout = Duration(seconds: 2);

  /// A step of a stepper: the body crossfades and the height follows.
  static const step = Duration(milliseconds: 200);
  static const drawer = Duration(milliseconds: 200);
  static const dialogIn = Duration(milliseconds: 200);
  static const dialogOut = Duration(milliseconds: 150);

  static const dialogScaleFrom = 0.96;

  /// A swipe leaves past this share of the panel's height, or at this speed
  /// whatever the distance. The speed is Flutter's own bottom sheet's.
  static const swipeDismissShare = 0.3;
  static const swipeDismissVelocity = 700.0;
}
