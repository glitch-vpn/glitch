// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#include "system_proxy.h"

#include <wininet.h>

#include <algorithm>
#include <cwchar>

namespace {

constexpr int kRestoreAttempts = 5;

// What the proxy is not asked for:
// - <local>, names without a dot: they are this network's own, and the server
//   at the other end cannot resolve them.
// - localhost and 127.*: services of this computer. At the far end they would
//   mean the server itself.
// - 10.*, 172.16.* to 172.31.*, 192.168.*: routers, printers and office
//   machines, which the server cannot reach.
// - 169.254.*: devices that gave themselves an address, with no router.
constexpr wchar_t kExceptions[] =
    L"<local>;localhost;127.*;10.*;172.16.*;172.17.*;172.18.*;172.19.*;"
    L"172.20.*;172.21.*;172.22.*;172.23.*;172.24.*;172.25.*;172.26.*;172.27.*;"
    L"172.28.*;172.29.*;172.30.*;172.31.*;192.168.*;169.254.*";

std::wstring AddressOf(int port) {
  return L"127.0.0.1:" + std::to_wstring(port);
}

ProxySetting Ours(int port) {
  return {PROXY_TYPE_DIRECT | PROXY_TYPE_PROXY, AddressOf(port), kExceptions, L""};
}

// Windows' own dialogs rewrite an address as http://host:port, or as one
// scheme=host:port per protocol. One entry at our port is enough: it is dead
// once the app is gone.
bool PointsAt(const ProxySetting& setting, const std::vector<int>& ports) {
  if (!(setting.flags & PROXY_TYPE_PROXY)) return false;
  size_t start = 0;
  while (start < setting.server.size()) {
    const size_t end =
        std::min(setting.server.find_first_of(L"; ", start), setting.server.size());
    std::wstring entry = setting.server.substr(start, end - start);
    start = end + 1;
    if (const auto scheme = entry.find(L'='); scheme != std::wstring::npos) {
      entry.erase(0, scheme + 1);
    }
    if (const auto scheme = entry.find(L"://"); scheme != std::wstring::npos) {
      entry.erase(0, scheme + 3);
    }
    if (!entry.empty() && entry.back() == L'/') entry.pop_back();
    for (const int port : ports) {
      if (entry == AddressOf(port)) return true;
    }
  }
  return false;
}

// |before|, with what the person set since Point: a script, automatic detection,
// or an exceptions list that is no longer the one Point wrote.
ProxySetting PutBack(const ProxySetting& now, const ProxySetting& before) {
  ProxySetting result = before;
  result.flags |= now.flags & (PROXY_TYPE_AUTO_PROXY_URL | PROXY_TYPE_AUTO_DETECT);
  if (now.flags & PROXY_TYPE_AUTO_PROXY_URL) result.script = now.script;
  if (now.exceptions != kExceptions) result.exceptions = now.exceptions;
  return result;
}

// An address at the app's own port that no record explains was left by a program
// that no longer runs: put back, it would cut the person off.
ProxySetting WithoutDeadAddress(ProxySetting setting,
                                const std::vector<int>& ports) {
  if (!PointsAt(setting, ports)) return setting;
  setting.flags = (setting.flags & ~static_cast<DWORD>(PROXY_TYPE_PROXY)) |
                  PROXY_TYPE_DIRECT;
  setting.server.clear();
  setting.exceptions.clear();
  return setting;
}

const ProxySetting* FindConnection(const SavedProxy& saved,
                                   const std::wstring& connection) {
  for (const auto& entry : saved.connections) {
    if (entry.connection == connection) return &entry.setting;
  }
  return nullptr;
}

ProxyResult Failed(DWORD error) { return {ProxyOutcome::kFailed, error}; }

}  // namespace

ProxyResult SystemProxy::Point(int port) {
  const auto turn = host_.TakeTurn();
  // A refusal leaves nothing at the port of an earlier call, where this app no
  // longer listens.
  const auto refuse = [this](ProxyResult result) {
    Restore();
    return result;
  };
  if (host_.RunsInAnotherAccount()) return refuse({ProxyOutcome::kAnotherAccount});
  if (host_.PolicyForbids()) return refuse({ProxyOutcome::kPolicyForbids});

  const auto previous = saved_.Read();
  // While a new port replaces the old one, a setting at either is still ours.
  std::vector<int> ports_while_writing = {port};
  if (previous) {
    ports_while_writing.insert(ports_while_writing.end(), previous->ports.begin(),
                               previous->ports.end());
  }
  SavedProxy saved;
  saved.ports = ports_while_writing;
  saved.owner = host_.Self();
  // With the connections unlisted only the default one is pointed.
  auto connections = host_.DialUpConnections().value_or(std::vector<std::wstring>());
  connections.insert(connections.begin(), std::wstring());
  for (const auto& connection : connections) {
    ProxySetting now;
    if (const DWORD error = settings_.Read(connection, &now)) {
      return refuse(Failed(error));
    }
    const auto* before = previous && PointsAt(now, previous->ports)
                             ? FindConnection(*previous, connection)
                             : nullptr;
    saved.connections.push_back(
        {connection, before ? PutBack(now, *before)
                            : WithoutDeadAddress(now, ports_while_writing)});
  }

  // Windows is pointed only with everything that puts it back in place.
  DWORD error = saved_.Write(saved);
  if (!error) error = host_.StartWatcher();
  for (const auto& connection : connections) {
    if (error) break;
    error = settings_.Write(connection, Ours(port));
    ProxySetting written;
    if (!error) error = settings_.Read(connection, &written);
    if (!error && !PointsAt(written, {port})) error = ERROR_INVALID_DATA;
  }
  if (error) return refuse(Failed(error));
  if (previous) {
    // A failure here leaves the old port in the record beside the new one.
    saved.ports = {port};
    saved_.Write(saved);
  }
  settings_.Announce();
  return {};
}

ProxyResult SystemProxy::Restore() {
  const auto turn = host_.TakeTurn();
  const auto saved = saved_.Read();
  if (!saved) return {};
  if (!(saved->owner == host_.Self()) && host_.IsRunning(saved->owner)) {
    return {ProxyOutcome::kNotOurs};
  }

  ProxyResult result;
  DWORD failure = ERROR_SUCCESS;
  // A connection is deleted only when Windows lists the others without it.
  const auto is_deleted = [this](const std::wstring& connection) {
    if (connection.empty()) return false;
    const auto listed = host_.DialUpConnections();
    return listed && std::find(listed->begin(), listed->end(), connection) ==
                         listed->end();
  };
  for (const auto& entry : saved->connections) {
    ProxySetting now;
    DWORD error = settings_.Read(entry.connection, &now);
    if (!error && !PointsAt(now, saved->ports)) {
      if (entry.connection.empty()) result.outcome = ProxyOutcome::kNotOurs;
      continue;
    }
    if (!error) error = settings_.Write(entry.connection, PutBack(now, entry.setting));
    if (!error) error = settings_.Read(entry.connection, &now);
    if (!error && PointsAt(now, saved->ports)) error = ERROR_INVALID_DATA;
    if (error && !failure && !is_deleted(entry.connection)) failure = error;
  }
  // Also when nothing was written now: an earlier try may have been cut before it
  // told Windows.
  settings_.Announce();
  // The record stays, for the watcher, the next start or the next sign-in.
  if (failure) return Failed(failure);
  saved_.Forget();
  return result;
}

void SystemProxy::Watch(const ProcessIdentity& app) {
  host_.WaitForEnd(app);
  int attempts = 0;
  while (const auto saved = saved_.Read()) {
    if (host_.IsRunning(saved->owner)) {
      host_.WaitForEnd(saved->owner);
      continue;
    }
    if (attempts == kRestoreAttempts) return;
    if (attempts++ > 0) host_.PauseBeforeRetry();
    Restore();
  }
}

std::vector<std::wstring> LinesFromSavedProxy(const SavedProxy& saved) {
  std::vector<std::wstring> lines;
  for (const int port : saved.ports) {
    lines.push_back(L"port=" + std::to_wstring(port));
  }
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

std::optional<SavedProxy> SavedProxyFromLines(
    const std::vector<std::wstring>& lines) {
  SavedProxy saved;
  for (const auto& line : lines) {
    const size_t split = line.find(L'=');
    if (split == std::wstring::npos) return std::nullopt;
    const auto name = line.substr(0, split);
    const auto value = line.substr(split + 1);
    const auto number = std::wcstoull(value.c_str(), nullptr, 10);
    if (name == L"port") {
      saved.ports.push_back(static_cast<int>(number));
    } else if (name == L"process") {
      saved.owner.id = static_cast<DWORD>(number);
    } else if (name == L"started") {
      saved.owner.started = number;
    } else if (name == L"connection") {
      saved.connections.push_back({value, {}});
    } else if (saved.connections.empty()) {
      return std::nullopt;
    } else {
      auto& setting = saved.connections.back().setting;
      if (name == L"flags") setting.flags = static_cast<DWORD>(number);
      if (name == L"server") setting.server = value;
      if (name == L"exceptions") setting.exceptions = value;
      if (name == L"script") setting.script = value;
    }
  }
  if (saved.ports.empty() || saved.connections.empty()) return std::nullopt;
  return saved;
}
