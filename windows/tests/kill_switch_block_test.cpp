// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#include "kill_switch_block.h"

#include <fwpmu.h>

#include <cstdio>
#include <cstdlib>
#include <optional>

namespace {

int failures = 0;

#define EXPECT(condition)                                                     \
  do {                                                                        \
    if (!(condition)) {                                                       \
      ++failures;                                                             \
      std::printf("%s:%d: %s: %s\n", __FILE__, __LINE__, __func__, #condition); \
    }                                                                         \
  } while (false)

constexpr DWORD kMissing = static_cast<DWORD>(FWP_E_SUBLAYER_NOT_FOUND);

void ARefusalIsTheKillSwitchsOnlyWithItsSublayer() {
  EXPECT(BlockHolds(OutsideConnect::kRefused, ERROR_ACCESS_DENIED) == true);
  EXPECT(BlockHolds(OutsideConnect::kRefused, ERROR_SUCCESS) == true);
  EXPECT(BlockHolds(OutsideConnect::kRefused, kMissing) == false);
}

void AnInstalledBlockThatLetsOutDoesNotHold() {
  EXPECT(BlockHolds(OutsideConnect::kAllowed, ERROR_ACCESS_DENIED) == false);
}

void WhatNothingShowsIsNotAnswered() {
  EXPECT(BlockHolds(OutsideConnect::kNoAnswer, ERROR_ACCESS_DENIED) ==
         std::nullopt);
  EXPECT(BlockHolds(OutsideConnect::kNoAnswer, kMissing) == false);
  EXPECT(BlockHolds(OutsideConnect::kRefused, ERROR_NOT_READY) == std::nullopt);
}

// Windows' own sublayer stands for an installed one. This only reads.
void WindowsTellsASublayerFromNone() {
  const DWORD present = LookUpSublayer(FWPM_SUBLAYER_UNIVERSAL);
  EXPECT(present == ERROR_SUCCESS || present == ERROR_ACCESS_DENIED);
  constexpr GUID kNobodys = {
      0x3f0a6f52, 0x7d1c, 0x4c1e, {0x8b, 0x35, 0x5a, 0x90, 0x11, 0x6e, 0x24, 0xd7}};
  EXPECT(LookUpSublayer(kNobodys) == kMissing);
}

void OnlyAnAccessErrorIsARefusal() {
  EXPECT(OutsideConnectOf(WSAEACCES) == OutsideConnect::kRefused);
  EXPECT(OutsideConnectOf(WSAETIMEDOUT) == OutsideConnect::kAllowed);
  EXPECT(OutsideConnectOf(WSAENETUNREACH) == OutsideConnect::kNoAnswer);
}

// This machine's own loopback stands for an outside that lets a connect out,
// with somebody listening and with nobody.
void AConnectThatGoesOutIsAllowed() {
  WSADATA data;
  EXPECT(::WSAStartup(MAKEWORD(2, 2), &data) == 0);
  const SOCKET listener = ::socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
  sockaddr_in address = {};
  address.sin_family = AF_INET;
  address.sin_addr.s_addr = ::htonl(INADDR_LOOPBACK);
  int size = sizeof(address);
  auto* generic = reinterpret_cast<sockaddr*>(&address);
  EXPECT(::bind(listener, generic, size) == 0);
  EXPECT(::getsockname(listener, generic, &size) == 0);
  EXPECT(TryConnect(generic, size) == OutsideConnect::kAllowed);
  EXPECT(::listen(listener, 1) == 0);
  EXPECT(TryConnect(generic, size) == OutsideConnect::kAllowed);
  ::closesocket(listener);
  ::WSACleanup();
}

}  // namespace

int main() {
  ARefusalIsTheKillSwitchsOnlyWithItsSublayer();
  AnInstalledBlockThatLetsOutDoesNotHold();
  WhatNothingShowsIsNotAnswered();
  WindowsTellsASublayerFromNone();
  OnlyAnAccessErrorIsARefusal();
  AConnectThatGoesOutIsAllowed();
  std::printf(failures ? "%d failed\n" : "All passed\n", failures);
  return failures ? EXIT_FAILURE : EXIT_SUCCESS;
}
