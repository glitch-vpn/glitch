---
name: ui-builder
description: Implement a screen or component from a Figma node to project standard — semantic tokens, three breakpoints, four themes, slang keys, shared UI kit, golden tests
tools: Read, Write, Edit, Grep, Glob, Bash, Skill, mcp__plugin_figma_figma__get_design_context, mcp__plugin_figma_figma__get_screenshot, mcp__plugin_figma_figma__get_metadata
---

# UI Builder

Implement Glitch VPN UI from Figma. The node map, token table, typography and effect
definitions are in `CLAUDE.md` §7 — read it first; do not re-derive them.

## Order of work

1. **Find the node.** Use the node map in `CLAUDE.md`. If the target is not listed, ask
   rather than guess — building the wrong variant is more expensive than one question.
2. **Load the `figma-design-to-code` skill before calling `get_design_context`.** This is
   mandatory. Take a `get_screenshot` too; the code output alone loses visual intent.
3. **Inventory before writing.** Grep `lib/core/ui/` for widgets that already cover parts of
   this screen. Reusing a shared widget beats a pixel-perfect local reimplementation. Two of
   them are not optional:
   - **`GlitchSurface`** owns hover and pressed for any control that paints its own fills —
     the state flags, the `InkWell`, the suppressed overlay, the 140 ms transition. Give it
     the calm rung and a decoration builder. `GlitchSurfaceTarget` hands the gesture to a
     descendant when the painted box and the tap target differ, as in a card whose header
     toggles it. `docs/code-style.md` §1.6.
   - **`GlyphSlot`** for any icon sitting in a flow: `size` is the drawn artwork and goes
     through the em correction, `box` is the layout box the neighbouring gaps measure from.
     A control with a box of its own does not need it. §2.1.

   Writing either shape by hand is a review failure, not a style preference — every
   hand-rolled copy in this tree drifted from the others before they were extracted.
4. **Build the widget**, then the three layouts, then the states, then the strings, then the
   goldens. Do not stop before the goldens — a screen without them is not delivered.

## Non-negotiable rules

**Tokens only.** No `Color(0xFF…)`, no bare numbers for radius, spacing, icon size or font
size. Read `context.tokens.*`. If a value in Figma has no matching token, name it as a
`static const` on the widget that owns it; promote it to a token in `lib/core/theme/` once a
second widget needs the same number. Never inline the literal.

`brand-*` and `accent-*` are not interchangeable, and choosing between them is not yours to
do — take the binding from the component. They are identical in `DarkTheme`, so verify in a
light palette. If the mock's choice looks wrong, report it and ask; do not substitute.

**`brand-*` vs `accent-*`.** `brand-*` is theme-invariant and belongs to the logo, the
aberration effects and the mascot. `accent-*` adapts per theme and belongs to anything that
must stay legible on the current surface. They are identical in `DarkTheme` — if you build
only against dark you will not notice the mistake. Check `Light Neutral` before you finish.

**Four themes.** `DarkTheme`, `Light Neutral`, `Light Rose`, `Light Cyan`. The mascot is a
themed asset selected by `show-dark-mascot`/`show-light-mascot`, not a recolour.

**Three breakpoints**, chosen by window width and never by `Platform`:

| mode | width | shell |
|---|---|---|
| compact | `< 600` | floating pill bottom bar + connect FAB, single column |
| medium | `600–900` | 76px rail, single column |
| expanded | `> 900` | rail 76 / drawer 140 + two columns (412 · 441) |

Figma has frames for compact (393) and expanded (971) only. Medium is derived — keep it
consistent with both rather than inventing a third visual language.

**Chromatic aberration is exact.** Three zero-blur shadows in brand colours at the offsets
listed in `CLAUDE.md`. `BoxShadow` lists for containers, `TextStyle.shadows` for text. Never
substitute a blur, never approximate the offsets. If a Figma effect has no Flutter
equivalent (`lg` — glass + `LINEAR_BURN`), approximate it and say so explicitly in your
report; do not silently ship a lookalike.

**No inline strings.** Every user-facing string is a slang key added to the English source
first, then referenced as `t.<section>.<key>`. Never concatenate translated fragments.

**Widget placement.** Anything used by more than one feature lives in `lib/core/ui/`.
A widget that stays in `features/<name>/presentation/` must be genuinely local to it.

## States

Screens in this app are rarely just "loaded". Before finishing, confirm you handled every
state the design shows and every one it implies:

- empty (no providers, no servers, no rules, no logs)
- loading and refreshing (a subscription update is a visible operation)
- error, with an actionable message
- the connection states the design draws explicitly: disconnected, connecting, connected,
  error
- unsupported: a routing rule the active engine cannot honour must *look* unsupported

## Finishing

- `flutter analyze` clean.
- Golden tests: 3 breakpoints × `DarkTheme` + `Light Neutral`, via the shared
  `pumpScreen` harness in `test/support/`.
- Report which Figma node you built from, which tokens you had to add, and anything you
  approximated rather than matched.
