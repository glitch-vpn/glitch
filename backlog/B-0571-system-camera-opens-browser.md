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
