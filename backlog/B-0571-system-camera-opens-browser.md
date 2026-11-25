# B-0571: The phone's own camera opens the TV's QR in the browser, not in the app

Domain: platform
Kind: defect
Weight: gets in the way
Found: 2026-11-24, the person, testing on the Mi TV Stick and the phone
Related: B-0469, B-0473

## What happens

The phone's system camera (MIUI's scanner) reads the TV's `glitchvpn://link/…` QR and opens the browser at the TV's address, not the app. The manifest declares the `glitchvpn` scheme (`android/app/src/main/AndroidManifest.xml`); three Glitch builds are installed side by side on the test phone.

## What should happen

The system camera offers to open the link in Glitch VPN, so the person lands in Send to TV or Receive from TV filled, as a link from outside does.

## How to see it

The phone: open the stick's Receive from another device, point MIUI's camera or scanner at the QR.

## Evidence, 2026-11-25

Measured on the phone (MIUI's scanner `com.xiaomi.scanner` 13.2203.1); no code changed:
- `pm query-activities -a android.intent.action.VIEW -d "glitchvpn://link/to-listener/192.168.1.22:41873/K7QM2X"`,
  with or without BROWSABLE, lists the three Glitch builds and no browser; `pm resolve-activity` gives
  MIUI's chooser among them. The manifest's filter is right.
- The TV's QR text is what the app reads (`writeLinkInvitation`, `readLinkInvitation`).
- Suspected, from the scanner APK's strings: it carries a web-URL regex (Android's `WEB_URL` shape, the
  scheme optional) and opens matches in MIUI Browser, so it may match `192.168.1.22:41873/K7QM2X`
  inside the custom-scheme text and open it as http. Not proven: the scanner needs its first-run privacy
  consent (which also lets it reach the internet), the person's to give, and a person to scan.

To prove it: `adb -s d3c7fce1 logcat -c`, scan the TV's QR with the scanner and with the camera, then
`adb -s d3c7fce1 logcat -d | grep "START u0"`. An `http://192.168.1.22:…` intent to a browser confirms it.

Options, none built: leave the app as it is and point people to the in-app scanner or another reader;
or give the QR a shape no web-URL regex matches (a parser change, the old shape deleted); an https App
Link needs a first-party host, which the hard rules forbid.

## Decided, 2026-11-25 (the person)

Nothing changes in the app: the phone's own scanner (MIUI's) is at fault, and the in-app scanner and
Google Lens open the code as they should. Closed.

