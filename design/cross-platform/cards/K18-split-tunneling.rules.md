# K18 · Split tunneling — rules under the card

## What it holds

- The container's title is «Split tunneling». The rule's type is direct / proxy (K16 segments, direct in accent-blue); reject is not
  offered: VpnService cannot express it.
- The list's label: «Choose processes» on Windows, «Choose apps» on Android. The search is F2 search «Search».
- «Hide system apps» (Android) is an F3 checkbox, its own row under the search, at the control's height; on by default, not
  remembered: on — the apps a person can launch, off — every package.
- Desktop — an F12 drawer in DRAWER_BOX, body 504; the footer is an F1 link «Browse…», centred (pick an exe from disk). Phone —
  a sheet F6, no footer. In the App step of the «Add rule» wizard (Standard) — only the search and the rows: the list chooses the wizard's
  action; on Windows the same place has «Installed | Running» and a «Use …» row, and «Browse…» is the first row of the wizard's footer,
  12 above its segments.

## An app row

- A list row: 56 on the phone, 8 apart, 48 in the drawer with no gap; padding 0 12, radius 8; no fill and no ring at rest
  — hover surface2, pressed surface3. The app's icon is 32 (AppIcon: its own icon in a circle, or a grid_view placeholder
  without one), the name is row-title, the exe or the package is code-s muted-fg, an F3 checkbox in a slot of 32.
- A site or an app lives in one list. An app from the opposite list grows the row by one line, body-s
  warning-fg, «Moves from Through VPN» (or «Moves from Bypass VPN»); checking it moves it. In the Site step the same
  warning stands in the F2 field's message row.

## How a conflict works

- The warning is only for the opposite list: with direct, an app already going direct is simply checked.
  So the example is a list of type proxy.
- Figma draws a check in fg on a conflict row — F3 has no such state; here the checkbox is clear until the user
  checks it.

## Windows: not only what is installed

- A process is chosen three ways: from the list, by a typed name, or by a file. On the search row — K14 segments «Installed |
  Running» (a draft), raised to a row of 32, like «Table | Text» on the rules; the search is the width left, no narrower than 200. Installed
  is the installed apps (a name and an exe). Running is what is running now: each executable once, by name;
  a process whose path Windows does not give the app is not shown; the list is read again when the tab is opened.
- A running process's row is the same app row: the exe's icon, if Windows gives one, otherwise the AppIcon placeholder; the name is
  the file's description, which Windows gives, or the exe's name without it; the second line is the full path, code-s muted-fg, one line,
  and a long one is cut from the start with «…», so the exe and its folder show, and the whole path is in the tip. The rule takes the exe's name
  (process:curl.exe), not the path.
- A typed name: the search offers what was typed as a process, when the open list has no row for it — with no matches,
  any file name («curl» is offered as curl.exe), and beside matches only a name ending in .exe that no
  row has. The row «Use curl.exe» (a draft) is last in the list: a list row of one line (40 on the desktop), add 16 in the
  icon's column of 32, a row-title label, no checkbox; hover surface2, pressed surface3. A press clears the search, and the name
  stands first, checked.
- «Browse…» opens the system's open-file dialog, filtered to programs (.exe); the chosen exe's name joins the
  list the same way — first, checked. The path is not kept. The dialog itself is the system's, and it is not drawn.
- A name the group holds, with no row for it in the open list, stands first, checked, on both tabs:
  a placeholder and the one name, a row of one line. Clearing the check removes the rule.
- The phone is unchanged: Android gives only the installed apps, a package name is not typed and is not chosen from a file
  — no segments, no «Use …», no «Browse…».
