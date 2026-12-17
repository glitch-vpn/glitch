// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#ifndef RUNNER_SYSTEM_PROXY_WINDOWS_H_
#define RUNNER_SYSTEM_PROXY_WINDOWS_H_

#include <optional>
#include <string>
#include <vector>

#include "system_proxy.h"

// SystemProxy over this account's own settings.
ProxyResult PointSystemProxy(int port);
ProxyResult RestoreSystemProxy();

// The exit code of a process started with one of the system proxy's switches,
// which shows no window; nullopt for any other start.
std::optional<int> RunSystemProxySwitch(const std::vector<std::string>& arguments);

#endif  // RUNNER_SYSTEM_PROXY_WINDOWS_H_
