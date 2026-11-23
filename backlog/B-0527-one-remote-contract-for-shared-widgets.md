# B-0527: Shared widgets hand their fields and buttons to the remote three ways

Domain: app-ui
Kind: debt
Weight: gets in the way
Found: 2026-11-23, the person asked whether text input is one widget on the TV and elsewhere
Related: B-0469

## What happens

The field is one widget (`GlitchField`) and typing on the TV is one path (`showTvTypingOverlay` around
`TvTypingField`), but the shared screens give their controls to the remote three ways, one per slice:
`RemoteFocusTarget` (`diagnostics_provider_step.dart`), `AddConfigFocusTarget` and `AddConfigFieldStop`
(`add_config_stepper.dart`). And shared code reaches into the TV itself: `check_addresses_section.dart`
calls the TV overlay, and `add_config_panel.dart` checks `isTelevision` — against `docs/code-style.md`'s
television paragraph, which has the TV screen wrap a shared widget.

## What should happen

One contract in `lib/core/ui` for what a remote needs of a shared widget — a stop around a control (its
label, its selection, whether it is enabled, its focus) and a field typed through the overlay (its label,
its value, its commit) — which a shared widget takes as a parameter and the TV screen supplies; no shared
widget imports TV code or asks the shell. The three typedefs go in the same change, and the television
paragraph of `docs/code-style.md` names the contract, so the next TV screen (the options on a long OK,
the device link's screens) builds on it.

## How to see it

`grep -rn "typedef .*\(FocusTarget\|FieldStop\)" lib`; `grep -rln "isTelevision\|showTvTypingOverlay" lib/features | grep -v /tv/`.
