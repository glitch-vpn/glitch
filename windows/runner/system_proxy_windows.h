// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#ifndef RUNNER_SYSTEM_PROXY_WINDOWS_H_
#define RUNNER_SYSTEM_PROXY_WINDOWS_H_

#include <functional>
#include <future>
#include <optional>
#include <string>
#include <vector>

#include "system_proxy.h"

// SystemProxy over this account's own settings, for the app itself. Every call
// runs on one thread of its own, in the order made, and |answer| on that thread:
// a call can wait for another process, for Explorer and for Windows.
using SystemProxyAnswer = std::function<void(const ProxyResult&)>;
void PointSystemProxy(int port, SystemProxyAnswer answer);
void RestoreSystemProxy(SystemProxyAnswer answer);

// Calls |taken|, on that thread, when another changes the setting a point made.
void ListenForSystemProxyTaken(std::function<void()> taken);

std::future<void> StartSystemProxyRestore();

// Refuses every point from now on, cuts short the one under way, and restores.
std::future<void> EndSystemProxySession();

// Holds its caller until |restored| or until GetTickCount64 reaches |deadline|. The
// restore goes on after it.
void HoldUntil(const std::future<void>& restored, ULONGLONG deadline);

// The exit code of a process started with one of the system proxy's switches,
// which shows no window; nullopt for any other start.
std::optional<int> RunSystemProxySwitch(const std::vector<std::string>& arguments);

#endif  // RUNNER_SYSTEM_PROXY_WINDOWS_H_
