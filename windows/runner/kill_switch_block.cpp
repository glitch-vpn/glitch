// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#include "kill_switch_block.h"

#include <fwpmu.h>
#include <ws2tcpip.h>

namespace {

// `outsideTunnelSublayer` in libglitchcore's
// internal/core/trafficblock_windows.go.
constexpr GUID kKillSwitchSublayer = {
    0x6c1c7b00,
    0x0179,
    0x4a6e,
    {0x91, 0xb0, 0x4e, 0x1d, 0x8a, 0x77, 0xc3, 0x02}};

constexpr timeval kConnectLimit = {1, 0};

// The addresses are the documentation's (RFC 5737, RFC 3849). A machine may
// have one family alone.
OutsideConnect ConnectOutside() {
  WSADATA data;
  if (::WSAStartup(MAKEWORD(2, 2), &data) != 0) {
    return OutsideConnect::kNoAnswer;
  }
  sockaddr_in v4 = {};
  v4.sin_family = AF_INET;
  v4.sin_port = ::htons(443);
  ::InetPtonW(AF_INET, L"192.0.2.1", &v4.sin_addr);
  sockaddr_in6 v6 = {};
  v6.sin6_family = AF_INET6;
  v6.sin6_port = ::htons(443);
  ::InetPtonW(AF_INET6, L"2001:db8::1", &v6.sin6_addr);

  OutsideConnect outside =
      TryConnect(reinterpret_cast<const sockaddr*>(&v4), sizeof(v4));
  if (outside == OutsideConnect::kNoAnswer) {
    outside = TryConnect(reinterpret_cast<const sockaddr*>(&v6), sizeof(v6));
  }
  ::WSACleanup();
  return outside;
}

}  // namespace

OutsideConnect OutsideConnectOf(int error) {
  switch (error) {
    case 0:
    case WSAECONNREFUSED:
    case WSAECONNRESET:
    case WSAETIMEDOUT:
      return OutsideConnect::kAllowed;
    case WSAEACCES:
      return OutsideConnect::kRefused;
    default:
      return OutsideConnect::kNoAnswer;
  }
}

OutsideConnect TryConnect(const sockaddr* address, int size) {
  const SOCKET socket = ::socket(address->sa_family, SOCK_STREAM, IPPROTO_TCP);
  if (socket == INVALID_SOCKET) return OutsideConnect::kNoAnswer;
  u_long nonblocking = 1;
  ::ioctlsocket(socket, FIONBIO, &nonblocking);
  int error =
      ::connect(socket, address, size) == 0 ? 0 : ::WSAGetLastError();
  if (error == WSAEWOULDBLOCK) {
    fd_set connected;
    FD_ZERO(&connected);
    FD_SET(socket, &connected);
    fd_set failed = connected;
    error = 0;
    if (::select(0, nullptr, &connected, &failed, &kConnectLimit) > 0) {
      int length = sizeof(error);
      ::getsockopt(socket, SOL_SOCKET, SO_ERROR,
                   reinterpret_cast<char*>(&error), &length);
    }
  }
  ::closesocket(socket);
  return OutsideConnectOf(error);
}

std::optional<bool> BlockHolds(OutsideConnect outside, DWORD sublayer) {
  if (outside == OutsideConnect::kAllowed ||
      sublayer == static_cast<DWORD>(FWP_E_SUBLAYER_NOT_FOUND)) {
    return false;
  }
  const bool installed =
      sublayer == ERROR_SUCCESS || sublayer == ERROR_ACCESS_DENIED;
  if (installed && outside == OutsideConnect::kRefused) return true;
  return std::nullopt;
}

DWORD LookUpSublayer(const GUID& key) {
  HANDLE engine = nullptr;
  const DWORD opened = ::FwpmEngineOpen0(nullptr, RPC_C_AUTHN_WINNT, nullptr,
                                         nullptr, &engine);
  // Not the sublayer's own refusal, which says that it is there.
  if (opened != ERROR_SUCCESS) return ERROR_NOT_READY;
  FWPM_SUBLAYER0* sublayer = nullptr;
  const DWORD answer = ::FwpmSubLayerGetByKey0(engine, &key, &sublayer);
  if (sublayer != nullptr) {
    ::FwpmFreeMemory0(reinterpret_cast<void**>(&sublayer));
  }
  ::FwpmEngineClose0(engine);
  return answer;
}

std::optional<bool> KillSwitchBlockHolds() {
  const DWORD sublayer = LookUpSublayer(kKillSwitchSublayer);
  if (sublayer == static_cast<DWORD>(FWP_E_SUBLAYER_NOT_FOUND)) return false;
  return BlockHolds(ConnectOutside(), sublayer);
}
