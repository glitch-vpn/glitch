# B-0656: TV groups built unclipped may draw square corners

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-12-04, the B-0611 TV disclosure fix (`GlitchSettingsGroup.unclipped` left square corners there)
Related: B-0611

## What happens

On the TV the VPN disclosure's facts used `GlitchSettingsGroup.unclipped`, so each row's square fill covered the
group's rounded corners (fixed: the clipped group). Two more TV groups are built the same way, with plain
`GlitchSettingsRow`s that paint their own square fill: `lib/features/home/presentation/tv/tv_add_config.dart:575`
and `tv_subscription_details.dart:529` (paths from the report; check). Groups of `TvSettingsRow`s clip each row and
are fine.

## What should happen

Every TV group shows the rounded corners its frame draws.

## How to see it

Their TV goldens, at the group's corners; compare with the frames.
