#include "utils.h"

#include <flutter_windows.h>
#include <io.h>
#include <stdio.h>
#include <windows.h>

#include <filesystem>
#include <iostream>

namespace {

constexpr wchar_t kExtendedPathPrefix[] = L"\\\\?\\";
constexpr wchar_t kExtendedUncPrefix[] = L"\\\\?\\UNC\\";

std::wstring WithoutExtendedPrefix(const std::wstring& path) {
  if (path.find(kExtendedUncPrefix) == 0) {
    return L"\\\\" + path.substr(ARRAYSIZE(kExtendedUncPrefix) - 1);
  }
  if (path.find(kExtendedPathPrefix) == 0) {
    return path.substr(ARRAYSIZE(kExtendedPathPrefix) - 1);
  }
  return path;
}

std::wstring ResolveFilePath(const std::wstring& path) {
  const HANDLE file = CreateFileW(
      ExtendedLengthPath(path).c_str(), FILE_READ_ATTRIBUTES,
      FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE, nullptr,
      OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
  if (file == INVALID_HANDLE_VALUE) return WithoutExtendedPrefix(path);

  const DWORD required = GetFinalPathNameByHandleW(
      file, nullptr, 0, FILE_NAME_NORMALIZED | VOLUME_NAME_DOS);
  std::wstring final_path(required, L'\0');
  const DWORD length =
      required == 0 ? 0
                    : GetFinalPathNameByHandleW(
                          file, final_path.data(), required,
                          FILE_NAME_NORMALIZED | VOLUME_NAME_DOS);
  CloseHandle(file);
  if (length == 0 || length >= required) return WithoutExtendedPrefix(path);
  final_path.resize(length);
  return WithoutExtendedPrefix(final_path);
}

std::wstring ResolveExecutablePath() {
  std::wstring path(MAX_PATH, L'\0');
  for (;;) {
    const DWORD length = GetModuleFileNameW(
        nullptr, path.data(), static_cast<DWORD>(path.size()));
    if (length == 0) return {};
    if (length < path.size()) {
      path.resize(length);
      return ResolveFilePath(path);
    }
    path.resize(path.size() * 2);
  }
}

}  // namespace

void CreateAndAttachConsole() {
  if (::AllocConsole()) {
    FILE *unused;
    if (freopen_s(&unused, "CONOUT$", "w", stdout)) {
      _dup2(_fileno(stdout), 1);
    }
    if (freopen_s(&unused, "CONOUT$", "w", stderr)) {
      _dup2(_fileno(stdout), 2);
    }
    std::ios::sync_with_stdio();
    FlutterDesktopResyncOutputStreams();
  }
}

std::wstring ExecutablePath() {
  static const auto path = ResolveExecutablePath();
  return path;
}

std::wstring ExtendedLengthPath(const std::wstring& path) {
  if (path.size() < MAX_PATH || path.find(kExtendedPathPrefix) == 0) return path;
  if (path.find(L"\\\\") == 0) return kExtendedUncPrefix + path.substr(2);
  return kExtendedPathPrefix + path;
}

const std::wstring& PortableDataDirectory() {
  static const auto directory = []() -> std::wstring {
    const auto executable = ExecutablePath();
    if (executable.empty()) return {};
    const auto folder = std::filesystem::path(executable).parent_path();
    std::error_code error;
    // Same names as lib/data/app_folders.dart, .github/workflows/release.yml,
    // and installer/inno/glitch_vpn.iss.
    const auto marker = ExtendedLengthPath((folder / L"portable").wstring());
    if (!std::filesystem::is_regular_file(marker, error)) {
      return {};
    }
    return (folder / L"userdata").wstring();
  }();
  return directory;
}

std::wstring ShortExecutablePath(const std::wstring& executable) {
  wchar_t path[MAX_PATH + ARRAYSIZE(kExtendedUncPrefix)];
  const DWORD length = GetShortPathNameW(
      ExtendedLengthPath(executable).c_str(), path, ARRAYSIZE(path));
  return length > 0 && length < ARRAYSIZE(path)
             ? WithoutExtendedPrefix(std::wstring(path, length))
             : std::wstring{};
}

bool SameExecutablePath(const std::wstring& first, const std::wstring& second) {
  if (first.empty() || second.empty()) return false;
  const auto matches = [](const std::wstring& left, const std::wstring& right) {
    return CompareStringOrdinal(left.c_str(), -1, right.c_str(), -1, TRUE) ==
           CSTR_EQUAL;
  };
  if (matches(first, second) || matches(ResolveFilePath(first), second)) {
    return true;
  }
  const auto first_short_path = ShortExecutablePath(first);
  const auto second_short_path = ShortExecutablePath(second);
  return !first_short_path.empty() && !second_short_path.empty() &&
         matches(first_short_path, second_short_path);
}

std::wstring SignInCommand(const std::wstring& executable,
                           const std::wstring& argument) {
  if (executable.empty()) return {};

  const auto command_for = [&argument](const std::wstring& path) {
    auto command = L"\"" + path + L"\" " + argument;
    if (command.size() > kRunCommandLimit &&
        path.find_first_of(L" \t") == std::wstring::npos) {
      command = path + L" " + argument;
    }
    return command;
  };
  auto command = command_for(executable);
  if (command.size() <= kRunCommandLimit) return command;

  // The limit is on the whole command, not just the executable path.
  const auto short_path = ShortExecutablePath(executable);
  if (short_path.empty()) return {};
  command = command_for(short_path);
  return command.size() <= kRunCommandLimit ? command : std::wstring{};
}

std::vector<std::string> GetCommandLineArguments() {
  // Convert the UTF-16 command line arguments to UTF-8 for the Engine to use.
  int argc;
  wchar_t** argv = ::CommandLineToArgvW(::GetCommandLineW(), &argc);
  if (argv == nullptr) {
    return std::vector<std::string>();
  }

  std::vector<std::string> command_line_arguments;

  // Skip the first argument as it's the binary name.
  for (int i = 1; i < argc; i++) {
    command_line_arguments.push_back(Utf8FromUtf16(argv[i]));
  }

  ::LocalFree(argv);

  return command_line_arguments;
}

std::string Utf8FromUtf16(const wchar_t* utf16_string) {
  if (utf16_string == nullptr) {
    return std::string();
  }
  unsigned int target_length = ::WideCharToMultiByte(
      CP_UTF8, WC_ERR_INVALID_CHARS, utf16_string,
      -1, nullptr, 0, nullptr, nullptr)
    -1; // remove the trailing null character
  int input_length = (int)wcslen(utf16_string);
  std::string utf8_string;
  if (target_length == 0 || target_length > utf8_string.max_size()) {
    return utf8_string;
  }
  utf8_string.resize(target_length);
  int converted_length = ::WideCharToMultiByte(
      CP_UTF8, WC_ERR_INVALID_CHARS, utf16_string,
      input_length, utf8_string.data(), target_length, nullptr, nullptr);
  if (converted_length == 0) {
    return std::string();
  }
  return utf8_string;
}
