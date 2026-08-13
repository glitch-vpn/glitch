// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// The URI schemes the app answers as deep links: its own (`glitchvpn`, which
/// the installer registers, and its short form) and the two it imports from.
/// Every peeler reads this one set, so a new scheme is learned in a single
/// place rather than in each carrier that forgot it.
const deepLinkSchemes = {'glitchvpn', 'glitch', 'happ', 'incy'};
