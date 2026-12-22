// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#ifndef RUNNER_PORT_LISTENERS_H_
#define RUNNER_PORT_LISTENERS_H_

// Before windows.h, which brings an older one: this header goes first.
#include <winsock2.h>
#include <ws2ipdef.h>

#include <iphlpapi.h>

#include <algorithm>
#include <cstdlib>
#include <iterator>

// Whether the listener of a row of Windows' tables answers at 127.0.0.1:|port|.
// The tables keep addresses and ports in network order.

inline bool AnswersAtLoopback(const MIB_TCPROW_OWNER_PID& row, int port) {
  constexpr DWORD kLoopback = 0x0100007F;
  return _byteswap_ushort(static_cast<unsigned short>(row.dwLocalPort)) == port &&
         (row.dwLocalAddr == kLoopback || row.dwLocalAddr == INADDR_ANY);
}

// Only one on every address can take IPv4 too. The table does not say whether it
// does, so it counts.
inline bool AnswersAtLoopback(const MIB_TCP6ROW_OWNER_PID& row, int port) {
  return _byteswap_ushort(static_cast<unsigned short>(row.dwLocalPort)) == port &&
         std::all_of(std::begin(row.ucLocalAddr), std::end(row.ucLocalAddr),
                     [](UCHAR byte) { return byte == 0; });
}

#endif  // RUNNER_PORT_LISTENERS_H_
