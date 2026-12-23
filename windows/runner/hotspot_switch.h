// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#ifndef RUNNER_HOTSPOT_SWITCH_H_
#define RUNNER_HOTSPOT_SWITCH_H_

#include <optional>
#include <string>
#include <vector>

// The exit code of a process started with the switch the uninstaller runs to stop
// the hotspot, which shows no window; nullopt for any other start.
std::optional<int> RunHotspotSwitch(const std::vector<std::string>& arguments);

#endif  // RUNNER_HOTSPOT_SWITCH_H_
