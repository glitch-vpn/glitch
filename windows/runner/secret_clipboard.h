// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#ifndef RUNNER_SECRET_CLIPBOARD_H_
#define RUNNER_SECRET_CLIPBOARD_H_

#include <windows.h>

#include <string>

// Copies UTF-8 text so that Windows leaves it out of the clipboard's history
// (Win+V) and of its sync with the person's other devices. False when the
// clipboard did not take it.
bool CopySecretToClipboard(HWND owner, const std::string& text);

#endif  // RUNNER_SECRET_CLIPBOARD_H_
