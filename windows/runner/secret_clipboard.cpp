// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#include "secret_clipboard.h"

#include <cstring>

namespace {

// Windows looks for the format's name alone, whatever its content.
constexpr wchar_t kKeptOutOfHistoryFormat[] =
    L"ExcludeClipboardContentFromMonitorProcessing";

bool PutOnClipboard(UINT format, const void* content, size_t size) {
  const HGLOBAL memory = ::GlobalAlloc(GMEM_MOVEABLE, size);
  if (!memory) return false;
  void* const target = ::GlobalLock(memory);
  if (target) {
    std::memcpy(target, content, size);
    ::GlobalUnlock(memory);
    // The clipboard owns the memory once it has taken it.
    if (::SetClipboardData(format, memory)) return true;
  }
  ::GlobalFree(memory);
  return false;
}

}  // namespace

bool CopySecretToClipboard(HWND owner, const std::string& text) {
  const int length = static_cast<int>(text.size());
  const int units =
      ::MultiByteToWideChar(CP_UTF8, 0, text.data(), length, nullptr, 0);
  if (length > 0 && units == 0) return false;
  std::wstring wide(units, L'\0');
  ::MultiByteToWideChar(CP_UTF8, 0, text.data(), length, wide.data(), units);

  const UINT kept_out_format = ::RegisterClipboardFormatW(kKeptOutOfHistoryFormat);
  if (!kept_out_format || !::OpenClipboard(owner)) return false;
  const DWORD mark = 1;
  // The mark goes first, so the text is never there without it.
  const bool copied = ::EmptyClipboard() &&
                      PutOnClipboard(kept_out_format, &mark, sizeof(mark)) &&
                      PutOnClipboard(CF_UNICODETEXT, wide.c_str(),
                                     (wide.size() + 1) * sizeof(wchar_t));
  ::CloseClipboard();
  return copied;
}
