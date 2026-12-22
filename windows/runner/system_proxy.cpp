// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#include "system_proxy.h"

#include <wininet.h>

#include <algorithm>
#include <cwchar>
#include <set>
#include <utility>

namespace {

// Named also in lib/data/vpn/system_proxy.dart.
constexpr int kRestoreAttempts = 3;
// Windows deletes the sign-in entry within a second of running it.
constexpr int kSignInEntryChecks = 12;

// What programs do not ask the proxy for: this computer, and names without a dot
// (<local>), which are this network's own and mean nothing at the server's end.
// Last, where Windows' own dialogs put it. No pattern of addresses is here:
// Windows matches text and cannot tell an address from a name, while the core can,
// and sends this network's addresses direct itself. 127.0.0.1 is for programs that
// do not skip it by themselves: xray cannot reach it.
constexpr wchar_t kExceptions[] = L"localhost;127.0.0.1;<local>";

// The list of an earlier build, whose setting can still be waiting for its
// restore.
constexpr wchar_t kExceptionsWithAddresses[] =
    L"localhost;127.*;10.*;172.16.*;172.17.*;172.18.*;172.19.*;"
    L"172.20.*;172.21.*;172.22.*;172.23.*;172.24.*;172.25.*;172.26.*;172.27.*;"
    L"172.28.*;172.29.*;172.30.*;172.31.*;192.168.*;169.254.*;<local>";

std::wstring AddressOf(int port) {
  return L"127.0.0.1:" + std::to_wstring(port);
}

ProxySetting SettingFor(int port) {
  return {PROXY_TYPE_DIRECT | PROXY_TYPE_PROXY, AddressOf(port), kExceptions, L""};
}

// The address every entry of the manual proxy in use names. Empty where two differ:
// a point writes one address, so that setting is another program's. Windows' own
// dialogs rewrite it as http://host:port, or as one scheme=host:port per protocol.
std::wstring OnlyAddressIn(const ProxySetting& setting) {
  if (!(setting.flags & PROXY_TYPE_PROXY)) return {};
  std::optional<std::wstring> address;
  size_t start = 0;
  while (start < setting.server.size()) {
    const size_t end =
        std::min(setting.server.find_first_of(L"; ", start), setting.server.size());
    std::wstring entry = setting.server.substr(start, end - start);
    start = end + 1;
    if (entry.empty()) continue;
    if (const auto scheme = entry.find(L'='); scheme != std::wstring::npos) {
      entry.erase(0, scheme + 1);
    }
    if (const auto scheme = entry.find(L"://"); scheme != std::wstring::npos) {
      entry.erase(0, scheme + 3);
    }
    if (!entry.empty() && entry.back() == L'/') entry.pop_back();
    if (address && *address != entry) return {};
    address = std::move(entry);
  }
  return address.value_or(std::wstring());
}

bool PointsAt(const ProxySetting& setting, int port) {
  return OnlyAddressIn(setting) == AddressOf(port);
}

// Whether it names a port of this computer that nothing answers at.
bool PointsAtADeadPort(const ProxySetting& setting, ProxyHost& host) {
  constexpr wchar_t kThisComputer[] = L"127.0.0.1:";
  const auto address = OnlyAddressIn(setting);
  if (address.rfind(kThisComputer, 0) != 0) return false;
  const long port =
      std::wcstol(address.c_str() + std::wcslen(kThisComputer), nullptr, 10);
  return !host.PortIsServed(static_cast<int>(port));
}

// The order and the separators are not the person's edit: Windows' dialogs
// rewrite both when saved as they stand.
std::set<std::wstring> ExceptionsIn(const std::wstring& text) {
  std::set<std::wstring> exceptions;
  size_t start = 0;
  while (start < text.size()) {
    const size_t end = std::min(text.find_first_of(L"; \t\r\n", start), text.size());
    if (end > start) exceptions.insert(text.substr(start, end - start));
    start = end + 1;
  }
  return exceptions;
}

bool AreOurExceptions(const std::wstring& text) {
  const auto exceptions = ExceptionsIn(text);
  return exceptions == ExceptionsIn(kExceptions) ||
         exceptions == ExceptionsIn(kExceptionsWithAddresses);
}

// |before|, with what the person set since Point: a script, automatic detection,
// or an exceptions list that is no longer the one Point wrote.
ProxySetting PutBack(const ProxySetting& now, const ProxySetting& before) {
  ProxySetting result = before;
  result.flags |= now.flags & (PROXY_TYPE_AUTO_PROXY_URL | PROXY_TYPE_AUTO_DETECT);
  if (now.flags & PROXY_TYPE_AUTO_PROXY_URL) result.script = now.script;
  if (!AreOurExceptions(now.exceptions)) {
    result.exceptions = now.exceptions;
  }
  return result;
}

// An address at the app's own port that no record explains was left by a program
// that no longer runs: put back, it would cut the person off.
ProxySetting WithoutDeadAddress(ProxySetting setting, int port) {
  if (!PointsAt(setting, port)) return setting;
  setting.flags = (setting.flags & ~static_cast<DWORD>(PROXY_TYPE_PROXY)) |
                  PROXY_TYPE_DIRECT;
  setting.server.clear();
  setting.exceptions.clear();
  return setting;
}

// Whether |setting| is what a point wrote. Where the record lost its port, it is
// ours at |own_port|, this process's last, or with our exceptions at a port nobody
// serves: another client can write the same exceptions, and its proxy is served.
bool IsOurs(const ProxySetting& setting, const SavedProxy& saved,
            const std::optional<int>& own_port, ProxyHost& host) {
  if (saved.port) return PointsAt(setting, saved.port);
  if (own_port && PointsAt(setting, *own_port)) return true;
  return AreOurExceptions(setting.exceptions) && PointsAtADeadPort(setting, host);
}

// The default connection first. With the others unlisted it is the only one.
std::vector<std::wstring> WithDefault(
    std::optional<std::vector<std::wstring>> dial_up) {
  auto connections = std::move(dial_up).value_or(std::vector<std::wstring>());
  connections.insert(connections.begin(), std::wstring());
  return connections;
}

ProxyResult Failed(DWORD error) { return {ProxyOutcome::kFailed, error}; }

}  // namespace

ProxyResult SystemProxy::Point(int port) {
  if (host_.SessionEnds()) return Failed(ERROR_SHUTDOWN_IN_PROGRESS);
  if (host_.RunsInAnotherAccount()) return {ProxyOutcome::kAnotherAccount};
  if (host_.PolicyForbids()) return {ProxyOutcome::kPolicyForbids};
  // Before the turn and before anything is read, so that nobody waits for
  // Explorer: neither another process nor the person editing the setting.
  if (const DWORD error = host_.StartWatcher()) return Failed(error);
  const auto turn = host_.TakeTurn();
  if (!turn) return Failed(ERROR_LOCK_VIOLATION);
  // Again: both waits can take seconds.
  if (host_.PolicyForbids()) return {ProxyOutcome::kPolicyForbids};

  if (pointed_port_ == port) {
    ProxySetting now;
    if (const DWORD error = settings_.Read(L"", &now)) return Failed(error);
    taken_told_ = !PointsAt(now, port);
    return {taken_told_ ? ProxyOutcome::kNotOurs : ProxyOutcome::kDone};
  }
  // Whoever left it, so that no address of the app is saved as the person's.
  const auto earlier = RestoreWhere([](const ProcessIdentity&) { return true; });
  if (earlier.outcome != ProxyOutcome::kDone &&
      earlier.outcome != ProxyOutcome::kNotOurs) {
    return earlier;
  }

  SavedProxy saved;
  saved.port = port;
  saved.owner = host_.Self();
  std::vector<ConnectionProxy> found;
  for (const auto& connection : WithDefault(host_.DialUpConnections())) {
    ProxySetting now;
    const DWORD error = settings_.Read(connection, &now);
    if (!error) {
      found.push_back({connection, now});
      saved.connections.push_back({connection, WithoutDeadAddress(now, port)});
    } else if (connection.empty()) {
      return Failed(error);
    }
  }

  if (host_.SessionEnds()) return Failed(ERROR_SHUTDOWN_IN_PROGRESS);
  // Windows is pointed only with everything that puts it back in place.
  DWORD error = saved_.Write(saved);
  if (!error) error = PointConnection(found.front(), port);
  for (size_t i = 1; !error && i < found.size(); ++i) {
    const DWORD refusal = PointConnection(found[i], port);
    // Any other error is that connection's alone, which goes past the proxy.
    if (refusal == ERROR_ACCESS_DISABLED_BY_POLICY ||
        refusal == ERROR_SHUTDOWN_IN_PROGRESS) {
      error = refusal;
    }
  }
  if (error) {
    Restore();
    if (error == ERROR_ACCESS_DISABLED_BY_POLICY) return {ProxyOutcome::kPolicyForbids};
    return Failed(error);
  }
  settings_.Announce();
  pointed_port_ = port;
  taken_told_ = false;
  return {};
}

std::optional<bool> SystemProxy::TakenSincePoint() {
  if (!HoldsSetting()) return false;
  ProxySetting now;
  if (settings_.Read(L"", &now)) return std::nullopt;
  taken_told_ = !PointsAt(now, *pointed_port_);
  return taken_told_;
}

DWORD SystemProxy::PointConnection(const ConnectionProxy& before, int port) {
  ProxySetting now;
  DWORD error = settings_.Read(before.connection, &now);
  if (!error && !(now == before.setting)) error = ERROR_REVISION_MISMATCH;
  if (!error && host_.PolicyForbids()) error = ERROR_ACCESS_DISABLED_BY_POLICY;
  if (!error && host_.SessionEnds()) error = ERROR_SHUTDOWN_IN_PROGRESS;
  if (!error) error = settings_.Write(before.connection, SettingFor(port));
  if (!error) error = settings_.Read(before.connection, &now);
  return !error && !PointsAt(now, port) ? ERROR_INVALID_DATA : error;
}

bool SystemProxy::MayRun(const ProcessIdentity& owner) {
  const auto state = host_.StateOf(owner);
  if (state != ProcessState::kUnknown) return state == ProcessState::kRunning;
  // No process outlives the sign-in it ran in, so an id from an earlier one is
  // another process's by now.
  return saved_.IsOfThisSignIn();
}

ProxyResult SystemProxy::Restore() {
  return RestoreWhere([this](const ProcessIdentity& owner) {
    return owner == host_.Self() || !MayRun(owner);
  });
}

ProxyResult SystemProxy::RestoreWhere(const OwnerTest& may_restore) {
  const auto own_port = std::exchange(pointed_port_, std::nullopt);
  // Without a turn it goes on all the same, since a person left at a dead port is
  // the worse harm, but leaves the record to whoever takes a turn next: another
  // process may be writing one.
  const auto turn = host_.TakeTurn();
  bool default_put_back = false;
  DWORD failure = ERROR_SUCCESS;
  for (int attempt = 0; attempt < kRestoreAttempts; ++attempt) {
    if (attempt > 0) host_.PauseBeforeRetry();
    std::optional<SavedProxy> record;
    failure = saved_.Read(&record);
    if (failure) continue;
    if (!record) return {};
    if (!may_restore(record->owner)) return {ProxyOutcome::kNotOurs};

    const auto dial_up = host_.DialUpConnections();
    // A connection is deleted only when Windows lists the others without it.
    const auto is_deleted = [&dial_up](const std::wstring& connection) {
      return !connection.empty() && dial_up &&
             std::find(dial_up->begin(), dial_up->end(), connection) == dial_up->end();
    };
    auto connections = record->connections;
    if (connections.empty()) {
      // What stood there is lost with the record; the dead address still goes, and
      // the record only once every connection could be looked at.
      if (!dial_up) failure = ERROR_INVALID_DATA;
      for (const auto& connection : WithDefault(dial_up)) {
        connections.push_back({connection, {PROXY_TYPE_DIRECT}});
      }
    }

    ProxyResult result;
    for (const auto& entry : connections) {
      ProxySetting now;
      // Before the read and after it: what was read under such a policy says nothing
      // of the account's own setting, and the policy may be gone again by then.
      if (host_.SettingsArePerMachine()) return {ProxyOutcome::kPolicyForbids};
      DWORD error = settings_.Read(entry.connection, &now);
      if (!error && !turn) {
        std::optional<SavedProxy> latest;
        error = saved_.Read(&latest);
        // A point of another process has come since, perhaps at the same port.
        if (!error && (!latest || LinesFromSavedProxy(*latest) !=
                                      LinesFromSavedProxy(*record))) {
          return {ProxyOutcome::kNotOurs};
        }
      }
      if (host_.SettingsArePerMachine()) return {ProxyOutcome::kPolicyForbids};
      if (!error && !IsOurs(now, *record, own_port, host_)) {
        if (entry.connection.empty() && !default_put_back) {
          result.outcome = ProxyOutcome::kNotOurs;
        }
        continue;
      }
      if (!error) {
        error = settings_.Write(entry.connection, PutBack(now, entry.setting));
      }
      if (!error) error = settings_.Read(entry.connection, &now);
      if (!error && IsOurs(now, *record, own_port, host_)) error = ERROR_INVALID_DATA;
      if (!error && entry.connection.empty()) default_put_back = true;
      if (error && !failure && !is_deleted(entry.connection)) failure = error;
    }
    // Also when nothing was written now: an earlier try may have been cut before
    // it told Windows.
    settings_.Announce();
    // The last read back can have met it too.
    if (host_.SettingsArePerMachine()) return {ProxyOutcome::kPolicyForbids};
    if (!failure) {
      if (turn) saved_.Forget();
      return result;
    }
  }
  // The record stays, for the watcher, the next start or the next sign-in.
  return Failed(failure);
}

void SystemProxy::Watch(const ProcessIdentity& app) {
  // An elevated app that may not be waited for from here lives on.
  if (!host_.WaitForEnd(app)) return;
  RestoreWhere([&app](const ProcessIdentity& owner) { return owner == app; });
}

ProxyResult SystemProxy::RestoreAtSignIn() {
  const auto result = Restore();
  // Left by a restore that failed, or in use: the app can connect before Windows
  // comes to the entry.
  std::optional<SavedProxy> saved;
  if (saved_.Read(&saved) || saved) host_.StartSignInEntryKeeper();
  return result;
}

void SystemProxy::KeepSignInEntry(const ProcessIdentity& sign_in) {
  host_.WaitForEnd(sign_in);
  for (int check = 0; check < kSignInEntryChecks; ++check) {
    if (check > 0) host_.PauseBeforeRetry();
    const auto turn = host_.TakeTurn();
    if (!turn) continue;
    std::optional<SavedProxy> saved;
    const DWORD error = saved_.Read(&saved);
    if (!error && !saved) return;
    // Either the entry that ran, which Windows is about to delete, or a new one,
    // which stays.
    if (saved_.HasSignInEntry()) continue;
    const bool in_use = saved && MayRun(saved->owner);
    auto executable = in_use ? host_.ExecutableOf(saved->owner) : std::wstring();
    // The owner's is unknown when it is elevated.
    if (executable.empty()) executable = host_.ExecutableOf(host_.Self());
    saved_.WriteSignInEntry(executable,
                            in_use ? SignInRestore::kFirst : SignInRestore::kLast);
    return;
  }
}

std::vector<std::wstring> LinesFromSavedProxy(const SavedProxy& saved) {
  std::vector<std::wstring> lines = {L"port=" + std::to_wstring(saved.port)};
  lines.push_back(L"process=" + std::to_wstring(saved.owner.id));
  lines.push_back(L"started=" + std::to_wstring(saved.owner.started));
  for (const auto& entry : saved.connections) {
    lines.push_back(L"connection=" + entry.connection);
    lines.push_back(L"flags=" + std::to_wstring(entry.setting.flags));
    lines.push_back(L"server=" + entry.setting.server);
    lines.push_back(L"exceptions=" + entry.setting.exceptions);
    lines.push_back(L"script=" + entry.setting.script);
  }
  return lines;
}

SavedProxy SavedProxyFromLines(const std::vector<std::wstring>& lines) {
  SavedProxy saved;
  for (const auto& line : lines) {
    const size_t split = std::min(line.find(L'='), line.size());
    const auto name = line.substr(0, split);
    const auto value = line.substr(std::min(split + 1, line.size()));
    const auto number = std::wcstoull(value.c_str(), nullptr, 10);
    if (name == L"port") {
      saved.port = number <= kLargestPort ? static_cast<int>(number) : 0;
    } else if (name == L"process") {
      saved.owner.id = static_cast<DWORD>(number);
    } else if (name == L"started") {
      saved.owner.started = number;
    } else if (name == L"connection") {
      saved.connections.push_back({value, {}});
    } else if (!saved.connections.empty()) {
      auto& setting = saved.connections.back().setting;
      if (name == L"flags") setting.flags = static_cast<DWORD>(number);
      if (name == L"server") setting.server = value;
      if (name == L"exceptions") setting.exceptions = value;
      if (name == L"script") setting.script = value;
    }
  }
  if (!saved.port || saved.connections.empty() ||
      !saved.connections.front().connection.empty() ||
      LinesFromSavedProxy(saved) != lines) {
    saved.connections.clear();
  }
  return saved;
}
