# B-0155: Android builds are signed for Play

Domain: release
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0076 (M10)
Depends on: nothing
Size: S

## What happens

No upload key is set up.

## What should happen

The upload key lives in GitHub Secrets, with Play App Signing. The person creates the key.

## Decided, 2026-11-16

The person: the open app is signed with a new key, not the proprietary app's. The repository's
`KEYSTORE_*` secrets still hold the old key, and `release.yml` signs a final tag with them; that changes
with this card, before any final tag is cut. Open for this card:
- the package id (`app.glitch.vpn` under a new key cannot update the old installs, and on Play it needs
  the old listing's upload-key reset or a new listing);
- where the new key's backup lives (the person's).

2026-11-16, the person: the Play developer account that held `app.glitch.vpn` sat on a Google Workspace
that was cancelled, and Google refused to restore it, so the old listing is out of reach for good. The
open app therefore goes to a new developer account under a new package id, because Play never frees a
package name. Nothing is lost by that: the old installs could not take an update under a new key from
either channel, and the two apps can stand side by side. The proposal is one app-signing key that signs
the GitHub APKs and is uploaded to the new Play app as its signing key, so the two channels update each
other, with a separate upload key. Open: the package id, and where the person keeps the key's backup.

## Decided and done in part, 2026-11-16

- The person chose the package id `io.github.glitchvpn`, with the debug build at `io.github.glitchvpn.debug`.
- A new release key was generated: PKCS12, RSA 4096, valid 30 years, alias `glitchvpn`, certificate
  SHA-256 `25:A3:EA:B2:A4:4E:A1:38:E4:5D:8B:39:85:D6:ED:33:CB:BF:D3:5A:B4:0F:F5:69:A6:97:08:E0:A4:57:6A:20`.
  It replaced the `KEYSTORE_*` secrets.
- The person keeps the backup as a secure note in their password manager: the key in base64 with its
  password and fingerprint, checked to restore byte for byte. The local copy was deleted after they
  confirmed it (2026-11-16).
- When the new Play app is created, this key is uploaded as its app-signing key, so the GitHub APKs and
  Play update each other.

## Card
Goal: The Android app is `io.github.glitchvpn`, its debug build `io.github.glitchvpn.debug`. Every place
that names the old id — application id, namespace, Kotlin package, method-channel names, own-package
lists, tests, docs and skills — names the new one.
Out of scope: Windows (its data folder is not named by the Android id), the Play listing (B-0156), and
migrating data from the old package (none is possible across packages).
Domains: platform (`android/`), vpn and data where the own-package list lives, repo docs.
Contract: none.
Design: none.
Copy: none.
Flows: AF-02 (install, connect, disconnect), on the phone, as a new package beside the old debug build.
Done when:
- `grep -rn "app.glitch.vpn"` over `lib test android docs .claude CLAUDE.md` finds no old id, except
  where a line says the id changed;
- `flutter analyze` is clean, and the tests that `tool/areas.dart` names for the changed files pass;
- `flutter build apk --debug` installs on the phone as a new app.
Base: oss at the commit the agent starts from.

2026-11-16, the package id moved in da445e67. The Windows data folder `%APPDATA%\app.glitch.vpn\Glitch\`
stays as it is: it comes from `windows/runner/Runner.rc` (CompanyName), not from the Android id, and
moving it would strand the database of anyone running the Windows app today. B-0449 decides the Windows
debug and release folders. The new debug build still has to be installed and walked on the phone (AF-02),
where it arrives as a new app beside `app.glitch.vpn.debug`.

2026-11-16, for the Play app (B-0156), decided when it is created. Play App Signing is mandatory, and
Google generates the app-signing key by default, but at creation the console also takes the developer's
own key, exported from the Java keystore with PEPK.
- **Our key in Play:** one signature on both channels, so a GitHub APK and a Play install update each
  other. Play needs the `.jks` file at that moment.
- **Google's key:** the two channels need a reinstall to switch. Our key becomes the upload key, which
  Google can reset, and it signs the GitHub APKs.
Either way our key signs the GitHub APKs, so the person keeps a copy outside GitHub: secrets cannot be
read back.

2026-11-16, walked on the phone (qa, Opus): the new debug build installs as `io.github.glitchvpn.debug`
beside the old one. It connects (exit NL, the same as `curl` from the shell) and disconnects. The VPN
leaves out its uid alone (`ownPackageIds` holds). The TV stick dropped off adb before its walk.

## Done, 2026-11-16

The repository side is done:
- the package id `io.github.glitchvpn` (da445e67, walked on the phone);
- the release key in the GitHub secrets, with the person's backup;
- a final tag signs with it, and a pre-release tag with a throwaway key.
Google Play itself moves after v1 with B-0156, as the person decided: the new developer account, the
app created with our key uploaded through PEPK, and the AAB's upload from CI.
