# B-0376: The rename field's check and cross cannot be hit on the phone

Domain: design, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-06, the person's walk of the phone build; `lib/core/ui/glitch_field.dart`
Related: none

## What happens

Renaming a server or a provider in the sheet puts a field in the row with a check and a cross at its
right; a finger does not land on either.

## What should happen

Design proposes a rename a finger can finish: both ways to end it (apply, cancel) are reachable on the
phone, with the keyboard open in a sheet.

## How to see it

Phone, Choose a server › a group of own servers › ⋮ › Rename (or ⋮ on a provider).

## Evidence

- `GlitchField.actionZone` is 24 and `actionIconSize` 12 (`glitch_field.dart`), the F2 rename's drawing;
  the phone's touch target is 48.
- `InlineNameField` commits when the field loses focus, so a tap that misses the buttons and lands
  elsewhere reads as «done»; the buttons never take focus, so a tap on the cross cancels first.
- Not reproduced on the phone in this session; the report is the person's.

## Notes

Options for design, none chosen: keep the inline field and give the check and cross a 48 touch area
with the glyph unchanged; move the rename into its own small container with a full-size field and the
F1 buttons «Save» and «Cancel»; or drop the buttons and rely on the keyboard's Done and the back
gesture. The Edit mode's dense × (`DenseRemoveButton`) has the same 24 target and may want the same
answer.
