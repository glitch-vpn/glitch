// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#include "link_forwarding.h"

#include <cstdio>
#include <cstdlib>
#include <string>
#include <thread>
#include <vector>

namespace {

int failures = 0;

#define EXPECT(condition)                                                     \
  do {                                                                        \
    if (!(condition)) {                                                       \
      ++failures;                                                             \
      std::printf("%s:%d: %s: %s\n", __FILE__, __LINE__, __func__, #condition); \
    }                                                                         \
  } while (false)

const std::string kLink = "glitch://import/aHR0cHM6Ly9zdWIuZXhhbXBsZS5pbnZhbGlk";
constexpr wchar_t kWindowClass[] = L"GlitchRunnerTestsWindow";
constexpr wchar_t kMutex[] = L"Local\\GlitchRunnerTestsInstance";

// A first instance on a thread of its own, which holds the mutex as a process
// does. It ends once it has taken a link, or at |quit_after|.
struct FirstInstance {
  DWORD window_after = 0;
  DWORD busy_in_create = 0;
  bool has_window = true;
  bool creation_fails = false;
  int refusals = 0;
  DWORD quit_after = 10000;

  std::vector<std::string> taken;
  int restores = 0;

  static LRESULT CALLBACK Procedure(HWND window, UINT message, WPARAM wparam,
                                    LPARAM lparam) {
    if (message == WM_NCCREATE) {
      ::SetWindowLongPtrW(
          window, GWLP_USERDATA,
          reinterpret_cast<LONG_PTR>(
              reinterpret_cast<CREATESTRUCTW*>(lparam)->lpCreateParams));
    }
    auto* self = reinterpret_cast<FirstInstance*>(
        ::GetWindowLongPtrW(window, GWLP_USERDATA));
    switch (message) {
      case WM_CREATE:
        ::Sleep(self->busy_in_create);
        return self->creation_fails ? -1 : 0;
      case kGlitchVpnRestoreMessage:
        ++self->restores;
        return 0;
      case WM_COPYDATA: {
        if (self->refusals-- > 0) return FALSE;
        const auto link =
            ForwardedLink(reinterpret_cast<COPYDATASTRUCT*>(lparam));
        if (!link) return FALSE;
        self->taken.push_back(*link);
        // Long enough for a second send of the same link to show.
        ::SetTimer(window, 1, 300, nullptr);
        return TRUE;
      }
      case WM_TIMER:
        ::PostQuitMessage(0);
        return 0;
    }
    return ::DefWindowProcW(window, message, wparam, lparam);
  }

  void Run(HANDLE started) {
    InstanceMutex mutex = OpenInstanceMutex(kMutex);
    EXPECT(mutex.owned);
    ::SetEvent(started);
    if (has_window) {
      ::Sleep(window_after);
      const HWND window =
          ::CreateWindowW(kWindowClass, L"", WS_OVERLAPPEDWINDOW, 0, 0, 10, 10,
                          nullptr, nullptr, ::GetModuleHandleW(nullptr), this);
      if (window) {
        ::SetTimer(window, 2, quit_after, nullptr);
        MSG message;
        while (::GetMessageW(&message, nullptr, 0, 0) > 0) {
          ::DispatchMessageW(&message);
        }
        ::DestroyWindow(window);
      }
    } else {
      ::Sleep(quit_after);
    }
    ::ReleaseMutex(mutex.handle);
    ::CloseHandle(mutex.handle);
  }
};

HWND NoOtherCopy() { return nullptr; }

// Whether a second instance started with |link| is to start itself.
bool SecondInstanceStarts(FirstInstance* first, const std::string& link) {
  const HANDLE started = ::CreateEventW(nullptr, TRUE, FALSE, nullptr);
  std::thread thread([&] { first->Run(started); });
  ::WaitForSingleObject(started, INFINITE);
  InstanceMutex mutex = OpenInstanceMutex(kMutex);
  EXPECT(mutex.held_elsewhere);
  EXPECT(!mutex.owned);
  ForwardToFirstInstance(&mutex, kMutex, kWindowClass, NoOtherCopy, link);
  const bool starts = mutex.owned;
  if (starts) ::ReleaseMutex(mutex.handle);
  ::CloseHandle(mutex.handle);
  thread.join();
  ::CloseHandle(started);
  return starts;
}

void AWindowBusyWithItsStartGetsTheLinkOnce() {
  FirstInstance first;
  first.busy_in_create = 3000;
  EXPECT(!SecondInstanceStarts(&first, kLink));
  EXPECT(first.taken == std::vector<std::string>{kLink});
  EXPECT(first.restores == 1);
}

void AWindowMadeLaterGetsTheLink() {
  FirstInstance first;
  first.window_after = 1000;
  EXPECT(!SecondInstanceStarts(&first, kLink));
  EXPECT(first.taken == std::vector<std::string>{kLink});
}

void AWindowThatRefusesAtFirstGetsTheLink() {
  FirstInstance first;
  first.refusals = 3;
  EXPECT(!SecondInstanceStarts(&first, kLink));
  EXPECT(first.taken == std::vector<std::string>{kLink});
  EXPECT(first.restores == 1);
}

void AFirstInstanceThatQuitsLeavesTheLinkToTheSecond() {
  FirstInstance without_window;
  without_window.has_window = false;
  without_window.quit_after = 1000;
  EXPECT(SecondInstanceStarts(&without_window, kLink));

  FirstInstance failed_window;
  failed_window.busy_in_create = 1000;
  failed_window.creation_fails = true;
  EXPECT(SecondInstanceStarts(&failed_window, kLink));
  EXPECT(failed_window.taken.empty());
}

void AStartWithoutALinkShowsTheWindowOrTakesOver() {
  FirstInstance running;
  running.quit_after = 1000;
  EXPECT(!SecondInstanceStarts(&running, ""));
  EXPECT(running.restores == 1);
  EXPECT(running.taken.empty());

  FirstInstance quitting;
  quitting.has_window = false;
  quitting.quit_after = 1000;
  EXPECT(SecondInstanceStarts(&quitting, ""));
}

void ALinkWaitsUntilDartAsks() {
  WaitingLink waiting;
  waiting.Hold("first");
  EXPECT(!waiting.Receive(kLink));
  EXPECT(!waiting.Receive(kLink));
  EXPECT(waiting.Take() == kLink);
  EXPECT(waiting.Take().empty());
  EXPECT(waiting.TakeOvertaken() == "first");
  EXPECT(waiting.TakeOvertaken().empty());
  EXPECT(waiting.Receive(kLink) == kLink);
  EXPECT(waiting.Take().empty());
}

void ALinkSentTwiceBeforeDartAsksComesOnce() {
  WaitingLink waiting;
  waiting.Hold(kLink);
  EXPECT(!waiting.Receive(kLink));
  EXPECT(waiting.Take() == kLink);
  EXPECT(waiting.TakeOvertaken().empty());
}

void ARestoreWaitsForTheFirstFrameOnce() {
  WaitingRestore started_twice;
  EXPECT(!started_twice.Receive());
  EXPECT(!started_twice.Receive());
  EXPECT(started_twice.FirstFrameDrawn());
  EXPECT(started_twice.Receive());

  WaitingRestore started_once;
  EXPECT(!started_once.FirstFrameDrawn());
  EXPECT(started_once.Receive());
}

void AnElevatedRestartHasNoLink() {
  EXPECT(LaunchLink({kLink}) == kLink);
  EXPECT(LaunchLink({"--tray", kLink}) == kLink);
  EXPECT(LaunchLink({"--tray"}).empty());
  EXPECT(LaunchLink({kLink, kElevatedArgument}).empty());
}

}  // namespace

int main() {
  WNDCLASSW window_class = {};
  window_class.lpszClassName = kWindowClass;
  window_class.lpfnWndProc = FirstInstance::Procedure;
  window_class.hInstance = ::GetModuleHandleW(nullptr);
  ::RegisterClassW(&window_class);

  AWindowBusyWithItsStartGetsTheLinkOnce();
  AWindowMadeLaterGetsTheLink();
  AWindowThatRefusesAtFirstGetsTheLink();
  AFirstInstanceThatQuitsLeavesTheLinkToTheSecond();
  AStartWithoutALinkShowsTheWindowOrTakesOver();
  ALinkWaitsUntilDartAsks();
  ALinkSentTwiceBeforeDartAsksComesOnce();
  ARestoreWaitsForTheFirstFrameOnce();
  AnElevatedRestartHasNoLink();
  std::printf(failures ? "%d failed\n" : "All passed\n", failures);
  return failures ? EXIT_FAILURE : EXIT_SUCCESS;
}
