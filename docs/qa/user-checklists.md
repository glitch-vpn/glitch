<!-- ABOUT: What only a person can check of Glitch: real networks, real providers, administrators, the store
and taste. Each item names the domains that call for it, the steps a person follows and what to look for. -->

# User checklists

A task's card names the checklists it touches on its `Flows:` line. After the merge the coordinator
hands the person every item here whose domains intersect the card's, as a short list to tick, in their
language; the `qa` agent lists them and runs none. An item is here because a step of it needs a
person: an administrator, a UAC prompt, another network, a real provider's subscription, the store,
or an eye for how it reads.

The person walks these in the pre-release milestone (M12, B-0077). An agent's walk checks a feature
without a tunnel or an elevation wherever the feature does not depend on them; a step that needs the
tunnel, the kill switch or a UAC prompt to be seen is an item here, not a reason to elevate an agent's
run (the person, 2026-11-13).

No item here has been walked yet.

| Id | Checklist | Domains |
|---|---|---|
| UC-01 | The English and the Russian read right, and every locale fits | copy, app-ui |
| UC-02 | A finger on the phone | app-ui, platform |
| UC-03 | Elevation on a machine without the service | platform, vpn |
| UC-04 | Install, update and remove on Windows | release, platform |
| UC-05 | The tray, the close button and autostart | platform, app-ui |
| UC-06 | A real provider's subscription | data, vpn, app-ui |
| UC-07 | Nothing leaves outside the tunnel | vpn, data |
| UC-08 | Cut a release on GitHub | release |

## Words and the screen

### UC-01 The English and the Russian read right, and every locale fits

- **Run after changes in:** copy, app-ui
- **Steps:** Settings › General › Language, each language in turn. Walk the screens and sheets the task touched in the
  phone, the simple and the advanced shell.
- **Look for:** a label cut, wrapped mid-word or set smaller than its neighbours; English where the
  locale has a settled word; one thing called two ways; a sentence where a settings UI would use a
  term.

### UC-02 A finger on the phone

- **Run after changes in:** app-ui, platform
- **Steps:** home, the server sheet, add config, settings; in DarkTheme and a light theme, at the
  largest system font. In Settings open Interface, Notifications, Connection and Routing in both modes.
  Try the header arrow and the system Back gesture. Check that the list keeps its position and that Play
  stays reachable with the List home. With a keyboard, check that Back focuses the link you opened and More rules
  focuses Advanced settings. Check VPN status under Notifications and Battery usage under Connection. Deny
  notifications and turn on Start automatically. The VPN status warning below it disappears when you grant
  permission or turn the switch off.
- **Look for:** presses answer at once; targets are easy to hit; sheets hug their content and drag
  closed; Back lands where you expect; nothing cut.

## The machine

### UC-03 Elevation on a machine without the service

- **Run after changes in:** platform, vpn
- **Steps:** On a Windows account with no Glitch service installed, start the app and connect.
  Accept the UAC prompt.
- **Look for:** one prompt; the elevated app comes up and connects; the first process leaves without
  an error message.

### UC-04 Install, update and remove on Windows

- **Run after changes in:** release, platform
- **Steps:** Run the installer as an administrator; open a `glitch://` link from a browser; install
  a newer build over it; uninstall from Settings → Apps. On a PC with Wi-Fi, uninstall with the hotspot on.
- **Look for:** the `GlitchVpnCore` service is running after the install and gone after the removal;
  the link opens the app; the update keeps the configs; nothing of the app is left in Program Files;
  the hotspot is off and Windows' Mobile hotspot has its own name and password back.

### UC-05 The tray, the close button and autostart

- **Run after changes in:** platform, app-ui
- **Steps:** Close the window while connected; check the tray and restore the window. Quit from the
  tray. With a server selected and the Windows service running, turn on Launch at sign-in in
  Settings › General. Sign out and back in with Connect on launch off, then with it on. Repeat
  with Launch at sign-in off. On a portable copy, check that Connect on launch keeps its own
  value. With Launch at sign-in and Connect on launch on, sign out and back in without the Windows
  service, then restore the sign-in window, connect and accept UAC. Close the elevated window to the tray, then
  run the same executable from a non-administrator shell, once without arguments and once with a
  `glitch://import/aHR0cHM6Ly9leGFtcGxlLmludmFsaWQvc3Vi` link. Hide the window again between
  the two launches and dismiss the import confirmation without adding the subscription. With the Kill switch on and Connect on
  launch off, sign out and back in, and click the notice.
- **Look for:** closing to the tray keeps the tunnel up and shows a notice only once; quitting
  stops the tunnel. Launch at sign-in opens Glitch in the tray without a window or elevation
  prompt. Without the service it does not connect, and Logs says `did not connect by itself (connect
  on launch): no administrator rights`. The Kill switch sign-in shows «Kill switch is blocking the internet» once, and clicking it connects with no window. With the service running, it connects only when Connect on launch is on. With Launch
  at sign-in off, Glitch stays closed even when Connect on launch is on. The
  elevation relaunch is visible; each non-administrator launch restores the same window, and the
  link opens the import confirmation there.

## The network

### UC-06 A real provider's subscription

- **Run after changes in:** data, vpn, app-ui
- **Steps:** Add a subscription from a provider you use; refresh it; connect to one of its servers;
  switch its rules off and reconnect.
- **Look for:** the limit and expiry match the provider's own panel; the server list matches theirs;
  the provider's rules appear apart from yours and switch off.

### UC-07 Nothing leaves outside the tunnel

- **Run after changes in:** vpn, data
- **Steps:** Connected, on a network with IPv6, open a DNS and IP leak test in a browser; then with a
  bypass rule for one site, open that site. On a laptop with the kill switch on, let it sleep for
  five minutes while connected, wake it and reload the test: the virtual machine of AF-05 has no
  sleep.
- **Look for:** only the exit node's addresses and resolvers appear, over IPv4 and IPv6 alike; the
  bypassed site sees your own address and nothing else does. After the sleep Home reads Connected
  again by itself and the test shows the exit alone.

## Release

### UC-08 Cut a release on GitHub

- **Run after changes in:** release
- **Steps:** Pick a commit that holds the notes file of the tag's base version (`releases/1.0.0.json` for
  `v1.0.0-ci.1`); on the main repository it is one the merge queue put on `main`. Push the test tag on a
  fork without secrets, then on the main repository. Delete both drafts and tags afterwards.
- **Look for:** both runs are green, and each warns that its APKs are signed with a throwaway key. Each
  leaves a draft pre-release with an APK per ABI, the installer, the portable ZIP, the source archive,
  `SHA256SUMS.txt` and `release.json`. The AAB is among the run's artefacts and goes nowhere else:
  Google Play comes after v1.
- **On a final or candidate tag also (`v1.0.0-rc.1`):** the run compares each APK's certificate with the
  release key's and is green. Such a tag with a signing secret missing fails in its first job.
- **A candidate:** its install names itself `1.0.0-rc.1` in About, and the final installs over it on Android
  and Windows with its servers kept.
