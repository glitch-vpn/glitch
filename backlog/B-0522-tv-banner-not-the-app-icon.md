# B-0522: The TV's banner is not the app's icon, and gives a disguised launcher away

Domain: platform
Kind: defect
Weight: gets in the way
Found: 2026-11-19, the person, on the Mi TV Stick's launcher
Related: B-0469

## What happens

The application's `android:banner` (`android/app/src/main/res/drawable-nodpi/tv_banner.png`, 320x180) is
the striped mascot drawn from `assets/images/dog.svg` on black, while the launcher icon is the mask from
`design/assets/images/mimic/glitch-vpn.svg` on #212121: the TV shows a tile the phone never does. And the
banner is the application's only one: the launcher aliases a person can switch to («Fast Weather»,
«Easy Cam», each with `LEANBACK_LAUNCHER`) carry their own icons but no banner, so a disguised launcher
still shows Glitch's mascot on a TV.

## What should happen

Each launcher alias has a banner drawn from its own icon — the mimic SVG centred on that icon's
background colour (`ic_launcher*_disguise_background`), no text, as the phone's icon has none — and the
banners are rendered from the SVGs by a script, so a change to an icon reaches its banner.

## How to see it

The stick's launcher with the debug build installed; then switch the launcher identity in Settings.

## Notes

`docs/map/platform.md` describes the banner; it changes with it.

## Done

2700e2a2 drew each alias's banner from its own mimic SVG on that icon's background colour, with no
text, through `tool/android/tv_banners.py`. B-0548 (1473d319) made those banners vectors, so they stay
sharp at the launcher's tile size.
