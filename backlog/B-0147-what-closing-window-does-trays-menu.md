# B-0147: What closing the window does, and the tray's menu

Domain: platform, design
Kind: decision
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0042, B-0697
Milestone: B-0075 (M11)
Depends on: nothing
Size: S

## What happens

Closing the window quits the app (B-0009).

## What should happen

Waiting on the person's choice: whether closing hides to the tray or quits, and what the tray's menu
holds. The pages then draw it.

## Decided, 2026-11-16 (the person)

- **Closing the window.** Settings › Interface holds a switch «Minimize to tray on close», on by default.
  On, the close button hides the window and the VPN keeps running. Off, the close button quits.
- **The tray menu.** A left click opens the window. The right click shows:
  - the status, connected to a server or not;
  - Connect or Disconnect;
  - Show window;
  - «Quit Glitch VPN».
  The icon follows the state.
- **Quitting stops the tunnel.** On Windows the tunnel never runs while the app is closed: quitting
  always sends the service the command to stop the VPN or the proxy. This holds on Windows alone;
  Android keeps its foreground service. A process that dies without quitting must leave no tunnel
  either: the service stops the session when the app's pipe connection closes (a core change).
- **Start at system start.** Settings › Interface holds a switch «Launch at system start», off by
  default (B-0148). On Android, see B-0474.
The pages draw the two switches and the tray menu before the code.

## Design approved, 2026-12-05 (q113)
The person approved K49 (the tray icon in four states, the menu, the tooltip), flow W (WS1–WS4) with WS4, the one-time
notice on the first close, and NS22 (the two switches in Settings › General).

## Built, 2026-12-05
The Windows tray, closing to the tray with the one-time notice, quitting that stops the VPN through the service and
waits for its stop (also on Windows shutdown and sign-out), launch at sign-in with and without the service, and the
two switches in Settings › General merged at 7570d72d (Cursor's GPT-6.2 Sol, three rounds of Gemini review). Left:
the live walk (UC-05: tray clicks, the notice, sign-in, UAC on a machine without the service) and the core's own
stop when the app's pipe closes (libglitchcore).

A QA walk of the built app then found that closing the window ignored Minimize to tray on close: Flutter took
WM_CLOSE first and window_manager would not replay it. Every close (title bar, Alt+F4, taskbar) now goes through one
native handler before Flutter, and the notice uses the standard icon; merged at 3d2117bfd (Gemini review clean).

The walk runs in the Windows virtual machine of B-0697, never on the host.
