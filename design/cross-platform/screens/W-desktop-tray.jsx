// Area: shell | WS1–WS6 · The tray on Windows (approved 2026-12-05 B-0147; WS5 and WS6 a proposal, #34): the right end of the taskbar with Glitch's icon —
// its menu connected and not connected, its tooltip while connecting, and the notice the first close gives. The pieces
// are K49's (cards/K49-tray.jsx).

Object.assign(XP.screens, {
  // WS1 Connected: a right click on the icon, its slot lit; the pointer on Disconnect.
  WS1: () => <TrayCorner state="connected" lit above={<TrayMenu state="connected" hover="Disconnect" />} />,
  // WS2 Not connected: the same menu with Connect, the pointer on it.
  WS2: () => <TrayCorner state="disconnected" lit above={<TrayMenu state="disconnected" hover="Connect" />} />,
  // WS3 Connecting: the pointer rests on the icon, its tooltip over it.
  WS3: () => <TrayCorner state="connecting" lit above={<TrayTooltip state="connecting" />} />,
  // WS4 The first close with Minimize to tray on: the window is gone, Windows' notice once.
  WS4: () => <TrayCorner state="connected" notice={<TrayFirstCloseNotice />} />,
  // WS5 A proxy running: the mode's word and the address under the server; the pointer on Disconnect.
  WS5: () => <TrayCorner state="connected" lit above={<TrayMenu state="connected" mode="proxy" hover="Disconnect" />} />,
  // WS6 A proxy mode, not connected: the pointer rests on the icon.
  WS6: () => <TrayCorner state="disconnected" lit above={<TrayTooltip state="disconnected" mode="proxy" />} />,
});
