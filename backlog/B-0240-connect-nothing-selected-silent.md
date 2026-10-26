# B-0240: Connect with nothing selected does nothing and says nothing

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the phone walk of B-0087
Related: none

## What happens

With servers present but none selected, «Connect» returns `NothingSelected` and the home shows nothing:
no message, no change.

## What should happen

The pages decide: either the first usable choice is selected for the user, or the button tells them
what to pick. It goes to the design first.
