# B-0485: The Windows installer with its service is revised on a real install

Domain: release, platform
Kind: idea
Weight: gets in the way
Found: 2026-11-16, the person
Related: B-0014, B-0015, B-0466, B-0076

## What happens

The release workflow builds the installer from a plain checkout (B-0014/B-0015), and two security reviews
passed it. No one has installed it: the install, the service and the uninstall are proven only by an
unelevated probe of the home folder's descriptor and a compile.

## What should happen

A revision of the installer build and its service on real Windows machines, elevated:
- a fresh install;
- an upgrade over the proprietary layout and over an earlier open build, with the VPN connected;
- the service of the same release as the plugin, and its home in `%ProgramData%\GlitchVpnCore` with its
  descriptor;
- a folder a standard user planted, with and without a held handle;
- the uninstall, which removes the service, the home and `HKLM\SOFTWARE\glitch_vpn_core`;
- the Windows debug and release builds' shared database (B-0449).
The list from the second security review of B-0014 is the script. Anything found is fixed in the
installer.

## Notes

The person, 2026-11-16: moved to the milestone after v1, with Google Play.
