# B-0566: A long server name under Connect on the TV does not scroll

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-24, the person, testing on the Mi TV Stick and the phone
Related: B-0469, B-0473

## What happens

Under the TV's Connect button, a long chosen server name is cut. In the server list the same name scrolls as a running line when focused.

## What should happen

The name under Connect scrolls the same way, through the same running-text widget.

## How to see it

The stick: choose a server with a long name, look under Connect.

## Done

`cc4d419f`: the name under Connect uses `TvRunningText`, running while the mascot has the focus. Test: `tv_home_running_name_test.dart`.
