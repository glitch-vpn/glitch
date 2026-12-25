// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#ifndef RUNNER_KILL_SWITCH_BLOCK_H_
#define RUNNER_KILL_SWITCH_BLOCK_H_

// Before windows.h, which would bring the older winsock.h.
#include <winsock2.h>

#include <optional>

// What Windows does with a TCP connect to an outside address. A UDP one is not
// refused under the block.
enum class OutsideConnect { kAllowed, kRefused, kNoAnswer };

// Reads the error a connect ended with, 0 where it had none.
OutsideConnect OutsideConnectOf(int error);

// Connects to |address| and closes. Windows refuses a blocked connect at once,
// so one still open at the limit was let out.
OutsideConnect TryConnect(const sockaddr* address, int size);

// Whether the kill switch's block holds the internet, or nullopt when nothing
// shows it. `sublayer` is what the filtering engine answers for the sublayer
// that the core installs with its filters. A refusal alone may be another
// firewall's, and the sublayer alone may hold filters that Windows disabled
// because the service does not start by itself. |connect| is called only where
// the sublayer is installed.
std::optional<bool> BlockHolds(DWORD sublayer, OutsideConnect (*connect)());

// What the filtering engine answers for a sublayer's key. Unelevated, one that
// is there is refused with ERROR_ACCESS_DENIED, and one that is not is still
// FWP_E_SUBLAYER_NOT_FOUND.
DWORD LookUpSublayer(const GUID& key);

// Asks Windows both, the sublayer first: only where it is installed is anything
// connected, to an address that is nobody's. It changes nothing, needs no
// rights and may take the connect's limit, so not on the window's thread.
std::optional<bool> KillSwitchBlockHolds();

#endif  // RUNNER_KILL_SWITCH_BLOCK_H_
