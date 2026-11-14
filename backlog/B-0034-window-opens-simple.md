# B-0034: The desktop window opens at the simple frame and grows when the setting arrives

Domain: platform, app-ui
Kind: debt
Weight: cosmetic
Found: 2026-09-04, the shell work, from its list of debts
Related: B-0009
Milestone: B-0075 (M11)
Size: S

## What happens

With B-0009's shell model, the window is shown before the database exists, so a user who chose the
advanced shell sees it open at 900×730 and grow to 1180 shortly after launch.

## What should happen

The window opens at the chosen frame. That needs the shell stored where the app can read it before
Riverpod exists — a second storage mechanism, not worth it yet.

## Evidence

2026-10-20, B-0009 on this machine (Windows 11, scale 1.5): the window takes 900×730 at 684 ms, still
hidden, and grows to the stored advanced frame before it first shows at 1945 ms, so the jump is not seen
here. A slower machine may still show it.
